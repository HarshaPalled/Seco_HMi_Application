/***************************************************************************/
/*! \file       Application.cpp
 * \brief       application class implementation
 *
 * \copyright   (c) 2025 SECO Mind Germany GmbH
 * \copyright   All rights reserved.
 *
 * \remark    Web: https://www.seco.com
 * \remark    Email: info@seco.com
 ***************************************************************************/

#include <QTranslator>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QDebug>

#include "Application.h"

Application::Application(int &argc, char **argv) : QApplication(argc, argv)
{
    m_backend = new Backend(this);
    m_engine = new QQmlApplicationEngine(this);

    QCoreApplication::setApplicationName("Qualcomm Demo");
    QCoreApplication::setApplicationVersion("1.0.13");

    // command line
    m_parser.setApplicationDescription("Qualcomm Demo graphical user interface");
    m_parser.addHelpOption();
    m_parser.addVersionOption();

    // simulation flag (-s, --simulate)
    QCommandLineOption simulateOption(QStringList() << "s" << "simulate",
                                      QCoreApplication::translate("main", "Enable simulation mode."));
    m_parser.addOption(simulateOption);

    // simulation flag (-v, --verbose)
    QCommandLineOption verboseOption(QStringList() << "verbose",
                                     QCoreApplication::translate("main", "Enable verbose mode."));
    m_parser.addOption(verboseOption);

    // Process the actual command line arguments given by the user
    m_parser.process(*this);

    qmlRegisterUncreatableType<FaceRecognition>("FaceRecognition", 1, 0, "FaceRecognitionStatus", "Only for enums, object cannot be created in QML");
    qmlRegisterUncreatableType<AudioService>("AudioService", 1, 0, "AudioServiceStatus", "Only for enums, object cannot be created in QML");
    qmlRegisterUncreatableType<AudioService>("AudioService", 1, 0, "AudioServiceWakeWordType", "Only for enums, object cannot be created in QML");

    m_engine->addImportPath("qrc:/qml");
    m_engine->rootContext()->setContextProperty("Backend", m_backend);
    m_engine->rootContext()->setContextProperty("InspectionService", m_backend->getInspectionService());
    m_engine->rootContext()->setContextProperty("app", this);
    m_engine->load(QStringLiteral("qrc:/qml/main.qml"));
    m_verbose = m_parser.isSet(verboseOption);
}

Application::~Application()
{
    // this is done to ensure that the backend is deleted after the engine so that the qml warnings during termination are avoided
    delete m_engine;
}

bool Application::init()
{
    return m_backend->init();
}

bool Application::verbose() const
{
    return m_verbose;
}
