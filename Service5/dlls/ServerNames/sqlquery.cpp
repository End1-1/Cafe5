#include "sqlquery.h"
#include "logwriter.h"
#include <QCoreApplication>
#include <QDebug>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#ifdef Q_OS_WIN
#include <windows.h>
#endif

namespace {

QString thisModuleDir()
{
#ifdef Q_OS_WIN
    HMODULE module = nullptr;
    if(GetModuleHandleExW(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT,
                          reinterpret_cast<LPCWSTR>(&thisModuleDir), &module)) {
        wchar_t path[MAX_PATH] = {};
        const DWORD n = GetModuleFileNameW(module, path, MAX_PATH);
        if(n > 0 && n < MAX_PATH) {
            return QFileInfo(QString::fromWCharArray(path)).absolutePath();
        }
    }
#endif
    return QCoreApplication::applicationDirPath() + QLatin1String("/handlers");
}

QStringList serverNameConfigCandidates()
{
    QStringList dirs;
    dirs << thisModuleDir();
    dirs << (QCoreApplication::applicationDirPath() + QLatin1String("/handlers"));
    dirs.removeDuplicates();
    QStringList files;
    for(const QString &dir : dirs) {
        files << (dir + QLatin1String("/servername.ini"));
    }
    return files;
}

bool loadServerNameConfig(QJsonObject &jconf, QString &err)
{
    QStringList tried;
    for(const QString &configFile : serverNameConfigCandidates()) {
        tried << configFile;
        if(!QFile::exists(configFile)) {
            continue;
        }
        QFile f(configFile);
        if(!f.open(QIODevice::ReadOnly)) {
            continue;
        }
        jconf = QJsonDocument::fromJson(f.readAll()).object();
        LogWriter::write(LogWriterLevel::verbose, "ServerNames",
                         QString("config loaded: %1").arg(configFile));
        return true;
    }
    LogWriter::write(LogWriterLevel::errors, "ServerNames",
                     QString("config not found. tried: %1").arg(tried.join(QLatin1String(" ; "))));
    err = QString("Server not configured. Missing servername.ini. Tried: %1")
              .arg(tried.join(QLatin1String(" ; ")));
    return false;
}

}

bool office(const QJsonObject &jreq, QJsonObject &jret, QString &err)
{
    qDebug() << "office request" << jreq;
    if (jreq["key"].toString() != "asdf7fa8kk49888d!!jjdjmskkak98983mj???m") {
        err = "Unauthorized";
        return false;
    }
    QJsonArray ja;
    QJsonObject jo;
#ifdef REMOTE_ELINA
    jo = QJsonObject();
    jo["name"] = "Archive";
    jo["waiter_server"] = "";
    jo["host"] = "e3.picasso.am/info.php";
    jo["database"] = "https://e3.picasso.am/";
    jo["username"] = "";
    jo["password"] = "";
    jo["settings"] = "Main";
    jo["fullscreen"] = "";
    jo["local"] = 0;
    ja.append(jo);
#ifdef QT_DEBUG
    jo = QJsonObject();
    jo["name"] = "Elina";
    jo["waiter_server"] = "";
    jo["host"] = "127.0.0.1/engine/info.php";
    jo["database"] = "https://127.0.0.1/";
    jo["username"] = "";
    jo["password"] = "";
    jo["settings"] = "Main";
    jo["fullscreen"] = "";
    jo["local"] = 1;
    ja.append(jo);
#else
    jo = QJsonObject();
    jo["name"] = "Elina";
    jo["waiter_server"] = "";
    jo["host"] = "192.168.88.42/engine/info.php";
    jo["database"] = "https://192.168.88.42/";
    jo["username"] = "";
    jo["password"] = "";
    jo["settings"] = "Main";
    jo["fullscreen"] = "";
    jo["local"] = 1;
    ja.append(jo);
#endif
#endif
#ifdef REMOTE_DEBUG
    jo = QJsonObject();
    jo["name"] = "Elina";
    jo["waiter_server"] = "";
    jo["host"] = "e3.picasso.am/info.php";
    jo["database"] = "https://e3.picasso.am/";
    jo["username"] = "";
    jo["password"] = "";
    jo["settings"] = "Main";
    jo["fullscreen"] = "";
    jo["local"] = 0;
    ja.append(jo);
    jo = QJsonObject();
    jo["name"] = "Carwash";
    jo["waiter_server"] = "";
    jo["host"] = "carwash.picassocloud.com/engine/info.php";
    jo["database"] = "https://carwash.picassocloud.com/";
    jo["username"] = "";
    jo["password"] = "";
    jo["settings"] = "Main";
    jo["fullscreen"] = "";
    jo["local"] = 0;
    ja.append(jo);
#endif
#ifdef REMOTE_ALL
    QJsonObject jconf;
    if (!loadServerNameConfig(jconf, err)) {
        return false;
    }
    ja = jconf[jreq["params"].toObject()["name"].toString()].toArray();
#endif
    jret["result"] = ja;
    return true;
}

