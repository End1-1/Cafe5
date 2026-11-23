#include "serverthread.h"
#include <QCoreApplication>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLibrary>
#include <QMutex>
#include <QPointer>
#include <QThreadPool>
#include <QTimer>
#include <QWebSocket>
#include <QWebSocketServer>
#include "armsoft.h"
#include "c5searchengine.h"
#include "configini.h"
#include "database.h"
#include "fileversion.h"
#include "logwriter.h"
#include "store_doc_status.h"
#include "store_doc_type.h"
#include "struct_cashbox.h"
#include "struct_currency.h"
#include "struct_employee.h"
#include "struct_employee_group.h"
#include "struct_goods_group.h"
#include "struct_goods_item.h"
#include "struct_goods_type.h"
#include "struct_partner.h"
#include "struct_payment_type.h"
#include "struct_storage_item.h"

QMutex mSocketMutex;

typedef bool (*handler)(const QJsonObject&, QJsonObject&, QString&);
ServerThread::ServerThread(const QString &configPath) :
    QObject(),
    fConfigPath(configPath)
{
}

ServerThread::~ServerThread()
{
    qDebug() << "ServerThread destructor";
    if(fInitRetryTimer) {
        fInitRetryTimer->stop();
    }
    if(fServer) {
        fServer->deleteLater();
    }
}

bool ServerThread::initializeDatabases()
{
    Database db;
    int port = 3306;
#ifdef QT_DEBUG
    port = 3306;
#endif

    if(!db.open("127.0.0.1", "service5", "root", "root5", port)) {
        LogWriter::write(LogWriterLevel::errors, "Failed initialization of service5 database", db.lastDbError());
        return false;
    }

    mDatabases.clear();
    fDbList.clear();
    // fkey may be NULL/empty on prod → MySQL CONCAT returns NULL → empty QHash key →
    // tenantId stays empty → every hotel_cache_update gets 401 and socket close storm.
    db.exec("select fkey, fname, fdb, "
            "coalesce(nullif(concat(ifnull(fkey,''), '.', ifnull(fdb,'')), '.'), "
            "nullif(fdb,''), nullif(fname,'')) as fuid from dblist");

    while(db.next()) {
        QString fuid = db.string("fuid");
        const QString fname = db.string("fname");
        if(fuid.isEmpty()) {
            fuid = fname;
        }
        if(fuid.isEmpty()) {
            LogWriter::write(LogWriterLevel::errors, "init",
                             QString("dblist row skipped: empty fuid/fname (fkey=%1 fdb=%2)")
                             .arg(db.string("fkey"), db.string("fdb")));
            continue;
        }
        fDbList.append(fname);
        mDatabases[fuid] = fname;
        C5SearchEngine::init(fname, fuid);
    }

    C5SearchEngine::init(fDbList);
    LogWriter::write(LogWriterLevel::verbose, "Initialized databases",
                     QString("keys=[%1] values=[%2]")
                     .arg(mDatabases.keys().join(","), mDatabases.values().join(",")));
    return true;
}

void ServerThread::startListening()
{
    if(fServer && fServer->isListening()) {
        return;
    }

    int port = ConfigIni::value("server/port").toInt();
    if(!port) {
        port = 10002;
    }

    if(!fServer) {
        fServer = new QWebSocketServer("BreezeServer", QWebSocketServer::NonSecureMode, this);
        connect(fServer, SIGNAL(newConnection()), this, SLOT(onNewConnection()));
    }

    if(!fServer->listen(QHostAddress::Any, port)) {
        LogWriter::write(LogWriterLevel::errors, "",
                         "Cannot listen port: " + QString::number(port) + " " + fServer->errorString());
        exit(1);
        return;
    }

    LogWriter::write(LogWriterLevel::verbose, "", QString("Listen port: %1").arg(port));
}

