/***************************************************************************/
/*! \file       Backend.h
 * \brief       Backend class definition
 *
 * \copyright   (c) 2025 SECO Mind Germany GmbH
 * \copyright   All rights reserved.
 *
 * \remark    Web: https://www.seco.com
 * \remark    Email: info@seco.com
 ***************************************************************************/

#ifndef BACKEND_H
#define BACKEND_H

#include <QObject>
#include "FaceRecognition.h"
#include "AudioService.h"
#include "InspectionService.h"

class Backend : public QObject
{
    Q_OBJECT

public:
    Backend(QObject* parent = nullptr);
    virtual ~Backend();

    Q_INVOKABLE FaceRecognition *getFaceRecognition();
    Q_INVOKABLE AudioService *getAudioService();
    Q_INVOKABLE InspectionService *getInspectionService();

    Q_INVOKABLE void startFaceRecognitionProcess();
    Q_INVOKABLE void stopFaceRecognitionProcess();

    Q_INVOKABLE void startAudioServiceProcess();
    Q_INVOKABLE void stopAudioServiceProcess();

public slots:
    bool init();

private:
    bool readConfigFile();

private:
    AudioService*      m_audioService = nullptr;
    FaceRecognition*   m_faceRecognition = nullptr;
    InspectionService* m_inspectionService = nullptr;
};

#endif //BACKEND_H
