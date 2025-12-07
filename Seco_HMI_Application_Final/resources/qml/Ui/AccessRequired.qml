import QtQuick 2.15
import QtQuick.Controls 2.15
import QtMultimedia 5.15
import Components 1.0
import Themes 1.0

BasePage {

    id:accessRequiredRoot
    headerHeight: DefaultTheme.headerHeight

    signal accessRequiredClicked()

    function startLockAnimationVideo() {
        videoPlayer.play()
    }

    contentArea: Item {
        anchors.fill:parent
        clip:true

        Label {
            id:text1
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalAlignment: Text.AlignHCenter
            width: 328
            height: 36
            font.bold: true
            font.pixelSize: DefaultTheme.textFontSizeM
            font.weight: Font.Normal
            font.family: DefaultTheme.fontFamily
            lineHeight: DefaultTheme.textLineHeightL
            color: DefaultTheme.textColor
            text: qsTr("Access required")
        }

        Label {
            id:text2
            anchors.top: text1.bottom
            anchors.topMargin: DefaultTheme.margins
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalAlignment: Text.AlignHCenter
            width: 328
            height: 26
            color: DefaultTheme.textColor2
            wrapMode: Text.Wrap
            font.family: DefaultTheme.fontFamily2
            font.pixelSize: DefaultTheme.textFontSizeXS
            font.weight: Font.Normal
            lineHeight: DefaultTheme.textLineHeightM
            lineHeightMode: Text.FixedHeight
            text: qsTr("Waiting for Plant Manager identification")
        }

        Video {
            id: videoPlayer
            anchors.top: text2.bottom
            anchors.topMargin: DefaultTheme.mediumMargins
            anchors.horizontalCenter: parent.horizontalCenter
            width: 461
            height: 260
            source: "qrc:/Videos/lockAnimation.mp4"
            autoPlay: true
            muted: false
            clip: true
            loops: MediaPlayer.Infinite
            flushMode: VideoOutput.FirstFrame
            fillMode: VideoOutput.PreserveAspectCrop
        }

        MouseArea {
            anchors.fill: parent

            onClicked: {
                videoPlayer.stop()
                accessRequiredClicked()
            }
        }
    }
}
