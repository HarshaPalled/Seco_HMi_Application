import QtQuick 2.15
import QtQuick 2.12
import QtQuick.Layouts 1.5
import QtQuick.Controls 1.4
import QtGraphicalEffects 1.12
import Themes 1.0

Rectangle {
    id:optionButtonRoot

    property alias titleText: text1.text
    property alias descriptionText: text2.text
    property alias imageSource: image.source

    signal buttonClicked()

    color: DefaultTheme.buttonBackgroundColor
    radius: DefaultTheme.smallRadius

    layer.enabled: true
    layer.effect: DropShadow {
        horizontalOffset:1
        verticalOffset: 1
        radius: 4
        color: "gray"
        samples: 9
    }

    Image {
        id: image
        anchors.top: parent.top
        anchors.topMargin: 70
        anchors.horizontalCenter: parent.horizontalCenter
        width: 68.3
        height: 60
        fillMode: Image.PreserveAspectFit
        source: DefaultTheme.companyLogoSource
    }

    Label {
        id:text1
        anchors.top: image.bottom
        anchors.topMargin: DefaultTheme.smallMargins
        anchors.horizontalCenter: parent.horizontalCenter
        horizontalAlignment: Text.AlignHCenter
        width: 320
        height: 36
        color: DefaultTheme.textColor
        font.bold: true
        lineHeight: DefaultTheme.textLineHeightL
        font.pixelSize: DefaultTheme.textFontSizeM
        text: ""
    }

    Label {
        id: text2
        anchors.top: text1.bottom
        anchors.topMargin: 8
        anchors.horizontalCenter: parent.horizontalCenter
        horizontalAlignment: Text.AlignHCenter
        width: 316
        height: 52
        text: ""
        color: DefaultTheme.textColor2
        font.family: DefaultTheme.fontFamily2
        font.pixelSize: DefaultTheme.textFontSizeXS
        font.weight: Font.Normal
        lineHeight: DefaultTheme.textLineHeightM
        lineHeightMode: Text.FixedHeight
        wrapMode: Text.WordWrap
    }

    MouseArea {
        anchors.fill: parent
        onClicked: buttonClicked()
    }
}
