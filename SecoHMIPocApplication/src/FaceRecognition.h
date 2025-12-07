#ifndef FACERECOGNITION_H
#define FACERECOGNITION_H

#include <QUrl>
#include <QObject>
#include <QtWebSockets/QWebSocket>
#include <QNetworkAccessManager>

class FaceRecognition : public QObject
{
    Q_OBJECT

public:
    explicit FaceRecognition(QObject *parent = nullptr);
    ~FaceRecognition();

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

#endif // FACERECOGNITION_H

