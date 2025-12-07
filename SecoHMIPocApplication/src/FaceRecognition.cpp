#include "FaceRecognition.h"
#include <QDebug>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QNetworkReply>
#include <QtGlobal>

FaceRecognition::FaceRecognition(QObject *parent)
    : QObject{parent}
{
    m_connected = false;
    m_isFaceDetected = false;
    m_isServerRunning = false;
    m_isFaceMatched = false;
    m_enableLogs = false;

    if(m_enableLogs)
        qDebug() << Q_FUNC_INFO << "in constructor";

    m_baseApiUrl = QUrl("http://localhost:8000/");
    m_webSocketUrl = QUrl("ws://localhost:8000/ws");

    connect(&m_webSocket, &QWebSocket::connected, this, &FaceRecognition::onConnected);
    connect(&m_webSocket, &QWebSocket::textMessageReceived, this, &FaceRecognition::onTextMessageReceived);
}

FaceRecognition::~FaceRecognition()
{
    if(m_enableLogs)
        qDebug() << Q_FUNC_INFO << "closing websocket";

    stopProcessing();
    m_webSocket.close();
}

void FaceRecognition::init()
{
    if(m_enableLogs)
        qDebug() << Q_FUNC_INFO << "opening websocket";

    m_webSocket.open(m_webSocketUrl);
}

void FaceRecognition::onConnected()
{
    if(m_enableLogs)
        qDebug() << Q_FUNC_INFO << "WebSocket connected to" << m_webSocketUrl;

    m_connected = true;
}

void FaceRecognition::startProcessing()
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

void FaceRecognition::stopProcessing()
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

void FaceRecognition::requestServerAction(const QString &action)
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

void FaceRecognition::onTextMessageReceived(QString message)
{
    if(m_enableLogs)
        qDebug() << Q_FUNC_INFO << "Received:" << message;

    QJsonDocument doc = QJsonDocument::fromJson(message.toUtf8());
    if (!doc.isObject())
    {
        if(m_enableLogs)
            qDebug() << "Invalid JSON format.";

        return;
    }

    QJsonObject obj = doc.object();
    QString status = obj.value("status").toString();

    if (status == "paused")
    {
        if(m_enableLogs)
            qDebug() << "Server status: Paused";

        emit statusUpdate("serverPaused");
    }
    else if (status == "running")
    {
        if(!m_isServerRunning)
        {
            emit statusUpdate("serverRunning");
            m_isServerRunning = true;
        }

        if(m_enableLogs)
            qDebug() << "Server status: Running";

        if (obj.contains("face_detected") && obj.value("face_detected").toBool())
        {
            if (!m_isFaceDetected)
            {
                emit statusUpdate("faceDetected");
                m_isFaceDetected = true;
            }
        }

        if (obj.contains("embeddings") && obj["embeddings"].isArray())
        {
            QJsonArray embeddings = obj["embeddings"].toArray();

            if (!embeddings.isEmpty() && !m_isFaceMatched)
            {
                for(const QJsonValue &val : qAsConst(embeddings))
                {
                    QJsonObject embedding = val.toObject();
                    QString id = embedding.value("id").toString();
                    double similarity = embedding.value("similarity").toDouble();

                    if(m_enableLogs)
                        qDebug() << "Embedding ID:" << id << "Similarity:" << similarity;
                }
                emit statusUpdate("faceMatched");
                m_isFaceMatched = true;
            }
        }
    }
    else
    {
        if(m_enableLogs)
            qDebug() << "Unknown status:" << status;
    }
}