void ServerThread::retryInitialize()
{
    LogWriter::write(LogWriterLevel::verbose, "",
                     "Retrying service5 database initialization...");
    if(!initializeDatabases()) {
        LogWriter::write(LogWriterLevel::errors, "",
                         "service5 database still unavailable, next retry in 10s");
        return;
    }

    if(fInitRetryTimer) {
        fInitRetryTimer->stop();
    }
    LogWriter::write(LogWriterLevel::verbose, "",
                     "service5 database initialized after retry, opening WebSocket");
    startListening();
}

void ServerThread::run()
{
    int cores = QThread::idealThreadCount();
    int threads = qMax(4, cores * 2);
    QThreadPool::globalInstance()->setMaxThreadCount(threads);

    LogWriter::write(LogWriterLevel::verbose,
                     "",
                     QString("ThreadPool size: %1 (cores %2)").arg(threads).arg(cores));

    fInitRetryTimer = new QTimer(this);
    fInitRetryTimer->setInterval(10000);
    connect(fInitRetryTimer, &QTimer::timeout, this, &ServerThread::retryInitialize);

    if(initializeDatabases()) {
        startListening();
        return;
    }

    LogWriter::write(LogWriterLevel::errors, "",
                     "WebSocket listen deferred: service5 database unavailable, retry every 10s");
    fInitRetryTimer->start();
}

QString ServerThread::getDbList(const QJsonObject &jdoc)
{
    Database db;
    QJsonObject jrep;
    int port = 3306;
#ifdef QT_DEBUG
    port = 3306;
#endif

    if(!db.open("127.0.0.1", "service5", "root", "root5", port)) {
        jrep["errorCode"] = 1;
        jrep["errorMessage"] = db.lastDbError();
        return QJsonDocument(jrep).toJson(QJsonDocument::Compact);
    }

    db[":fkey"] = jdoc["server_key"].toString();
    db.exec("select * from dblist where fkey=:fkey");
    QJsonArray ja;

    while(db.next()) {
        QJsonObject jt;
        jt["name"] = db.string("fcomment");
        jt["database"] = db.string("fpath");
        jt["settings"] = db.string("fsettings");
        jt["key"] = db.string("fkey");
        jt["db"] = db.string("fdb");
        ja.append(jt);
    }

    jrep["result"] = ja;
    jrep["errorCode"] = 0;
    return  QJsonDocument(jrep).toJson(QJsonDocument::Compact);
}

QString ServerThread::getConnection(const QJsonObject &jdoc)
{
    Database db;
    QString repMsg;
    QJsonObject jrep;
    int port = 3306;
#ifdef QT_DEBUG
    port = 3306;
#endif

    if(!db.open("127.0.0.1", "service5", "root", "root5", port)) {
        jrep["errorCode"] = 1;
        jrep["errorMessage"] = db.lastDbError();
        repMsg = QJsonDocument(jrep).toJson(QJsonDocument::Compact);
        return repMsg;
    }

    db[":fkey"] = jdoc["server_key"].toString();
    db[":fname"] = jdoc["connection_name"].toString();
    db.exec("select * from dblist where fkey=:fkey and fcomment=:fname");
    QJsonObject jt;

    if(db.next()) {
        jt["name"] = db.string("fcomment");
        jt["database"] = db.string("fpath");
        jt["settings"] = db.string("fsettings");
        jrep["result"] = jt;
        jrep["errorCode"] = 0;
    } else {
        jrep["errorMessage"] = "Connection name not found";
        jrep["errorCode"] = 1;
    }

    repMsg = QJsonDocument(jrep).toJson(QJsonDocument::Compact);
    return repMsg;
}

QString ServerThread::handlersLibraryPath(const QString &command)
{
#ifdef Q_OS_WIN
    return QString("%1/handlers/%2.dll").arg(QCoreApplication::applicationDirPath(), command);
#else
    return QString("/opt/service5/%1.so").arg(command);
#endif
}

QString ServerThread::resolveServerNamesAllLibrary()
{
    // Command is ServerNamesAll; cmake OUTPUT_NAME is historically ServerNames.
    const QStringList names{QStringLiteral("servernamesall"), QStringLiteral("servernames")};
    for(const QString &name : names) {
        const QString path = handlersLibraryPath(name);
        if(QFile::exists(path)) {
            return path;
        }
    }
    return {};
}

