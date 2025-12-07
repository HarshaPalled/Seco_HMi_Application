/***************************************************************************/
/*! \file       FaceRecognition.h
 * \brief       FaceRecognition class definition
 *
 * \copyright   (c) 2025 SECO Mind Germany GmbH
 * \copyright   All rights reserved.
 *
 * \remark    Web: https://www.seco.com
 * \remark    Email: info@seco.com
 ***************************************************************************/

#ifndef FACERECOGNITION_H
#define FACERECOGNITION_H

#include <QUrl>
#include <QObject>
#include <QtWebSockets/QWebSocket>
#include <QNetworkAccessManager>

struct FaceDetails
{
    int faceId;
    QString faceName;
};

class FaceRecognition : public QObject
{
    Q_OBJECT

public:
    explicit FaceRecognition(QObject *parent = nullptr);
    ~FaceRecognition();

    enum FaceRecognitionStatus
    {
        FACE_RECOGNITION_SERVER_RUNNING,
        FACE_RECOGNITION_SERVER_PAUSED,
        FACE_RECOGNITION_SERVER_STOPPED
    };
    Q_ENUM(FaceRecognitionStatus)

    void connectService();
    void disconnectService();

    void start();
    void stop();

    void insertFaceDetailsData(int faceId, QString faceName);

signals:
    void statusChanged(int status);
    void faceDetected(const QString &faceName);

private slots:
    void onConnected();
    void onDisConnected();
    void onTextMessageReceived(const QString& message);
    void setStatus(FaceRecognitionStatus status);

private:
    void requestServerAction(const QString& action);

private:
    QUrl                    m_baseApiUrl ;
    QUrl                    m_webSocketUrl;
    QNetworkAccessManager   m_networkManager;
    QWebSocket              m_webSocket;
    QMap<int,FaceDetails>   m_faceDetailsMap;
    FaceRecognitionStatus   m_status = FACE_RECOGNITION_SERVER_STOPPED;
};

#endif // FACERECOGNITION_H

