import QtQuick 2.15
import QtQuick.Controls 2.15
import QtMultimedia 5.15
import Themes 1.0
import Components 1.0

BasePage {
    id: mobileAccessRequiredRoot
    width: DefaultTheme.mobileScreenWidth
    height: DefaultTheme.mobileScreenHeight
    radius: DefaultTheme.radius
    logoWidth: DefaultTheme.mobileLogoWidth
    logoHeight: DefaultTheme.mobileLogoHeight
    headerHeight: DefaultTheme.smallHeaderHeight

    property string userName
    signal alertMessageClicked()

    contentArea: Item {
        anchors.fill:parent

        Label {
            id: label1
            anchors.top: parent.top
            anchors.topMargin: 199
            anchors.horizontalCenter: parent.horizontalCenter
            width: 317
            height: 36
            font.bold: true
            horizontalAlignment: Text.Center
            font.pixelSize: DefaultTheme.textFontSizeM
            font.weight: Font.Normal
            font.family: DefaultTheme.fontFamily
            lineHeight: DefaultTheme.textLineHeightL
            color: DefaultTheme.textColor
            text: qsTr("Hi ") + mobileAccessRequiredRoot.userName
        }

        Text {
            id:textParagraph1
            anchors.top: label1.bottom
            anchors.topMargin: 10
            anchors.horizontalCenter: parent.horizontalCenter
            width: 317
            height: 52
            font.pixelSize: DefaultTheme.textFontSizeXS
            font.weight: Font.Normal
            font.family: DefaultTheme.fontFamily2
            lineHeight: DefaultTheme.textLineHeightM
            lineHeightMode: Text.FixedHeight
            color: DefaultTheme.textColor
            horizontalAlignment: Text.Center
            wrapMode: Text.WordWrap
            text: qsTr("You are authorized to resolve this alert. I’m sending you the instructions.")
        }

        Text {
            id:textParagraph2
            anchors.top: textParagraph1.bottom
            anchors.topMargin: 10
            anchors.horizontalCenter: parent.horizontalCenter
            width: 317
            height: 77
            font.pixelSize: DefaultTheme.textFontSizeXS
            font.weight: Font.Normal
            font.family: DefaultTheme.fontFamily2
            lineHeight: DefaultTheme.textLineHeightM
            lineHeightMode: Text.FixedHeight
            color: DefaultTheme.textColor
            horizontalAlignment: Text.Center
            wrapMode: Text.WordWrap
            text: qsTr("Once performed the necessary actions, press the button below to verify that the problem is resolved.")
        }

        CustomTextButton {
            id: button
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 36
            anchors.horizontalCenter: parent.horizontalCenter
            width: 301
            height: 52
            text: qsTr("Check if solved")

            onClicked: {
                alertMessageClicked()
            }
        }
    }
}
