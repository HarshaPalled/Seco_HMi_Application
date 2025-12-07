/***************************************************************************/
/*! \file       AudioService.h
 * \brief       AudioService class definition
 *
 * \copyright   (c) 2025 SECO Mind Germany GmbH
 * \copyright   All rights reserved.
 *
 * \remark    Web: https://www.seco.com
 * \remark    Email: info@seco.com
 ***************************************************************************/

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

    enum AudioServiceStatus
    {
        AUDIO_SERVICE_SERVER_RUNNING,
        AUDIO_SERVICE_SERVER_PAUSED,
        AUDIO_SERVICE_SERVER_STOPPED
    };
    Q_ENUM(AudioServiceStatus)

    enum AudioServiceWakeWordType
    {
        AUDIO_SERVICE_SHOW_REPORT_PAGE,
        AUDIO_SERVICE_SHOW_TEMPERATURE_PAGE,
        AUDIO_SERVICE_SHOW_HOMESCREEN,
        AUDIO_SERVICE_WAKEWORDTYPE_NONE
    };
    Q_ENUM(AudioServiceWakeWordType)

    void connectService();
    void disconnectService();

    void start();
    void stop();

    void insertAudioServiceWakeWord(AudioServiceWakeWordType, QString keyword);

signals:
    void statusChanged(int status);
    void wordDetected(const AudioServiceWakeWordType wakeWordType);

private slots:
    void onConnected();
    void onDisConnected();
    void onTextMessageReceived(const QString& message);
    void setStatus(AudioServiceStatus status);

private:
    void requestServerAction(const QString& action);

private:
    QUrl                  m_baseApiUrl ;
    QUrl                  m_webSocketUrl;
    QNetworkAccessManager m_networkManager;
    QWebSocket            m_webSocket;
    QMap<int, QString>    m_keywordMap; //int to AudioServiceWakeWordType
    AudioServiceStatus    m_status = AUDIO_SERVICE_SERVER_STOPPED;
    QString               m_lastWord;
};

#endif // AUDIOSERVICE_H
