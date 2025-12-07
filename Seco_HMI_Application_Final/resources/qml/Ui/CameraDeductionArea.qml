import QtQuick 2.15
import QtMultimedia 5.15
import QtQuick.Controls 2.15
import QtGraphicalEffects 1.15
import Components 1.0
import Themes 1.0

BasePage {
    id: root
    width: DefaultTheme.width
    height: DefaultTheme.height
    color: DefaultTheme.backgroundColor
    radius: 0
    border.width: 0
    logoWidth: DefaultTheme.companyLogoSmallHeaderWidth
    logoHeight: DefaultTheme.companyLogoSmallHeaderHeight
    headerHeight: DefaultTheme.smallHeaderHeight

    property string imagePath
    property string inspectionServiceData: ""
    property string currentState: "loading"

    signal requestAnalyzeNext()

    onCurrentStateChanged: {
        root.state = currentState;

        if (currentState === "loading") {
            camera.start();
        }
    }

    contentArea: Item {
        anchors.fill:parent

        Label {
            id: text1
            anchors.top: parent.top
            anchors.topMargin: 32
            anchors.left: parent.left
            anchors.leftMargin: 48
            horizontalAlignment: Text.AlignLeft
            width: 1184
            height: 36
            font.bold: true
            font.pixelSize: DefaultTheme.textFontSizeM
            font.weight: Font.Normal
            font.family: DefaultTheme.fontFamily
            lineHeight: DefaultTheme.textLineHeightL
            color: DefaultTheme.textColor
            text: qsTr("Place the object in front of the camera within the detection area.")
        }

        Rectangle {
            id: boardImageRect
            anchors.top: text1.bottom
            anchors.topMargin: DefaultTheme.textFontSizeMS
            anchors.left: parent.left
            anchors.leftMargin: 48
            width: 681
            height: 590
            border.width: 3
            color: DefaultTheme.borderColor2
            border.color: DefaultTheme.borderColor2
            radius: 20

            Camera {
                id: camera
                deviceId: "/dev/video0"
            }

            VideoOutput {
                anchors.fill: parent
                source: camera
                focus: true
                visible: !boardImage.visible
            }

            Image {
                id: boardImage
                width: parent.width - 6
                height: parent.height - 6
                anchors.centerIn: parent
                source: root.imagePath
                fillMode: Image.PreserveAspectCrop
                z:1
                visible: false
                layer.enabled: true
                layer.effect: OpacityMask {
                    maskSource: Rectangle {
                        width: boardImage.width
                        height: boardImage.height
                        radius: 18
                    }
                }
            }
        }

        Video {
            id: objectDeductingPlayer
            anchors.top: parent.top
            anchors.topMargin: 145
            anchors.right: parent.right
            anchors.rightMargin: 35
            width: 463
            height: 260
            source: "qrc:/Videos/circleLoadingAnimation.mp4"
            autoPlay: true
            muted: false
            fillMode: VideoOutput.PreserveAspectFit
            loops: MediaPlayer.Infinite
            flushMode: VideoOutput.FirstFrame

            MouseArea{
                anchors.fill: parent

                onClicked: {
                    objectDeductingPlayer.stop()
                    objectDeductingPlayer.visible = false
                    screwIdentifyRect.visible = true
                    screwIdentifyLabel.visible = true
                    warningPlayer.visible = true
                    warningPlayer.play()
                }
            }
        }

        Video {
            id: warningPlayer
            anchors.top: parent.top
            anchors.topMargin: 145
            anchors.right: parent.right
            anchors.rightMargin: 35
            width: 463
            height: 260
            source: "qrc:/Videos/warningAnimation.mp4"
            autoPlay: true
            muted: false
            fillMode: VideoOutput.PreserveAspectFit
            loops: MediaPlayer.Infinite
            flushMode: VideoOutput.FirstFrame
            visible: false
        }

        Video {
            id: compliantProductPlayer
            anchors.top: parent.top
            anchors.topMargin: 145
            anchors.right: parent.right
            anchors.rightMargin: 35
            width: 463
            height: 260
            source: "qrc:/Videos/checkMarkAnimation.mp4"
            autoPlay: true
            muted: false
            fillMode: VideoOutput.PreserveAspectFit
            loops: MediaPlayer.Infinite
            flushMode: VideoOutput.FirstFrame
            visible: false
        }

        Label {
            id:text2
            anchors.top: parent.top
            anchors.topMargin: 405
            anchors.right: parent.right
            anchors.rightMargin: DefaultTheme.textFontSizeL
            horizontalAlignment: Text.AlignHCenter
            width: 479
            height: 36
            font.bold: true
            font.pixelSize: DefaultTheme.textFontSizeM
            font.weight: Font.Normal
            font.family: DefaultTheme.fontFamily
            elide: Text.ElideRight
            lineHeight: DefaultTheme.textLineHeightL
            color: DefaultTheme.textColor
            text: root.inspectionServiceData
        }

        Label {
            id: screwIdentifyLabel
            anchors.top: boardImageRect.top
            anchors.topMargin: 96
            anchors.left: parent.left
            anchors.leftMargin: 452
            width: 118
            height: 26
            font.weight: Font.DemiBold
            font.family: DefaultTheme.fontFamily2
            font.pixelSize: 14
            text:qsTr("Missing screw")
            color: DefaultTheme.missingScrewColor
            visible: false
        }

        Rectangle {
            id: screwIdentifyRect
            anchors.top: boardImageRect.top
            anchors.topMargin: 122
            anchors.left: parent.left
            anchors.leftMargin: 409
            width: 82
            height: 82
            color: DefaultTheme.transparentColor
            border.width: 5
            border.color: DefaultTheme.missingScrewColor
            visible: false
        }

        CustomTextButton {
            id: analyzeNextObjectButton
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 91
            anchors.right: parent.right
            anchors.rightMargin: 48
            width: 231
            height: 52
            text: qsTr("Inspect")

            onClicked: {
                InspectionService.inspect();
            }
        }

        CustomTextButton {
            id: tryAgainButton
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 91
            anchors.right: analyzeNextObjectButton.left
            anchors.rightMargin: 24
            width: 231
            height: 52
            text: root.currentState === "loading" ? qsTr("Capture") : qsTr("Live")

            onClicked: {
                if (root.currentState === "loading") {
                    camera.stop();
                    InspectionService.capture();
                } else {
                    camera.start();
                    root.currentState = "loading";
                }
            }
        }
    }

    states: [
        State {
            name: "loading"
            PropertyChanges { target: boardImage; visible: false }
            PropertyChanges { target: objectDeductingPlayer; visible: false }
            PropertyChanges { target: warningPlayer; visible: false }
            PropertyChanges { target: compliantProductPlayer; visible: false }
            PropertyChanges { target: tryAgainButton; buttonTextOpacity: 1.0 }
            PropertyChanges { target: text2; text: "" }
        },
        State {
            name: "captured"
            PropertyChanges { target: boardImage; visible: true }
            PropertyChanges { target: objectDeductingPlayer; visible: false }
            PropertyChanges { target: warningPlayer; visible: false }
            PropertyChanges { target: compliantProductPlayer; visible: false }
            PropertyChanges { target: tryAgainButton; buttonTextOpacity: 1.0 }
        },
        State {
            name: "anomaliesDetected"
            PropertyChanges { target: boardImage; visible: true }
            PropertyChanges { target: objectDeductingPlayer; visible: false }
            PropertyChanges { target: warningPlayer; visible: true }
            PropertyChanges { target: compliantProductPlayer; visible: false }
            PropertyChanges { target: tryAgainButton; buttonTextOpacity: 1.0 }
        },
        State {
            name: "compliantProduct"
            PropertyChanges { target: boardImage; visible: true }
            PropertyChanges { target: objectDeductingPlayer; visible: false }
            PropertyChanges { target: warningPlayer; visible: false }
            PropertyChanges { target: compliantProductPlayer; visible: true }
            PropertyChanges { target: tryAgainButton; buttonTextOpacity: 1.0 }
        }
    ]
}
