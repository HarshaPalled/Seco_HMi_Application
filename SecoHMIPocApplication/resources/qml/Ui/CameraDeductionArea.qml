import QtQuick 2.15
import QtMultimedia 5.15
import QtQuick.Controls 2.15
import QtGraphicalEffects 1.15
import Components 1.0
import Themes 1.0

BasePage {
    id: cameraDeductionAreaRoot
    width: DefaultTheme.width
    height: DefaultTheme.height
    color: DefaultTheme.backgroundColor
    radius: 0
    border.width: 0
    logoWidth: DefaultTheme.companyLogoSmallHeaderWidth
    logoHeight: DefaultTheme.companyLogoSmallHeaderHeight
    headerHeight: DefaultTheme.smallHeaderHeight

    property string objectDeductingText: qsTr("Scanning in progress...")
    property string objectDeductedText: qsTr("Anomalies detected!")
    property string compliantProductText: qsTr("Compliant product!")

    contentArea: Item {
        anchors.fill:parent

        Label {
            id:text1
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
            color: "#A6A6A6"
            border.color: "#A6A6A6"
            radius: 20

            Image {
                id: boardImage
                width: parent.width - 6
                height: parent.height - 6
                anchors.centerIn: parent
                source: "qrc:/Images/boardObjectImage.png"
                fillMode: Image.PreserveAspectCrop
                z:1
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
            width: 462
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
                    text2.text =  cameraDeductionAreaRoot.objectDeductedText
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
            width: 462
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
            width: 462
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
            lineHeight: DefaultTheme.textLineHeightL
            color: DefaultTheme.textColor
            text: cameraDeductionAreaRoot.objectDeductingText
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
            text:"Missing screw"
            color:"#F50000"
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
            color: "transparent"
            border.width: 5
            border.color: "#F50000"
            visible: false
        }

        CustomTextButton {
            id: button
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 91
            anchors.right: parent.right
            anchors.rightMargin: 113
            width: 301
            height: 52

            onClicked: {
                if (text2.text === cameraDeductionAreaRoot.objectDeductedText) {

                    screwIdentifyRect.visible = false
                    screwIdentifyLabel.visible = false

                    objectDeductingPlayer.visible = false
                    objectDeductingPlayer.stop()

                    warningPlayer.visible = false
                    warningPlayer.stop()

                    compliantProductPlayer.visible = true
                    compliantProductPlayer.play()

                    text2.text = cameraDeductionAreaRoot.compliantProductText

                } else if (text2.text === cameraDeductionAreaRoot.compliantProductText) {

                    compliantProductPlayer.visible = false
                    compliantProductPlayer.stop()

                    warningPlayer.visible = false
                    warningPlayer.stop()

                    objectDeductingPlayer.visible = true
                    objectDeductingPlayer.play()

                    text2.text = cameraDeductionAreaRoot.objectDeductingText
                }
            }
        }
    }
}
