import QtQuick 2.15
import QtQuick.Controls 2.15
import QtMultimedia 5.15
import QtGraphicalEffects 1.15
import Components 1.0
import Themes 1.0

BasePage {
    id:authenticationSuccessRoot
    logoWidth:DefaultTheme.companyLogoSmallHeaderWidth
    logoHeight:DefaultTheme.companyLogoSmallHeaderHeight

    signal loadRequestReportPage()
    signal timerTriggered()

    property bool isAnimationRunning: false
    property bool isLoadingAnimationVisible: false
    property string userName

    function startAudioWaveAnimationVideo() {
        videoPlayer.visible = true
        videoPlayer.play()
    }

    function stopAudioWaveAnimationVideo() {
        videoPlayer.stop()
        videoPlayer.visible = false
        authenticationSuccessRoot.isLoadingAnimationVisible = true
        authenticationSuccessRoot.isAnimationRunning = true
    }

    contentArea: Item {
        anchors.fill:parent
        clip: true

        Label {
            id:text
            anchors.top: parent.top
            anchors.topMargin: 226
            width: parent.width
            height: 48
            font.bold: true
            font.pixelSize: DefaultTheme.textFontSizeL
            font.weight: Font.Normal
            font.family: DefaultTheme.fontFamily
            lineHeight: DefaultTheme.textLineHeightXL
            color: DefaultTheme.textColor
            horizontalAlignment: Text.Center
            wrapMode: Text.WrapAnywhere
            property var textMessage: qsTr("Hi %1, do you need particular informations?")
            text: textMessage.arg(authenticationSuccessRoot.userName)
        }

        LoadingCircleAnimation {
            id: loadingCircle
            anchors.top: text.bottom
            anchors.topMargin: DefaultTheme.mediumMargins
            anchors.horizontalCenter: parent.horizontalCenter
            width: DefaultTheme.buttonWidth
            height: DefaultTheme.buttonHeight
            color: DefaultTheme.transparentColor
            visible: authenticationSuccessRoot.isLoadingAnimationVisible
            isAnimationRunning: authenticationSuccessRoot.isAnimationRunning
        }

        Rectangle {
            id: videoContainer
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 2
            width: parent.width
            height: 300
            radius: 24
            clip: true
            color: DefaultTheme.transparentColor

            layer.enabled: true
            layer.effect: OpacityMask {
                maskSource: Rectangle {
                    width: videoContainer.width
                    height: videoContainer.height
                    radius: DefaultTheme.radius
                }
            }

            Video {
                id: videoPlayer
                width: parent.width * 1.22
                height: 600
                anchors.horizontalCenter: parent.horizontalCenter
                y: 0
                source: "qrc:/Videos/audioWave.mp4"
                autoPlay: true
                muted: false
                loops: MediaPlayer.Infinite
                fillMode: VideoOutput.PreserveAspectCrop
                visible: false
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {

                if(videoPlayer.visible){
                    videoPlayer.stop()
                    videoPlayer.visible = false
                    authenticationSuccessRoot.isLoadingAnimationVisible = true
                    authenticationSuccessRoot.isAnimationRunning = true
                } else {
                    authenticationSuccessRoot.isAnimationRunning = false
                    authenticationSuccessRoot.isLoadingAnimationVisible = false
                    authenticationSuccessRoot.loadRequestReportPage()
                }
            }
        }
    }
}
