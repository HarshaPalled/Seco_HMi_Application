import QtQuick 2.15
import QtQuick.Controls 2.15
import QtMultimedia 5.15
import Components 1.0
import Themes 1.0

BasePage {
    id: authenticationConfirmedRoot
    headerHeight: DefaultTheme.headerHeight

    signal authenticationConfirmedClicked()

    function startCheckMarkAnimationVideo() {
        videoPlayer.play()
    }

    contentArea: Item {
        anchors.fill:parent

        Label {
            id:text1
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalAlignment: Text.AlignHCenter
            height: 36
            font.bold: true
            font.pixelSize: DefaultTheme.textFontSizeM
            font.weight: Font.Normal
            font.family: DefaultTheme.fontFamily
            lineHeight: DefaultTheme.textLineHeightM
            color: DefaultTheme.textColor
            text: qsTr("Authorization confirmed")
        }

        Label {
            id:text2
            anchors.top: text1.bottom
            anchors.topMargin: DefaultTheme.margins
            anchors.horizontalCenter: parent.horizontalCenter
            width: 328
            height: 26
            horizontalAlignment: Text.AlignHCenter
            color: DefaultTheme.textColor2
            wrapMode: Text.Wrap
            font.family: DefaultTheme.fontFamily2
            font.pixelSize: DefaultTheme.textFontSizeXS
            font.weight: Font.Normal
            lineHeight: DefaultTheme.textLineHeightL
            lineHeightMode: Text.FixedHeight
            text: qsTr("Plant Manager successfully recognized.")
        }

        Video {
            id: videoPlayer
            anchors.top: text2.bottom
            anchors.topMargin: DefaultTheme.mediumMargins
            anchors.horizontalCenter: parent.horizontalCenter
            width: 463
            height: 260
            source: "qrc:/Videos/checkMarkAnimation.mp4"
            autoPlay: true
            muted: false
            loops: MediaPlayer.Infinite
            flushMode: VideoOutput.FirstFrame
        }

        MouseArea {
            anchors.fill: parent
            onClicked: authenticationConfirmedClicked()
        }
    }
}
