/***************************************************************************/
/*! \file       FaceRecognition.cpp
 * \brief       FaceRecognition class implementation
 *
 * \copyright   (c) 2025 SECO Mind Germany GmbH
 * \copyright   All rights reserved.
 *
 * \remark    Web: https://www.seco.com
 * \remark    Email: info@seco.com
 ***************************************************************************/

#include "FaceRecognition.h"
#include <QDebug>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QNetworkReply>

FaceRecognition::FaceRecognition(QObject *parent)
    : QObject{parent}
{
    m_baseApiUrl = QUrl("http://localhost:8000/");
    m_webSocketUrl = QUrl("ws://localhost:8000/ws");

    connect(&m_webSocket, &QWebSocket::connected, this, &FaceRecognition::onConnected);
    connect(&m_webSocket, &QWebSocket::disconnected, this, &FaceRecognition::onDisConnected);
    connect(&m_webSocket, &QWebSocket::textMessageReceived, this, &FaceRecognition::onTextMessageReceived);

    connectService();
}

FaceRecognition::~FaceRecognition()
{
    qDebug() << Q_FUNC_INFO;
}

void FaceRecognition::connectService()
{
    qDebug() << Q_FUNC_INFO;
    m_webSocket.open(m_webSocketUrl);
}

void FaceRecognition::disconnectService()
{
    qDebug() << Q_FUNC_INFO;
    m_webSocket.close(QWebSocketProtocol::CloseCodeNormal);
}

void FaceRecognition::onConnected()
{
    qDebug() << Q_FUNC_INFO;
}

void FaceRecognition::onDisConnected()
{
    qDebug() << Q_FUNC_INFO;

    setStatus(FaceRecognitionStatus::FACE_RECOGNITION_SERVER_STOPPED);
}

void FaceRecognition::start()
{  
    requestServerAction("start");
}

void FaceRecognition::stop()
{
    requestServerAction("stop");
}

void FaceRecognition::requestServerAction(const QString& action)
{
    qDebug() << Q_FUNC_INFO << action;

    QUrl url(m_baseApiUrl.toString() + action);
    QNetworkRequest request(url);

    QNetworkReply *reply = m_networkManager.post(request, QByteArray());

    connect(reply, &QNetworkReply::finished, this, [=](){
        if (reply->error() == QNetworkReply::NoError) {
            qDebug() << Q_FUNC_INFO << action << "request succeeded.";
        } else {
            qDebug() << Q_FUNC_INFO << action << "request failed:" << reply->errorString();
        }
        reply->deleteLater();
    });
}

void FaceRecognition::onTextMessageReceived(const QString& message)
{
    QJsonDocument doc = QJsonDocument::fromJson(message.toUtf8());
    if (!doc.isObject())
    {
        qDebug() << Q_FUNC_INFO << "Invalid JSON format.";
        return;
    }

    QJsonObject obj = doc.object();
    QString status = obj.value("status").toString();

    if (status == "paused")
    {
        setStatus(FaceRecognitionStatus::FACE_RECOGNITION_SERVER_PAUSED);
    }
    else if (status == "running")
    {
        setStatus(FaceRecognitionStatus::FACE_RECOGNITION_SERVER_RUNNING);

        qDebug() << Q_FUNC_INFO << "Server status: Running";
        qDebug() << Q_FUNC_INFO << "Face detected: " << obj.value("face_detected").toBool();

        if (obj.contains("embeddings") && obj.value("face_detected").toBool())
        {
            QJsonArray embeddings = obj["embeddings"].toArray();

            if (!embeddings.isEmpty())
            {
                for (const QJsonValue &val : std::as_const(embeddings))
                {
                    QJsonObject embedding = val.toObject();
                    int faceId = embedding.value("id").toString().toInt();
                    double similarity = embedding.value("similarity").toDouble();

                    if(m_faceDetailsMap.contains(faceId))
                    {
                        qDebug() << Q_FUNC_INFO << "Embedding ID:" << faceId << "Similarity:" << similarity;
                        FaceDetails details = m_faceDetailsMap.value(faceId);
                        emit faceDetected(details.faceName);
                    }
                }
            }
        }
    }
    else
    {
        qDebug() << Q_FUNC_INFO << "Unknown status:" << status;
    }
}

void FaceRecognition::setStatus(FaceRecognition::FaceRecognitionStatus status)
{
    if (status != m_status) {
        qDebug() << Q_FUNC_INFO << "Server status changed" << status;
        m_status = status;
        emit statusChanged(m_status);
    }
}

void FaceRecognition::insertFaceDetailsData(int faceId, QString faceName)
{
    if (!m_faceDetailsMap.contains(faceId))
    {
        FaceDetails faceDetails;
        faceDetails.faceId = faceId;
        faceDetails.faceName = faceName;
        m_faceDetailsMap.insert(faceId, faceDetails);
    }
    else
    {
        qDebug() << Q_FUNC_INFO <<"FaceId:" << faceId << " FaceName:" << faceName << " is already in faceDetailsMap";
    }
}
