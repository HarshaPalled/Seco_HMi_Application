import QtQuick 2.15
import Themes 1.0

Rectangle {
    id: customButtonRoot

    property url iconSource: ""

    signal clicked()

    Image {
        id: icon
        anchors.left: parent.left
        anchors.leftMargin: 13
        anchors.top: parent.top
        anchors.topMargin: DefaultTheme.smallMargins
        width: DefaultTheme.buttonImageWidth
        height: DefaultTheme.buttonImageHeight
        source: customButtonRoot.iconSource
        fillMode: Image.PreserveAspectFit
    }

    MouseArea {
        anchors.fill: parent
        onClicked: {
            customButtonRoot.clicked()
        }
    }
}
