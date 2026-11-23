#ifndef SERVERTHREAD_H
#define SERVERTHREAD_H

#include "socketstruct.h"
#include <QObject>

class QTimer;
class QWebSocketServer;
class QWebSocket;

class ServerThread : public QObject
{
    Q_OBJECT
public:
    ServerThread(const QString &configPath);
    ~ServerThread();

public slots:
    void run();

private:
    QWebSocketServer* fServer = nullptr;
    QTimer *fInitRetryTimer = nullptr;
    const QString fConfigPath;
    QHash<QString, QString> mDatabases;
    QHash<QWebSocket*, SocketStruct> fSockets;
    QStringList fDbList;

    bool initializeDatabases();
    void startListening();
    QString getDbList(const QJsonObject &jdoc);
    QString getConnection(const QJsonObject &jdoc);
    QString handleDll(const QJsonObject &jdoc, const QString &command);
    QString handleServerNamesAll(const QJsonObject &jdoc);
    static QString handlersLibraryPath(const QString &command);
    static QString resolveServerNamesAllLibrary();
    void registerSocket(const QJsonObject &jdoc, QWebSocket *ws);
    void unregisterSocket(const QJsonObject &jdoc, QWebSocket *ws);
    QString updateHotelCache(const QJsonObject &jdoc);
    QString broadcastSiteSalePrint(const QJsonObject &jdoc);
    QString armsoft(const QJsonObject &jdoc);
    void handleCommand(SocketStruct ws, const QJsonObject &jdoc, QString &repMsg);
    void postSocketText(QWebSocket *ws, const QString &message);
    void postSocketClose(QWebSocket *ws);

private slots:
    void retryInitialize();
    void onNewConnection();
    void onDisconnected();
    void onTextMessage(const QString &msg);
    void onBinaryMessage(const QByteArray &msg);

signals:
    void finished();

};

#endif // SERVERTHREAD_H
