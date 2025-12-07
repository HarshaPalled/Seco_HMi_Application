#include "AudioService.h"
#include <QDebug>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QNetworkReply>
#include <QtGlobal>

AudioService::AudioService(QObject *parent)
    : QObject{parent}
{
    m_connected = false;
    m_isFaceDetected = false;
    m_isServerRunning = false;
    m_isFaceMatched = false;
    m_enableLogs = true;

    if(m_enableLogs)
        qDebug() << Q_FUNC_INFO << "in constructor";

    m_baseApiUrl = QUrl("http://localhost:8000/");
    m_webSocketUrl = QUrl("ws://localhost:8000/ws");

    connect(&m_webSocket, &QWebSocket::connected, this, &AudioService::onConnected);
    connect(&m_webSocket, &QWebSocket::textMessageReceived, this, &AudioService::onTextMessageReceived);
}

AudioService::~AudioService()
{
    if(m_enableLogs)
        qDebug() << Q_FUNC_INFO << "closing websocket";

    stopProcessing();
    m_webSocket.close();
}

void AudioService::init()
{
    if(m_enableLogs)
        qDebug() << Q_FUNC_INFO << "opening websocket";

    m_webSocket.open(m_webSocketUrl);
}

void AudioService::onConnected()
{
    if(m_enableLogs)
        qDebug() << Q_FUNC_INFO << "WebSocket connected to" << m_webSocketUrl;

    m_connected = true;
}

void AudioService::startProcessing()
{
    if(m_connected)
    {
        if(m_enableLogs)
            qDebug() << Q_FUNC_INFO << "requesting server to start";

        this->requestServerAction("start");
    }
    else
    {
        if(m_enableLogs)
            qDebug() << Q_FUNC_INFO << "WebSocket not connected in startProcessing function";
    }
}

void AudioService::stopProcessing()
{
    if(m_connected)
    {
        if(m_enableLogs)
            qDebug() << Q_FUNC_INFO << "requesting server to stop";

        m_isFaceDetected = false;
        m_isServerRunning = false;
        m_isFaceMatched = false;
        this->requestServerAction("stop");
    }
    else
    {
        if(m_enableLogs)
            qDebug() << Q_FUNC_INFO << "WebSocket not connected in stopProcessing function";
    }
}

void AudioService::requestServerAction(const QString &action)
{
    if(m_enableLogs)
        qDebug() << Q_FUNC_INFO << "Action:" << action;

    if (action != "start" && action != "stop")
    {
        if(m_enableLogs)
            qDebug() << "Invalid action use start or stop";

        return;
    }

    QUrl url(m_baseApiUrl.toString() + action);
    QNetworkRequest request(url);
    request.setHeader(QNetworkRequest::ContentTypeHeader, "application/json");

    QNetworkReply *reply = m_networkManager.post(request, QByteArray());

    connect(reply, &QNetworkReply::finished, this, [reply, action, this]()
            {
                if (reply->error() == QNetworkReply::NoError)
                {
                    if(m_enableLogs)
                        qDebug() << action << "request succeeded.";
                } else {
                    if(m_enableLogs)
                        qDebug() << action << "request failed:" << reply->errorString();
                }
                reply->deleteLater();
            });
}

void AudioService::onTextMessageReceived(QString message)
{
    if(m_enableLogs)
        qDebug() << Q_FUNC_INFO << "Received:" << message;
}
