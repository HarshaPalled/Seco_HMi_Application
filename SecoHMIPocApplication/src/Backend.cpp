/***************************************************************************/
/*! \file       Backend.cpp
 * \brief       backend class implementation
 *
 * \copyright   (c) 2023 SECO Mind Germany GmbH
 * \copyright   All rights reserved.
 *
 * \remark    Web: https://www.seco.com
 * \remark    Email: info@seco.com
 ***************************************************************************/

#include <QDebug>
#include "Backend.h"

Backend::Backend(QObject *parent) : QObject(parent)
{
    connect(&m_faceRecognition,&FaceRecognition::statusUpdate,this,&Backend::statusUpdate);
}

Backend::~Backend()
{

}

bool Backend::init()
{
    // m_faceRecognition.init();
    m_audioService.init();
    return true;
}

void Backend::startProcessing()
{
    // m_faceRecognition.startProcessing();
    m_audioService.startProcessing();
}

void Backend::stopProcessing()
{
    // m_faceRecognition.stopProcessing();
    m_audioService.stopProcessing();
}