QString ServerThread::handleDll(const QJsonObject &jdoc, const QString &command)
{
    const QString libraryPath = handlersLibraryPath(command);
    QLibrary l(libraryPath);
    QString repMsg;
    QJsonObject jrep;

    if(!l.load()) {
        jrep["errorCode"] = 2;
        jrep["errorMessage"] = "Library not found";
        jrep["library"] = libraryPath;
        repMsg =  QJsonDocument(jrep).toJson(QJsonDocument::Compact);
    } else {
        handler h = reinterpret_cast<handler>(l.resolve(jdoc["handler"].toString().toLatin1().data()));

        if(!h) {
            jrep["errorCode"] = 3;
            jrep["errorMessage"] = "Handler not found";
            jrep["handler"] = jdoc["handler"].toString();
            repMsg = QJsonDocument(jrep).toJson(QJsonDocument::Compact);
        } else {
            QJsonObject jresponse = jrep;
            QString err;

            if(!h(jdoc, jresponse, err)) {
                jrep["errorCode"] = jresponse.value("errorCode").toInt(4);
                jrep["errorMessage"] = err;
                repMsg = QJsonDocument(jrep).toJson(QJsonDocument::Compact);
            } else {
                if(!jresponse.contains("errorCode")) {
                    jresponse["errorCode"] = 0;
                }
                repMsg = QJsonDocument(jresponse).toJson(QJsonDocument::Compact);
            }
        }
    }

    l.unload();
    return repMsg;
}

QString ServerThread::handleServerNamesAll(const QJsonObject &jdoc)
{
    // Legacy clients expect ONLY ServerNames DLL shape (host/database/settings/...).
    // Do not append dblist rows — they lack host and break old connection pickers.
    QJsonObject jrep;
    const QString libraryPath = resolveServerNamesAllLibrary();
    if(libraryPath.isEmpty()) {
        jrep["errorCode"] = 2;
        jrep["errorMessage"] = "Library not found";
        jrep["library"] = handlersLibraryPath(QStringLiteral("servernamesall"));
        jrep["tried"] = QJsonArray{
            handlersLibraryPath(QStringLiteral("servernamesall")),
            handlersLibraryPath(QStringLiteral("servernames"))
        };
        LogWriter::write(LogWriterLevel::errors, "ServerNamesAll",
                         QString("dll missing. tried: %1 ; %2")
                         .arg(handlersLibraryPath(QStringLiteral("servernamesall")),
                              handlersLibraryPath(QStringLiteral("servernames"))));
        return QJsonDocument(jrep).toJson(QJsonDocument::Compact);
    }

    QLibrary l(libraryPath);
    if(!l.load()) {
        jrep["errorCode"] = 2;
        jrep["errorMessage"] = QString("Library load failed: %1").arg(l.errorString());
        jrep["library"] = libraryPath;
        LogWriter::write(LogWriterLevel::errors, "ServerNamesAll", jrep["errorMessage"].toString());
        return QJsonDocument(jrep).toJson(QJsonDocument::Compact);
    }

    const QByteArray handlerName = jdoc["handler"].toString().toLatin1();
    handler h = reinterpret_cast<handler>(l.resolve(handlerName.constData()));
    if(!h) {
        l.unload();
        jrep["errorCode"] = 3;
        jrep["errorMessage"] = "Handler not found";
        jrep["handler"] = jdoc["handler"].toString();
        return QJsonDocument(jrep).toJson(QJsonDocument::Compact);
    }

    QJsonObject jDll;
    QString err;
    if(!h(jdoc, jDll, err)) {
        l.unload();
        // Old DLL looks only at applicationDirPath()/handlers; service cwd may differ.
        // Fallback: read servername.ini next to the loaded DLL (same REMOTE_ALL contract).
        if(err.contains(QStringLiteral("Server not configured"), Qt::CaseInsensitive)) {
            const QString iniPath = QFileInfo(libraryPath).absolutePath() + QLatin1String("/servername.ini");
            QFile ini(iniPath);
            if(ini.open(QIODevice::ReadOnly)) {
                const QJsonObject jconf = QJsonDocument::fromJson(ini.readAll()).object();
                const QString section = jdoc["params"].toObject()["name"].toString();
                QJsonObject jret;
                jret["result"] = jconf.value(section).toArray();
                jret["errorCode"] = 0;
                LogWriter::write(LogWriterLevel::verbose, "ServerNamesAll",
                                 QString("dll config fallback ok ini=%1 section=%2 count=%3")
                                 .arg(iniPath, section)
                                 .arg(jret["result"].toArray().size()));
                return QJsonDocument(jret).toJson(QJsonDocument::Compact);
            }
            err = QString("%1 | fallback ini missing: %2").arg(err, iniPath);
        }
        jrep["errorCode"] = jDll.value("errorCode").toInt(4);
        jrep["errorMessage"] = err;
        LogWriter::write(LogWriterLevel::errors, "ServerNamesAll", err);
        return QJsonDocument(jrep).toJson(QJsonDocument::Compact);
    }
    l.unload();

    if(!jDll.contains("errorCode")) {
        jDll["errorCode"] = 0;
    }
    const QJsonArray result = jDll["result"].toArray();
    LogWriter::write(LogWriterLevel::verbose, "ServerNamesAll",
                     QString("legacy dll ok path=%1 count=%2").arg(libraryPath).arg(result.size()));
    return QJsonDocument(jDll).toJson(QJsonDocument::Compact);
}

