/***************************************************************************/
/*! \file       Backend.cpp
 * \brief       backend class implementation
 *
 * \copyright   (c) 2025 SECO Mind Germany GmbH
 * \copyright   All rights reserved.
 *
 * \remark    Web: https://www.seco.com
 * \remark    Email: info@seco.com
 ***************************************************************************/

#include "Backend.h"
#include <QDebug>
#include <QCoreApplication>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>

Backend::Backend(QObject *parent) : QObject(parent)
{
    m_faceRecognition = new FaceRecognition(this);
    m_audioService = new AudioService(this);
    m_inspectionService = new InspectionService(this);
}

Backend::~Backend()
{
}

bool Backend::init()
{
    if(!readConfigFile())
    {
        qDebug() << Q_FUNC_INFO << "Failed to read data from config.json file";
    }

    return true;
}

bool Backend::readConfigFile()
{
    QString filePath = QString("%1/config.json").arg(QCoreApplication::applicationDirPath());
    QFile configFile(filePath);

    if (!configFile.open(QIODevice::ReadOnly | QIODevice::Text))
    {
        qDebug() << "file does not exist:" << filePath;
        return false;
    }

    QByteArray fileData = configFile.readAll();
    configFile.close();

    QJsonParseError parseError;
    QJsonDocument doc = QJsonDocument::fromJson(fileData, &parseError);

    if (parseError.error != QJsonParseError::NoError)
    {
        qDebug() << "JSON parse error:" << parseError.errorString();
        return false;
    }

    if (!doc.isObject())
    {
        qDebug() << "Invalid JSON format (not an object)";
        return false;
    }

    QJsonObject root = doc.object();

    if (root.contains("KeyWords") && root["KeyWords"].isObject())
    {
        QJsonObject keywordsObj = root["KeyWords"].toObject();
        QString keywordReport = keywordsObj["keywordReport"].toString();
        QString keywordTemperature = keywordsObj["keywordTemperature"].toString();
        QString keywordCancel = keywordsObj["keywordCancel"].toString();

        m_audioService->insertAudioServiceWakeWord(AudioService::AUDIO_SERVICE_SHOW_REPORT_PAGE, keywordReport);
        m_audioService->insertAudioServiceWakeWord(AudioService::AUDIO_SERVICE_SHOW_TEMPERATURE_PAGE, keywordTemperature);
        m_audioService->insertAudioServiceWakeWord(AudioService::AUDIO_SERVICE_SHOW_HOMESCREEN, keywordCancel);
    }

    if (root.contains("FaceDetails") && root["FaceDetails"].isArray())
    {
        QJsonArray facesArray = root["FaceDetails"].toArray();

        for (const QJsonValue &val : facesArray)
        {
            if (!val.isObject())
                continue;

            QJsonObject faceObj = val.toObject();
            int faceId = faceObj["faceId"].toInt();
            QString faceName = faceObj["faceName"].toString();

            m_faceRecognition->insertFaceDetailsData(faceId,faceName);
        }
    }

    if (root.contains("InspectionService"))
    {
        QJsonObject obj = root["InspectionService"].toObject();
        QString imagePath = obj["imagePath"].toString();
        m_inspectionService->setImagePath(imagePath);
    }

    return true;
}

FaceRecognition *Backend::getFaceRecognition()
{
    return m_faceRecognition;
}

AudioService *Backend::getAudioService()
{
    return m_audioService;
}

InspectionService *Backend::getInspectionService()
{
    return m_inspectionService;
}

void Backend::startFaceRecognitionProcess()
{    
    m_faceRecognition->start();
}

void Backend::stopFaceRecognitionProcess()
{
    m_faceRecognition->stop();
}

void Backend::startAudioServiceProcess()
{
    m_audioService->start();
}

void Backend::stopAudioServiceProcess()
{
    m_audioService->stop();
}
