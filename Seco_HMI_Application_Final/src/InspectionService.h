/***************************************************************************/
/*! \file       InspectionService.h
 * \brief       InspectionService class definition
 *
 * \copyright   (c) 2025 SECO Mind Germany GmbH
 * \copyright   All rights reserved.
 *
 * \remark    Web: https://www.seco.com
 * \remark    Email: info@seco.com
 ***************************************************************************/

#ifndef INSPECTIONSERVICE_H
#define INSPECTIONSERVICE_H

#include <QObject>
#include <QtWebSockets/QWebSocket>
#include <QNetworkAccessManager>
#include <QUrl>

class InspectionService : public QObject
{
    Q_OBJECT

public:
    explicit InspectionService(QObject *parent = nullptr);
    ~InspectionService();

    void healthStatus();
    Q_INVOKABLE void inspect();
    Q_INVOKABLE void capture();
    Q_INVOKABLE void captureInspect();

    void setImagePath(const QString& imagePath);

private:
    void onHealthReply(QNetworkReply *reply, const QString &health);
    void onCaptureReply(QNetworkReply *reply, const QString &capture);
    void onCaptureInspectReply(QNetworkReply *reply, const QString &captureInspect);
    void onInspectReply(QNetworkReply *reply, const QString &inspect);

signals:
    void captureInspectResponse(bool success, const QString& imageName, const QString& message);
    void captureResponse(const QString& imageName);
    void inspectResponse(bool success, const QString& message);

private:
    QString               m_imageDir;
    QString               m_capturedImage;
    QUrl                  m_baseApiUrl;
    QNetworkAccessManager m_networkManager;
};

#endif // INSPECTIONSERVICE_H