void ServerThread::registerSocket(const QJsonObject &jdoc, QWebSocket *ws)
{
    auto fail = [&](int code, const QString &msg) {
        LogWriter::write(LogWriterLevel::errors, "register_socket", msg);
        ws->sendTextMessage(QJsonDocument(QJsonObject{{"errorCode", code}, {"errorMessage", msg}}).toJson(QJsonDocument::Compact));
        ws->close();
    };
    const QString key = jdoc["key"].toString();
    const QString database = jdoc["database"].toString();
    auto dbk = mDatabases.end();
    if (!key.isEmpty()) {
        dbk = mDatabases.find(key);
    } else if (!database.isEmpty()) {
        for (auto it = mDatabases.begin(); it != mDatabases.end(); ++it) {
            if (it.value().compare(database, Qt::CaseInsensitive) == 0) {
                dbk = it;
                break;
            }
        }
        if (dbk == mDatabases.end()) {
            Database db;
            int port = 3306;
            if (db.open("127.0.0.1", "service5", "root", "root5", port)) {
                db[":n"] = database;
                db.exec("select fname, fdb, "
                        "coalesce(nullif(concat(ifnull(fkey,''), '.', ifnull(fdb,'')), '.'), "
                        "nullif(fdb,''), nullif(fname,'')) as fuid from dblist "
                        "where fname=:n or fdb=:n or fpath=:n limit 1");
                if (db.next()) {
                    QString fuid = db.string("fuid");
                    const QString fname = db.string("fname");
                    if (fuid.isEmpty() || fuid == QLatin1String(".")) {
                        fuid = fname;
                    }
                    if (fuid.isEmpty()) {
                        fail(0, "database/key not found");
                        return;
                    }
                    if (!mDatabases.contains(fuid)) {
                        mDatabases[fuid] = fname;
                        fDbList.append(fname);
                    }
                    dbk = mDatabases.find(fuid);
                }
            }
        }
    }
    if (dbk == mDatabases.end()) {
        fail(0, "database/key not found");
        return;
    }
    int userId = 0;
    if (jdoc.contains("username") && jdoc.contains("password")) {
        Database db;
        int port = 3306;
#ifdef QT_DEBUG
        port = 3306;
#endif
        if (!db.open("localhost", dbk.value(), "root", "root5", port)) {
            LogWriter::write(LogWriterLevel::errors, "register_socket", db.lastDbError());
            fail(0, "Code 110");
            return;
        }
        db[":f_username"] = jdoc["username"].toString();
        db[":f_password"] = jdoc["password"].toString();
        db.exec("select f_id from s_user where f_login=:f_username and f_password=md5(:f_password)");
        if (!db.next()) {
            fail(0, "user with used credentials not found");
            return;
        }
        userId = db.integer("f_id");
    } else if (jdoc.contains("userid")) {
        userId = jdoc["userid"].toInt();
        if (userId <= 0) {
            fail(0, "invalid userid");
            return;
        }
    } else {
        fail(0, "username/password or userid required");
        return;
    }
    QMutexLocker ml(&mSocketMutex);
    auto it = fSockets.find(ws);
    if (it == fSockets.end()) {
        fail(0, "Code 111");
        return;
    }
    SocketStruct &ss = it.value();
    if (!ss.tenantId.isEmpty()) {
        fail(0, "Code 112");
        return;
    }
    QString tenant = dbk.key();
    if (tenant.isEmpty()) {
        tenant = dbk.value();
    }
    ss.tenantId = tenant;
    ss.databaseName = dbk.value();
    ss.userId = userId;
    LogWriter::write(LogWriterLevel::verbose,
                     "register_socket",
                     QString("ok tenant=%1 db=%2 user=%3").arg(ss.tenantId, ss.databaseName).arg(ss.userId));
    ws->sendTextMessage(R"({"status":1})");
}

