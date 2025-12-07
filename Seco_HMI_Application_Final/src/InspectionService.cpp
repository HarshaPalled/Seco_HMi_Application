/***************************************************************************/
/*! \file       InspectionService.cpp
 * \brief       InspectionService class implementation
 *
 * \copyright   (c) 2025 SECO Mind Germany GmbH
 * \copyright   All rights reserved.
 *
 * \remark    Web: https://www.seco.com
 * \remark    Email: info@seco.com
 ***************************************************************************/

#include "InspectionService.h"
#include <QDir>
#include <QNetworkReply>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QDebug>
#include <QHttpMultiPart>
#include <QHttpPart>
#include <QFile>
#include <QFileInfo>

InspectionService::InspectionService(QObject *parent)
    : QObject{parent}
{
    m_baseApiUrl = QUrl("http://localhost:8002/");
}

InspectionService::~InspectionService()
{

}

void InspectionService::healthStatus()
{
    qDebug() << Q_FUNC_INFO;
    QUrl url(m_baseApiUrl.toString() + "/health");
    QNetworkRequest request(url);

    QNetworkReply *reply = m_networkManager.get(request);
    connect(reply, &QNetworkReply::finished, this, [=]()
            {
                onHealthReply(reply, "health");
            });
}

void InspectionService::inspect()
{
    qDebug() << Q_FUNC_INFO;
    QString imagePath = m_imageDir + QDir::separator() + m_capturedImage;

    QUrl url(m_baseApiUrl.toString() + "/inspect");
    QNetworkRequest request(url);

    QHttpMultiPart *multiPart = new QHttpMultiPart(QHttpMultiPart::FormDataType);

    QHttpPart textPart;
    textPart.setHeader(QNetworkRequest::ContentDispositionHeader, QVariant("form-data; name=\"username\""));
    textPart.setBody("alice");
    multiPart->append(textPart);

    QHttpPart filePart;
    filePart.setHeader(QNetworkRequest::ContentDispositionHeader, QVariant("form-data; name=\"file\"; filename=\"" + m_capturedImage + "\""));
    filePart.setHeader(QNetworkRequest::ContentTypeHeader, QVariant("image/jpeg"));

    QFile *file = new QFile(imagePath);
    if (!file->open(QIODevice::ReadOnly))
    {
        qDebug() << "Failed to open file:" << imagePath;
        delete file;
        delete multiPart;
        return;
    }

    qDebug() << "File path: " << imagePath;
    filePart.setBodyDevice(file);
    file->setParent(multiPart);
    multiPart->append(filePart);

    QNetworkReply *reply = m_networkManager.post(request, multiPart);
    multiPart->setParent(reply);

    connect(reply, &QNetworkReply::finished, this, [reply, this]()
            {
                onInspectReply(reply,"inspect");
                reply->deleteLater();
            });
}

void InspectionService::capture()
{
    qDebug() << Q_FUNC_INFO;
    QUrl url(m_baseApiUrl.toString() + "/capture");
    QNetworkRequest request(url);

    QNetworkReply *reply = m_networkManager.post(request, QByteArray());
    connect(reply, &QNetworkReply::finished, this, [=]()
            {
                onCaptureReply(reply, "capture");
            });
}

void InspectionService::captureInspect()
{
    qDebug() << Q_FUNC_INFO;
    QUrl url(m_baseApiUrl.toString() + "/capture_inspect");
    QNetworkRequest request(url);

    QNetworkReply *reply = m_networkManager.post(request, QByteArray());
    connect(reply, &QNetworkReply::finished, this, [=]() {
        onCaptureInspectReply(reply, "capture_inspect");
    });
}

void InspectionService::setImagePath(const QString &imagePath)
{
    m_imageDir = imagePath;
}

void InspectionService::onHealthReply(QNetworkReply *reply, const QString &health)
{
    qDebug() << Q_FUNC_INFO;
    if (reply->error() != QNetworkReply::NoError)
    {
        qDebug() << health << "failed:" << reply->errorString();
        return;
    }

    QByteArray responseData = reply->readAll();
    QJsonParseError parseError;
    QJsonDocument jsonDoc = QJsonDocument::fromJson(responseData, &parseError);

    if (parseError.error != QJsonParseError::NoError)
    {
        qDebug() << health << "JSON parse error:" << parseError.errorString();
        return;
    }

    QVariantMap resultMap = jsonDoc.toVariant().toMap();

    if (resultMap.contains("status"))
    {
        QString status = resultMap.value("status").toString();
        qDebug() << "Service Status:" << status;
    }
    else
    {
        qDebug() << health << " status' not found in response";
    }
}

