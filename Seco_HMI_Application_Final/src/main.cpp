/***************************************************************************/
/*! \file       main.cpp
 * \brief       main
 *
 * \copyright   (c) 2025 SECO Mind Germany GmbH
 * \copyright   All rights reserved.
 *
 * \remark    Web: https://www.seco.com
 * \remark    Email: info@seco.com
 ***************************************************************************/

#include "Application.h"

int main(int argc, char *argv[])
{
    Application app(argc, argv);

    if (!app.init()) {
        return -1;
    }

    return app.exec();
}