void ServerThread::unregisterSocket(const QJsonObject &jdoc, QWebSocket *ws)
{
    qDebug() << "unregister_socket";
}

void ServerThread::postSocketText(QWebSocket *ws, const QString &message)
{
    // Always marshal via ServerThread (stable context). QWebSocket as invoke context
    // races with deleteLater on disconnect → AV in Qt6Core under broadcast load.
    QPointer<QWebSocket> sock(ws);
    if(!sock) {
        return;
    }
    QMetaObject::invokeMethod(this, [sock, message]() {
        if(sock) {
            sock->sendTextMessage(message);
        }
    }, Qt::QueuedConnection);
}

void ServerThread::postSocketClose(QWebSocket *ws)
{
    QPointer<QWebSocket> sock(ws);
    if(!sock) {
        return;
    }
    QMetaObject::invokeMethod(this, [sock]() {
        if(sock) {
            sock->close();
        }
    }, Qt::QueuedConnection);
}

QString ServerThread::updateHotelCache(const QJsonObject &jdoc)
{
    // handleCommand runs on QThreadPool; QWebSocket lives on ServerThread's thread.
    const QString payload = QString::fromUtf8(QJsonDocument(jdoc).toJson(QJsonDocument::Compact));
    const QString database = jdoc.value(QStringLiteral("database")).toString();

    QList<QPointer<QWebSocket>> targets;
    {
        QMutexLocker ml(&mSocketMutex);
        for (const SocketStruct &ss : qAsConst(fSockets)) {
            if (!ss.socket || (ss.tenantId.isEmpty() && ss.databaseName.isEmpty())) {
                continue;
            }
            if (!database.isEmpty()
                && ss.databaseName.compare(database, Qt::CaseInsensitive) != 0) {
                continue;
            }
            targets.append(QPointer<QWebSocket>(ss.socket));
        }
    }

    for (const QPointer<QWebSocket> &ws : targets) {
        postSocketText(ws.data(), payload);
    }

    return QJsonDocument(QJsonObject{{"errorCode", 0}}).toJson(QJsonDocument::Compact);
}

