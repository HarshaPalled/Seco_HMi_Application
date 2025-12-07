import QtQuick 2.15
import QtQuick.Controls 2.15
import QtMultimedia 5.15
import Themes 1.0
import Components 1.0

BasePage {
    id: mobileAlertSolvedRoot
    width: DefaultTheme.mobileScreenWidth
    height: DefaultTheme.mobileScreenHeight
    radius: DefaultTheme.radius
    logoWidth: DefaultTheme.mobileLogoWidth
    logoHeight: DefaultTheme.mobileLogoHeight
    headerHeight: DefaultTheme.smallHeaderHeight

    signal alertSolvedClicked()

    function startCheckMarkAnimationVideo() {
        videoPlayer.play()
    }

    contentArea: Item {
        anchors.fill:parent

        Label {
            id: label
            anchors.top: parent.top
            anchors.topMargin: 196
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
            text: qsTr("Alert solved")
        }

        Video {
            id: videoPlayer
            anchors.top: label.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: 395
            height: 222.19
            source: "qrc:/Videos/checkMarkAnimation.mp4"
            autoPlay: true
            muted: false
            loops: MediaPlayer.Infinite
            flushMode: VideoOutput.FirstFrame
        }

        MouseArea {
            anchors.fill: parent
            onClicked: alertSolvedClicked()
        }

    }
}
