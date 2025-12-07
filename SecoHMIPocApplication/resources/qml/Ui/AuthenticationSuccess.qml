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

    function startAudioWaveAnimationVideo() {
        videoPlayer.visible = true
        videoPlayer.play()
        timer.start()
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
            text: qsTr("Hi Max, do you need particular information?")
            wrapMode: Text.WrapAnywhere
        }

        Rectangle {
            id: loadingCircle
            anchors.top: text.bottom
            anchors.topMargin: DefaultTheme.mediumMargins
            anchors.horizontalCenter: parent.horizontalCenter
            width: 48
            height: 48
            color: "transparent"
            visible: authenticationSuccessRoot.isLoadingAnimationVisible

            RotationAnimator on rotation {
                from: 0
                to: 360
                duration: 1000
                loops: Animation.Infinite
                running: authenticationSuccessRoot.isAnimationRunning
            }

            Canvas {
                id: arcCanvas
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.clearRect(0, 0, width, height);

                    var radius = width / 3;
                    var cx = width / 2;
                    var cy = height / 2;

                    ctx.beginPath();
                    ctx.lineWidth = width / 8;
                    ctx.strokeStyle = "#888888";
                    ctx.shadowBlur = 0;
                    ctx.shadowColor = "white";
                    ctx.arc(cx, cy, radius, 0, Math.PI * 2, false);
                    ctx.stroke();

                    ctx.beginPath();
                    ctx.lineWidth = width / 8;
                    ctx.strokeStyle = "#0d0e0e";
                    ctx.shadowBlur = 0;
                    ctx.shadowColor = "white";
                    ctx.arc(cx, cy, radius, 0, Math.PI / 2, false);
                    ctx.stroke();
                }

                Component.onCompleted: requestPaint()
            }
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
            color: "transparent"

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
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                authenticationSuccessRoot.isAnimationRunning = false
                authenticationSuccessRoot.isLoadingAnimationVisible = false
                authenticationSuccessRoot.loadRequestReportPage()
            }
        }
    }

    Timer {
        id:timer
        interval: 3000
        repeat: false
        running: false

        onTriggered: {
            videoPlayer.stop()
            videoPlayer.visible = false
            authenticationSuccessRoot.isAnimationRunning = true
            authenticationSuccessRoot.isLoadingAnimationVisible = true
            authenticationSuccessRoot.timerTriggered()
        }
    }
}