QString ServerThread::broadcastSiteSalePrint(const QJsonObject &jdoc)
{
    QJsonObject payload = jdoc;
    payload.insert(QStringLiteral("command"), QStringLiteral("site_sale_print"));
    const QString out = QString::fromUtf8(QJsonDocument(payload).toJson(QJsonDocument::Compact));
    const QString database = jdoc.value(QStringLiteral("database")).toString();

    QList<QPointer<QWebSocket>> targets;
    {
        QMutexLocker ml(&mSocketMutex);
        for (const SocketStruct &ss : qAsConst(fSockets)) {
            if (!ss.socket || (ss.tenantId.isEmpty() && ss.databaseName.isEmpty())) {
                continue;
            }
            if (!database.isEmpty()
                && ss.databaseName.compare(database, Qt::CaseInsensitive) != 0) {
                continue;
            }
            targets.append(QPointer<QWebSocket>(ss.socket));
        }
    }

    for (const QPointer<QWebSocket> &ws : targets) {
        postSocketText(ws.data(), out);
    }

    return QJsonDocument(QJsonObject{{"errorCode", 0}}).toJson(QJsonDocument::Compact);
}

QString ServerThread::armsoft(const QJsonObject &jdoc)
{
    ArmSoft as(jdoc["params"].toObject());
    QJsonObject jret;
    QString err;
    jret["idontknowe"] = as.exportToAS(err);
    jret["errorCode"] = err.isEmpty() ? 0 : 1;
    jret["errorMessage"] = err;
    jret["requestId"] = jdoc["requestId"];
    return QJsonDocument(jret).toJson(QJsonDocument::Compact);
}

void ServerThread::onNewConnection()
{
    QWebSocket *ws = fServer->nextPendingConnection();
    QString realIp = ws->request().rawHeader("X-Forwarded-For");

    if(realIp.isEmpty()) {
        realIp = ws->peerAddress().toString();
    }

    LogWriter::write(LogWriterLevel::verbose, "",
                     QString("New connection from %1, peer name: %2, origin: %3")
                     .arg(realIp)
                     .arg(ws->peerName())
                     .arg(ws->origin()));
    connect(ws, &QWebSocket::textMessageReceived, this, &ServerThread::onTextMessage);
    connect(ws, &QWebSocket::binaryMessageReceived, this, &ServerThread::onBinaryMessage);
    connect(ws, &QWebSocket::disconnected, this, &ServerThread::onDisconnected);
    {
        QMutexLocker ml(&mSocketMutex);
        fSockets[ws] = SocketStruct{ws, "", "", 0};
    }
}

void ServerThread::onDisconnected()
{
    QMutexLocker ml(&mSocketMutex);
    QWebSocket *ws = qobject_cast<QWebSocket *>(sender());
    if (!ws) {
        return;
    }
    auto it = fSockets.find(ws);
    if (it != fSockets.end()) {
        LogWriter::write(LogWriterLevel::verbose, "", QString("disconnected: tenant=%1 user=%2").arg(it->databaseName).arg(it->userId));
        fSockets.erase(it);
    } else {
        LogWriter::write(LogWriterLevel::verbose, "", "disconnected: unknown socket");
    }
    ws->deleteLater();
}

void ServerThread::onTextMessage(const QString &msg)
{
    QWebSocket *ws = static_cast<QWebSocket*>(sender());
    QString messageCopy = msg;
    QPointer<QWebSocket> wsCopy(ws);
    auto uuid = Database::uuid();

    if (msg == "ping") {
        wsCopy->sendTextMessage("pong");
    } else {
        auto doc = QJsonDocument::fromJson(messageCopy.toUtf8());
        if (!doc.isObject()) {
            ws->sendTextMessage(R"({"errorCode":1,"errorMessage":"Invalid JSON"})");
            return;
        }
        QJsonObject jdoc = doc.object();
        LogWriterVerbose("REQUEST " + uuid, msg);

        if(jdoc["command"].toString() == "register_socket") {
            registerSocket(jdoc, ws);
            return;
        } else if(jdoc["command"].toString()  == "unregister_socket") {
            unregisterSocket(jdoc, ws);
            return;
        } else {
            SocketStruct ss;
            {
                QMutexLocker ml(&mSocketMutex);
                auto it = fSockets.find(ws);
                if (it == fSockets.end())
                    return;
                ss = it.value();
            }

            QThreadPool::globalInstance()->start(QRunnable::create([this, jdoc, wsCopy, uuid, ss]() {
                if(!wsCopy)
                    return;

                QString repMsg;
                handleCommand(ss, jdoc, repMsg);

                if(!wsCopy)
                    return;

                QMetaObject::invokeMethod(this, [wsCopy, repMsg, uuid]() {
                    if(wsCopy) {
                        LogWriterVerbose("REPLY " + uuid, repMsg);
                        wsCopy->sendTextMessage(repMsg);
                    }
                }, Qt::QueuedConnection);
            }));
        }
    }
}