void InspectionService::onCaptureReply(QNetworkReply *reply, const QString &capture)
{
    qDebug() << Q_FUNC_INFO;
    if (reply->error() != QNetworkReply::NoError)
    {
        int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (httpStatus == 500)
        {
            qDebug() << capture << "Error during image capture process.";
        }
        else
        {
            qDebug() << capture << "failed: " << reply->errorString();
        }
        return;
    }

    QByteArray responseData = reply->readAll();
    QJsonParseError parseError;
    QJsonDocument jsonDoc = QJsonDocument::fromJson(responseData, &parseError);

    if (parseError.error != QJsonParseError::NoError)
    {
        qDebug() << capture << "JSON parse error:" << parseError.errorString();
        return;
    }

    QVariantMap resultMap = jsonDoc.toVariant().toMap();

    if (resultMap.contains("image_name"))
    {
        m_capturedImage = resultMap.value("image_name").toString();
        qDebug() << "Captured Image Name:" << m_capturedImage;

        QString localPath = QDir(m_imageDir).filePath(m_capturedImage);
        QString imagePath = QUrl::fromLocalFile(localPath).toString();

        emit captureResponse(imagePath);
    }
    else
    {
        qDebug() << capture << "'image_name' not found in response";
    }
}

void InspectionService::onCaptureInspectReply(QNetworkReply *reply, const QString &captureInspect)
{
    qDebug() << Q_FUNC_INFO;
    if (reply->error() != QNetworkReply::NoError)
    {
        int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (httpStatus == 500)
        {
            qDebug() << captureInspect << " Error during capture or inspection process.";
        }
        else
        {
            qDebug() << captureInspect << " failed:" << reply->errorString();
        }
        return;
    }

    QByteArray responseData = reply->readAll();
    QJsonParseError parseError;
    QJsonDocument jsonDoc = QJsonDocument::fromJson(responseData, &parseError);

    if (parseError.error != QJsonParseError::NoError)
    {
        qDebug() << captureInspect << "JSON parse error:" << parseError.errorString();
        return;
    }

    QVariantMap resultMap = jsonDoc.toVariant().toMap();

    if (resultMap.contains("image_name"))
    {
        m_capturedImage = resultMap.value("image_name").toString();
        qDebug() << "Captured Image Name:" << m_capturedImage;
    }
    else
    {
        qDebug() << captureInspect << "'image_name' not found in response";
    }

    if (resultMap.contains("inspection_result"))
    {
        QVariantMap inspectionResult = resultMap.value("inspection_result").toMap();
        bool success = inspectionResult.value("success").toBool();
        QString message = inspectionResult.value("message").toString();

        QString localPath = QDir(m_imageDir).filePath(m_capturedImage);
        QString imagePath = QUrl::fromLocalFile(localPath).toString();

        qDebug() << "CaptureInspection Result Success :" << success << " Message :" << message;
        emit captureInspectResponse(success, imagePath, message);
    }
    else
    {
        qDebug() << captureInspect << "'inspection_result' not found in response";
    }
}

void InspectionService::onInspectReply(QNetworkReply *reply, const QString &inspect)
{
    if (reply->error() != QNetworkReply::NoError)
    {
        int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (httpStatus == 400)
        {
            qDebug() << inspect << "failed: Invalid file type - must be an image.";
        }
        else if (httpStatus == 500)
        {
            qDebug() << inspect << "failed: Internal server error during image processing.";
        }
        else
        {
            qDebug() << inspect << "failed:" << reply->errorString();
        }
        return;
    }

    QByteArray responseData = reply->readAll();
    QJsonParseError parseError;
    QJsonDocument jsonDoc = QJsonDocument::fromJson(responseData, &parseError);

    if (parseError.error != QJsonParseError::NoError)
    {
        qDebug() << inspect << "JSON parse error:" << parseError.errorString();
        return;
    }

    QVariantMap resultMap = jsonDoc.toVariant().toMap();

    if (resultMap.contains("inspection_result"))
    {
        QVariantMap inspectionResult = resultMap.value("inspection_result").toMap();
        bool success = inspectionResult.value("success").toBool();
        QString message = inspectionResult.value("message").toString();

        emit inspectResponse(success, message);

        qDebug() << "Inspection Result Success :" << success << " Message :" << message;
    }
    else
    {
        qDebug() << inspect << "'inspection_result' not found in response";
    }
}

