/***************************************************************************/
/*! \file       main.qml
 * \brief       the main qml file which is the root of all qml files
 *
 * \copyright   (c) 2025 SECO Mind Germany GmbH
 * \copyright   All rights reserved.
 *
 * \remark    Web: https://www.seco.com
 * \remark    Email: info@seco.com
 ***************************************************************************/

import QtQuick 2.15
import QtQuick.Window 2.15
import Themes 1.0
import Ui 1.0

Window {
    id: root
    visible: true
    width: DefaultTheme.width
    height: DefaultTheme.height
    color: DefaultTheme.backgroundColor
    flags: Qt.FramelessWindowHint

    MainWindow {
        anchors.fill: parent
    }
}