void ServerThread::onBinaryMessage(const QByteArray &msg)
{
    QWebSocket *ws = static_cast<QWebSocket*>(sender());
    QString messageCopy = msg;
    QPointer<QWebSocket> wsCopy(ws);
    auto uuid = Database::uuid();

    if (msg == QByteArray("ping")) {
        wsCopy->sendBinaryMessage(QByteArray("pong"));
    } else {
        auto doc = QJsonDocument::fromJson(msg);
        if (!doc.isObject()) {
            ws->sendBinaryMessage(R"({"errorCode":1,"errorMessage":"Invalid JSON"})");
            return;
        }
        QJsonObject jdoc = doc.object();
        if(jdoc["command"].toString() == "register_socket") {
            registerSocket(jdoc, ws);
            return;
        } else if(jdoc["command"].toString()  == "unregister_socket") {
            unregisterSocket(jdoc, ws);
            return;
        } else {
            LogWriter::write(LogWriterLevel::verbose, "REQUEST " + uuid, msg);
            SocketStruct ss;
            {
                QMutexLocker ml(&mSocketMutex);
                auto it = fSockets.find(ws);
                if (it == fSockets.end())
                    return;
                ss = it.value();
            }

            QThreadPool::globalInstance()->start(QRunnable::create([this, jdoc, wsCopy, uuid, ss]() {
                if(!wsCopy)
                    return;

                QString repMsg;
                handleCommand(ss, jdoc, repMsg);

                if(!wsCopy)
                    return;

                QMetaObject::invokeMethod(this, [wsCopy, repMsg, uuid]() {
                    if(wsCopy) {
                        LogWriter::write(LogWriterLevel::verbose, "REPLY " + uuid, repMsg);
                        wsCopy->sendBinaryMessage(repMsg.toUtf8());
                    }
                }, Qt::QueuedConnection);
            }));
        }
    }
}

