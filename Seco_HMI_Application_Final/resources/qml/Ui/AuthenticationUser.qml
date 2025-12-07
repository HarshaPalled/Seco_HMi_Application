import QtQuick 2.15
import QtQuick.Controls 2.15
import QtMultimedia 5.15
import Components 1.0
import Themes 1.0

BasePage {
    id: authenticationUserRoot
    headerHeight: DefaultTheme.headerHeight

    property bool isAnimationRunning: false

    signal authenticationUserClicked()

    function startCircleLoadingAnimationVideo() {
        videoPlayer.play()
    }

    contentArea: Item {
        anchors.fill:parent

        Label {
            id:text1
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            height: 36
            font.bold: true
            font.pixelSize: DefaultTheme.textFontSizeM
            font.weight: Font.Normal
            font.family: DefaultTheme.fontFamily
            lineHeight: DefaultTheme.textLineHeightL
            color: DefaultTheme.textColor
            horizontalAlignment: Text.AlignHCenter
            text: qsTr("Authenticating user")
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
            text: qsTr("Checking access permissions...")
        }

        Video {
            id: videoPlayer
            anchors.top: text2.bottom
            anchors.topMargin: DefaultTheme.mediumMargins
            anchors.horizontalCenter: parent.horizontalCenter
            width: 463
            height: 260
            source: "qrc:/Videos/circleLoadingAnimation.mp4"
            autoPlay: true
            muted: false
            loops: MediaPlayer.Infinite
            flushMode: VideoOutput.FirstFrame
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                videoPlayer.stop()
                authenticationUserClicked()
            }
        }
    }
}