bool shop(const QJsonObject &jreq, QJsonObject &jret, QString &err)
{
    qDebug() << "office request" << jreq;
    if (jreq["key"].toString() != "asdf7fa8kk49888d!!jjdjmskkak98983mj???m") {
        err = "Unauthorized";
        return false;
    }
    QJsonArray ja;
    QJsonObject jo;
#ifdef REMOTE_VALSH
#ifdef QT_DEBUG
    jo = QJsonObject();
    jo["name"] = "ValShin";
    jo["waiter_server"] = "";
    jo["host"] = "127.0.0.1/engine/info.php";
    jo["database"] = "https://127.0.0.1/";
    jo["username"] = "";
    jo["password"] = "";
    jo["settings"] = "Sale";
    jo["fullscreen"] = "";
    ja.append(jo);
#else
    jo = QJsonObject();
    jo["name"] = "Archive";
    jo["waiter_server"] = "";
    jo["host"] = "valsh.picassocloud.com/info.php";
    jo["database"] = "https://valsh.picassocloud.com/";
    jo["username"] = "";
    jo["password"] = "";
    jo["settings"] = "Sale";
    jo["fullscreen"] = "";
    ja.append(jo);
#endif
#endif
#ifdef REMOTE_ELINA
#ifdef QT_DEBUG
    jo = QJsonObject();
    jo["name"] = "ValShin";
    jo["waiter_server"] = "";
    jo["host"] = "127.0.0.1/engine/info.php";
    jo["database"] = "https://127.0.0.1/";
    jo["username"] = "";
    jo["password"] = "";
    jo["settings"] = "Sale";
    jo["fullscreen"] = "";
    ja.append(jo);
#else
    jo = QJsonObject();
    jo["name"] = "Archive";
    jo["waiter_server"] = "";
    jo["host"] = "e3.picasso.am/info.php";
    jo["database"] = "https://e3.picasso.am/";
    jo["username"] = "";
    jo["password"] = "";
    jo["settings"] = "GevorArtur";
    jo["fullscreen"] = "";
    ja.append(jo);
#endif
#endif
#ifdef REMOTE_DEBUG
    jo = QJsonObject();
    jo["name"] = "ValShin";
    jo["waiter_server"] = "";
    jo["host"] = "127.0.0.1/engine/info.php";
    jo["database"] = "https://127.0.0.1/";
    jo["username"] = "";
    jo["password"] = "";
    jo["settings"] = "Sale";
    jo["fullscreen"] = "";
    ja.append(jo);
#endif
#ifdef REMOTE_ALL
    QJsonObject jconf;
    if (!loadServerNameConfig(jconf, err)) {
        return false;
    }
    const QString name = jreq["params"].toObject()["name"].toString();
    if (!jconf.contains(name)) {
        err = QString("Params %1 not declare %2").arg(name, QJsonDocument(jconf).toJson());
        return false;
    }
    ja.append(jconf[name].toObject());
#endif
    jret["result"] = ja;
    return true;
}