void ServerThread::handleCommand(SocketStruct ws, const QJsonObject &jdoc, QString &repMsg)
{
    QJsonObject jrep;
    QString command = jdoc["command"].toString().toLower();

    if(command == "register_socket" || command == "unregister_socket") {
        jrep["errorCode"] = 400;
        jrep["errorMessage"] = "Invalid command context";
        repMsg = QJsonDocument(jrep).toJson(QJsonDocument::Compact);
        return;
    }

    // servernamesall is always anonymous; if DLL is missing handleServerNamesAll returns error 2.
    bool allowAnonymous = command == "who?" || command == "get_db_list" || command == "get_connection"
            || command == "servernamesall";
    // Registered sockets may have empty tenantId when dblist.fkey is NULL; databaseName is set.
    const bool socketRegistered = !ws.tenantId.isEmpty() || !ws.databaseName.isEmpty();

    if (!allowAnonymous && !socketRegistered) {
        jrep["errorCode"] = 401;
        jrep["errorMessage"] = "Unauthorized";
        repMsg = QJsonDocument(jrep).toJson(QJsonDocument::Compact);
        LogWriterError(repMsg);
        // Do not close here: hotel clients reconnect in a storm and crash the process.
        return;
    }

    if (jdoc.isEmpty()) {
        jrep["errorCode"] = 1;
        jrep["errorMessage"] = "Empty or invalid JSON";
        repMsg = QJsonDocument(jrep).toJson(QJsonDocument::Compact);
    } else {
        if(command == "who?") {
            jrep["me"] = "Service5";
            jrep["version"] = FileVersion::getVersionString();
            repMsg = QJsonDocument(jrep).toJson(QJsonDocument::Compact);
        } else if(command == "get_db_list") {
            repMsg = getDbList(jdoc);
        } else if(command == "get_connection") {
            repMsg = getConnection(jdoc);
        } else if(command == "servernamesall") {
            repMsg = handleServerNamesAll(jdoc);
        } else if (command == "hotel_cache_update") {
            repMsg = updateHotelCache(jdoc);
        } else if (command == "site_sale_print") {
            repMsg = broadcastSiteSalePrint(jdoc);
        } else if (command == "search_engine_reload") {
            for (auto it = mDatabases.constBegin(); it != mDatabases.constEnd(); ++it) {
                C5SearchEngine::init(it.value(), it.key());
            }
            C5SearchEngine::init(fDbList);
            LogWriter::write(LogWriterLevel::verbose, "Initialized databases", fDbList.join(","));
        } else if (command == "search_engine_reload_dict") {
            repMsg = C5SearchEngine::mInstance->reloadDictionary(jdoc, ws);
        } else if (command == "search_text") {
            repMsg = C5SearchEngine::mInstance->search(jdoc);
        } else if (command == SelectorName<StorageItem>::value) {
            repMsg = C5SearchEngine::mInstance->searchStorage(jdoc, ws);
        } else if (command == SelectorName<GoodsItem>::value) {
            repMsg = C5SearchEngine::mInstance->searchGoodsItem(jdoc, ws);
        } else if (command == SelectorName<PartnerItem>::value) {
            repMsg = C5SearchEngine::mInstance->searchPartnerItem(jdoc, ws);
        } else if (command == SelectorName<StoreDocStatusItem>::value) {
            repMsg = C5SearchEngine::mInstance->searchStoreDocStatus(jdoc, ws);
        } else if (command == SelectorName<StoreDocTypeItem>::value) {
            repMsg = C5SearchEngine::mInstance->searchStoreDocType(jdoc, ws);
        } else if (command == SelectorName<StructCurrency>::value) {
            repMsg = C5SearchEngine::mInstance->searchCurrency(jdoc, ws);
        } else if (command == SelectorName<StructCashbox>::value) {
            repMsg = C5SearchEngine::mInstance->searchCashbox(jdoc, ws);
        } else if (command == SelectorName<StructPaymentType>::value) {
            repMsg = C5SearchEngine::mInstance->searchPaymentType(jdoc, ws);
        } else if (command == SelectorName<StructGoodsType>::value) {
            repMsg = C5SearchEngine::mInstance->searchGoodsType(jdoc, ws);
        } else if (command == SelectorName<StructEmployee>::value) {
            repMsg = C5SearchEngine::mInstance->searchEmployee(jdoc, ws);
        } else if (command == SelectorName<StructEmployeeGroup>::value) {
            repMsg = C5SearchEngine::mInstance->searchEmployeeGroup(jdoc, ws);
        } else if (command == "search_partner") {
            repMsg = C5SearchEngine::mInstance->searchPartner(jdoc);
        } else if (command == SelectorName<GoodsGroupItem>::value) {
            repMsg = C5SearchEngine::mInstance->searchGoodsGroups(jdoc, ws);
        } else if (command == "search_store") {
            repMsg = C5SearchEngine::mInstance->searchStore(jdoc);
        } else if (command == "search_update_partner_cache") {
            repMsg = C5SearchEngine::mInstance->searchUpdatePartnerCache(jdoc);
        } else if (command == "update_goods_last_input_prices") {
            repMsg = C5SearchEngine::mInstance->searchUpdateGoodsLastInputPrices(jdoc, ws);
        } else if (command == "armsoft") {
            repMsg = armsoft(jdoc);
        } else if (command == "dict_event") {
            repMsg = C5SearchEngine::mInstance->updateDictionary(jdoc, ws);
        } else {
            repMsg = handleDll(jdoc, command);
        }
    }
}
