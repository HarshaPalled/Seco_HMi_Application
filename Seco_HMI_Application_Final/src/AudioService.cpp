/***************************************************************************/
/*! \file       AudioService.cpp
 * \brief       AudioService class implementation
 *
 * \copyright   (c) 2025 SECO Mind Germany GmbH
 * \copyright   All rights reserved.
 *
 * \remark    Web: https://www.seco.com
 * \remark    Email: info@seco.com
 ***************************************************************************/

#include "AudioService.h"
#include <QDebug>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QNetworkReply>

AudioService::AudioService(QObject *parent)
    : QObject{parent}
{
    m_baseApiUrl = QUrl("http://localhost:8001/");
    m_webSocketUrl = QUrl("ws://localhost:8001/ws");

    connect(&m_webSocket, &QWebSocket::connected, this, &AudioService::onConnected);
    connect(&m_webSocket, &QWebSocket::disconnected, this, &AudioService::onDisConnected);
    connect(&m_webSocket, &QWebSocket::textMessageReceived, this, &AudioService::onTextMessageReceived);

    connectService();
}

AudioService::~AudioService()
{
    qDebug() << Q_FUNC_INFO;
}

void AudioService::connectService()
{
    qDebug() << Q_FUNC_INFO;
    m_webSocket.open(m_webSocketUrl);
}

void AudioService::disconnectService()
{
    qDebug() << Q_FUNC_INFO;
    m_webSocket.close(QWebSocketProtocol::CloseCodeNormal);
}

void AudioService::onConnected()
{
    qDebug() << Q_FUNC_INFO;
}

void AudioService::onDisConnected()
{
    qDebug() << Q_FUNC_INFO;
    emit statusChanged(AudioServiceStatus::AUDIO_SERVICE_SERVER_STOPPED);
}

void AudioService::start()
{
    m_lastWord.clear();
    requestServerAction("start");
}

void AudioService::stop()
{
    requestServerAction("stop");
}

void AudioService::requestServerAction(const QString& action)
{
    QUrl url(m_baseApiUrl.toString() + action);
    QNetworkRequest request(url);

    QNetworkReply *reply = m_networkManager.post(request, QByteArray());

    connect(reply, &QNetworkReply::finished, this, [=](){
        if (reply->error() == QNetworkReply::NoError)
        {
            qDebug() << Q_FUNC_INFO << action << "request succeeded.";
        } else {
            qDebug() << Q_FUNC_INFO << action << "request failed:" << reply->errorString();
        }
        reply->deleteLater();
    });
}

void AudioService::onTextMessageReceived(const QString& message)
{
    QJsonDocument doc = QJsonDocument::fromJson(message.toUtf8());
    if (!doc.isObject())
    {
        qDebug() << "Invalid JSON format.";
        return;
    }

    QJsonObject obj = doc.object();
    QString status = obj.value("status").toString();

    if (status == "paused")
    {
        setStatus(AudioServiceStatus::AUDIO_SERVICE_SERVER_PAUSED);
    }
    else if (status == "running")
    {
        emit setStatus(AudioServiceStatus::AUDIO_SERVICE_SERVER_RUNNING);

        if (obj.contains("wakewords") && obj.value("word_detected").toBool())
        {
            QJsonArray embeddings = obj["wakewords"].toArray();

            if (!embeddings.isEmpty())
            {
                QStringList keyWordList = m_keywordMap.values();
                for (const QJsonValue &val : std::as_const(embeddings))
                {
                    QJsonObject embedding = val.toObject();
                    QString detectedWord = embedding.value("id").toString();
                    double similarity = embedding.value("similarity").toDouble();

                    qDebug() << Q_FUNC_INFO << "wakewords: " << detectedWord << "Similarity:" << similarity;
                    if (detectedWord != m_lastWord) {
                        m_lastWord = detectedWord;
                        if (keyWordList.contains(detectedWord, Qt::CaseInsensitive))
                        {
                            AudioServiceWakeWordType wordType = static_cast<AudioServiceWakeWordType>(m_keywordMap.key(detectedWord));
                            emit wordDetected(wordType);
                        }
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

void AudioService::setStatus(AudioService::AudioServiceStatus status)
{
    if (status != m_status) {
        qDebug() << Q_FUNC_INFO << "Server status changed" << status;
        m_status = status;
        emit statusChanged(m_status);
    }
}

void AudioService::insertAudioServiceWakeWord(AudioService::AudioServiceWakeWordType wordType, QString keyword)
{
    if(!m_keywordMap.contains(wordType))
    {
        m_keywordMap.insert(wordType, keyword);
        qDebug() << Q_FUNC_INFO << keyword << " is inserted";
    }
    else
    {
        qDebug() << Q_FUNC_INFO << keyword << " is already present";
    }
}

