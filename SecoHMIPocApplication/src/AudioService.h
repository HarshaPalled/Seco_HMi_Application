#ifndef AUDIOSERVICE_H
#define AUDIOSERVICE_H

#include <QUrl>
#include <QObject>
#include <QtWebSockets/QWebSocket>
#include <QNetworkAccessManager>

class AudioService : public QObject
{
    Q_OBJECT
public:
    explicit AudioService(QObject *parent = nullptr);
    ~AudioService();

    void init();
    void startProcessing();
    void stopProcessing();

signals:
    void statusUpdate(QString message);

private slots:
    void onConnected();
    void onTextMessageReceived(QString message);

private:
    void requestServerAction(const QString &action);

private:
    bool                  m_connected;
    bool                  m_isFaceDetected;
    bool                  m_isServerRunning;
    bool                  m_isFaceMatched;
    bool                  m_enableLogs;
    QUrl                  m_baseApiUrl ;
    QUrl                  m_webSocketUrl;
    QNetworkAccessManager m_networkManager;
    QWebSocket            m_webSocket;
};

#endif // AUDIOSERVICE_H
