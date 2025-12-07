import QtQuick 2.15
import QtQuick.Controls 2.15
import Themes 1.0

Button {
    id: button
    width: 301
    height: 52
    text: "Analyze next object"

    property color buttonBackgroundColor : "white"
    property real buttonRadius: 6
    property color textColor: "#2F2F2F"
    property real buttonTextSize: DefaultTheme.textFontSizeS

    contentItem: Text {
        text: button.text
        anchors.centerIn: parent
        font.pixelSize: button.buttonTextSize
        font.family: DefaultTheme.fontFamily3
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: button.textColor
    }

    background: Rectangle {
        width: button.width
        height: button.height
        radius: button.buttonRadius
        color: button.buttonBackgroundColor
    }
}
