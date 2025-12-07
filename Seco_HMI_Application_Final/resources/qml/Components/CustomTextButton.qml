import QtQuick 2.15
import QtQuick.Controls 2.15
import Themes 1.0

Button {
    id: button
    width: 301
    height: 52

    property color buttonBackgroundColor : DefaultTheme.textColor
    property color textColor: DefaultTheme.textColor4
    property real buttonRadius: 6
    property real buttonTextSize: DefaultTheme.textFontSizeS
    property real buttonTextOpacity: 1.0

    contentItem: Text {
        text: button.text
        anchors.centerIn: parent
        font.pixelSize: button.buttonTextSize
        font.family: DefaultTheme.fontFamily3
        font.weight: Font.DemiBold
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        color: button.pressed ? DefaultTheme.highlightTextColor : button.textColor
        opacity: button.buttonTextOpacity
    }

    background: Rectangle {
        width: button.width
        height: button.height
        color: button.pressed ? DefaultTheme.buttonPressedBackgroundColor : button.buttonBackgroundColor
        radius: button.buttonRadius
    }
}
