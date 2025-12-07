import QtQuick 2.15
import QtMultimedia 5.15
import QtQuick.Controls 2.15
import Components 1.0
import Themes 1.0

BasePage {
    id: qualityInspectionFirstPageRoot
    width: DefaultTheme.width
    height: DefaultTheme.height
    color: DefaultTheme.backgroundColor
    radius: 0
    border.width: 0
    logoWidth: DefaultTheme.companyLogoHeaderWidth
    logoHeight: DefaultTheme.companyLogoHeaderHeight
    headerHeight: DefaultTheme.headerHeight
    isCloseButtonVisible: false

    signal startClicked()

    function startAnimation() {
        parallelAnimation.start()
    }

    contentArea: Item {
        anchors.fill:parent

        Text {
            id:text1
            x:(parent.width - width) / 2
            y: 50
            horizontalAlignment: Text.AlignHCenter
            width: 1160
            height: 48
            scale: 0.1
            font.bold: true
            font.pixelSize: DefaultTheme.textFontSizeM
            font.weight: Font.Normal
            font.family: DefaultTheme.fontFamily
            lineHeight: DefaultTheme.textLineHeightL
            color: DefaultTheme.textColor
            text: qsTr("Place the object in front of the camera within the detection area.")
        }

        ParallelAnimation {
            id: parallelAnimation
            running: false

            onStopped: {
                parallelAnimation.stop()
            }

            PropertyAnimation {
                target: text1
                property: "scale"
                from: 0.1
                to: 1.0
                duration: 600
                easing.type: Easing.Linear
            }

            PropertyAnimation {
                target: text1
                property: "y"
                from: 50
                to: 168
                duration: 600
                easing.type: Easing.Linear
            }
        }

        CustomTextButton {
            id: button
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 91
            anchors.horizontalCenter: parent.horizontalCenter
            width: 301
            height: 52
            text: qsTr("Start Analysis")

            onClicked: {
                startClicked();
            }
        }
    }
}
