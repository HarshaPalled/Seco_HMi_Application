import QtQuick 2.15
import QtQuick.Controls 2.15
import QtMultimedia 5.15
import Themes 1.0
import Components 1.0

BasePage {
    id: mobileDataAuthenticateRoot
    width: DefaultTheme.mobileScreenWidth
    height: DefaultTheme.mobileScreenHeight
    radius: DefaultTheme.radius
    logoWidth: DefaultTheme.mobileLogoWidth
    logoHeight: DefaultTheme.mobileLogoHeight
    headerHeight: DefaultTheme.smallHeaderHeight

    property bool isAnimationRunning: false
    signal dataAuthenticateClicked

    contentArea: Item {
        anchors.fill:parent

        Label {
            id:text1
            anchors.top: parent.top
            anchors.topMargin: 232
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalAlignment: Text.Center
            width: 317
            height: 36
            font.bold: true
            font.pixelSize: DefaultTheme.textFontSizeM
            font.weight: Font.Normal
            font.family: DefaultTheme.fontFamily
            lineHeight: DefaultTheme.textLineHeightL
            color: DefaultTheme.textColor
            text: qsTr("Checking, please wait")
        }

        LoadingCircleAnimation {
            id: loadingCircle
            anchors.top: text1.bottom
            anchors.topMargin: 48
            anchors.horizontalCenter: parent.horizontalCenter
            width: DefaultTheme.buttonWidth
            height: DefaultTheme.buttonHeight
            color: DefaultTheme.transparentColor
            isAnimationRunning: mobileDataAuthenticateRoot.isAnimationRunning
        }

        MouseArea{
            anchors.fill: parent

            onClicked: {
                mobileDataAuthenticateRoot.isAnimationRunning = true
                mobileDataAuthenticateRoot.dataAuthenticateClicked()
            }
        }
    }
}
