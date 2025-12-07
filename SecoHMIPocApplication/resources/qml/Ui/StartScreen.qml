import QtQuick 2.15
import QtQuick.Layouts 1.5
import Themes 1.0

Rectangle {
    id:startScreenRoot
    anchors.fill: parent
    color: DefaultTheme.backgroundColor

    signal loadHomeScreen()

    Image {
        id: secoImage
        anchors.top: parent.top
        anchors.topMargin: 291
        anchors.horizontalCenter: parent.horizontalCenter
        width: 533
        height: 108
        fillMode:Image.PreserveAspectFit
        source: "qrc:/Images/secoLogo.svg"
    }

    Text {
        anchors.top: secoImage.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        width: 533
        height: 108
        color: DefaultTheme.textColor
        font.weight: Font.Medium
        font.pixelSize: DefaultTheme.textFontSizeXL
        font.family: DefaultTheme.fontFamily
        font.letterSpacing: 0
        lineHeightMode: Text.FixedHeight
        lineHeight: 108
        text: qsTr("Tap somewhere to start")
    }

    MouseArea {
        anchors.fill: parent

        onClicked:{
            loadHomeScreen()
        }
    }
}
