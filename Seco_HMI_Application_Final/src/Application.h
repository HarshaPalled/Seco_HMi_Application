/***************************************************************************/
/*! \file       Application.h
 * \brief       application class definition
 *
 * \copyright   (c) 2025 SECO Mind Germany GmbH
 * \copyright   All rights reserved.
 *
 * \remark    Web: https://www.seco.com
 * \remark    Email: info@seco.com
 ***************************************************************************/

#ifndef APPLICATION_H
#define APPLICATION_H

#include <QApplication>
#include <QCommandLineParser>

#include "Backend.h"

class QQmlApplicationEngine;

class Application : public QApplication
{
    Q_OBJECT
    Q_PROPERTY(bool verbose READ verbose)

public:
    explicit Application(int &argc, char **argv);
    virtual ~Application();

    bool verbose() const;

public slots:
    bool init();

signals:

private:
    QCommandLineParser m_parser;
    QQmlApplicationEngine *m_engine = nullptr;
    Backend *m_backend = nullptr;
    bool m_verbose = false;
};

#endif // APPLICATION_H
