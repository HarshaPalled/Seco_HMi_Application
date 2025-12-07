/***************************************************************************/
/*! \file       Backend.h
 * \brief       Backend class definition
 *
 * \copyright   (c) 2023 SECO Mind Germany GmbH
 * \copyright   All rights reserved.
 *
 * \remark    Web: https://www.seco.com
 * \remark    Email: info@seco.com
 ***************************************************************************/

#include <QObject>
#include "FaceRecognition.h"
#include "AudioService.h"

class Backend : public QObject
{
    Q_OBJECT

public:
    Backend(QObject* parent = nullptr);
    virtual ~Backend();

    Q_INVOKABLE void startProcessing();
    Q_INVOKABLE void stopProcessing();

public slots:
    bool init();

signals:
    void statusUpdate(QString message);

private:
    AudioService    m_audioService;
    FaceRecognition m_faceRecognition;
};
