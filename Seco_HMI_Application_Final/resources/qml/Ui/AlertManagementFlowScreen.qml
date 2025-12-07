import QtQuick 2.15
import QtQuick.Controls 2.15
import QtGraphicalEffects 1.15
import QtQuick.Layouts 1.14
import Components 1.0
import Themes 1.0
import MobileUi 1.0

BasePage {
    id: alertManagementFlowScreenRoot
    logoWidth: DefaultTheme.companyLogoSmallHeaderWidth
    logoHeight: DefaultTheme.companyLogoSmallHeaderHeight
    headerHeight: DefaultTheme.smallHeaderHeight
    radius: 0
    border.width: 0

    contentArea: Item {
        id: contentAreaItem
        anchors.fill: parent

        Rectangle  {
            id:suctionPressure
            anchors.left: parent.left
            anchors.leftMargin: DefaultTheme.largeMargin
            anchors.top: parent.top
            anchors.topMargin: 43
            width: 604
            height: 314
            color: DefaultTheme.buttonBackgroundColor
            radius: DefaultTheme.radius
            border.width: DefaultTheme.borderWidth
            border.color: DefaultTheme.borderColor

            Label {
                id:suctionPressureLabel
                anchors.left: parent.left
                anchors.leftMargin: DefaultTheme.textFontSizeL
                anchors.top: parent.top
                anchors.topMargin: DefaultTheme.largeMargin
                width: 156
                height: 22
                font.bold: true
                font.family: DefaultTheme.fontFamily3
                font.pixelSize: DefaultTheme.textFontSizeXS
                lineHeight: suctionPressureLabel.height
                lineHeightMode: Text.FixedHeight
                horizontalAlignment: Text.Center
                color: DefaultTheme.textColor3
                text: qsTr("SUCTION PRESSURE")
            }

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 385
                anchors.top: parent.top
                anchors.topMargin: DefaultTheme.largeMargin
                width: 175
                height: 22
                font.bold: true
                font.family: DefaultTheme.fontFamily3
                font.pixelSize: DefaultTheme.textFontSizeXS
                horizontalAlignment: Text.Center
                color: DefaultTheme.textColor3
                text: qsTr("DISCHARGE PRESSURE")
            }

            Rectangle{
                id: greenCircle
                anchors.left: parent.left
                anchors.leftMargin: DefaultTheme.textFontSizeL
                anchors.top: parent.top
                anchors.topMargin: 65
                width: 18
                height: 18
                radius: width / 2
                color: DefaultTheme.alertManagementGreenCircle
            }

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 74
                anchors.top: parent.top
                anchors.topMargin: 54
                width: 100
                height: 44
                font.bold: true
                font.family: DefaultTheme.fontFamily3
                font.pixelSize: 32
                font.letterSpacing: -3.75
                font.weight: Font.DemiBold
                lineHeight: height
                lineHeightMode: Text.FixedHeight
                text: "2.5 " + qsTr("bar")
                color: DefaultTheme.textColor
            }

            Rectangle{
                id: blueCircle
                anchors.left: parent.left
                anchors.leftMargin: 420
                anchors.top: parent.top
                anchors.topMargin: 65
                width: 18
                height: 18
                radius: width / 2
                color: DefaultTheme.alertManagementBlueCircle
            }

            Label {
                anchors.left: parent.left
                anchors.leftMargin: 450
                anchors.top: parent.top
                anchors.topMargin: 54
                width: 117
                height: 44
                font.bold: true
                font.family: DefaultTheme.fontFamily3
                font.pixelSize: 32
                font.letterSpacing: -3.75
                text: "10.1 " + qsTr("bar")
                color: DefaultTheme.textColor
            }

            Image {
                id: suctionPressureImage
                anchors.top: parent.top
                anchors.topMargin: 122
                anchors.horizontalCenter: parent.horizontalCenter
                width: 556
                height: 115.11
                source: "qrc:/Images/suctionPressureImage.svg"
                fillMode: Image.Stretch
            }

            CustomPageIndicator {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 21
                width: 46
                height: 10
                pageIndicatorCount: 3
                z:1
            }
        }

        Rectangle {
            id: energyConsumption
            anchors.left: suctionPressure.right
            anchors.leftMargin: DefaultTheme.largeMargin
            anchors.top: parent.top
            anchors.topMargin: 43
            width: 604
            height: 314
            color: DefaultTheme.buttonBackgroundColor
            radius: DefaultTheme.radius
            border.width: DefaultTheme.borderWidth
            border.color: DefaultTheme.borderColor

            Label {
                id:energyConsumptionLabel
                anchors.left: parent.left
                anchors.leftMargin: DefaultTheme.textFontSizeL
                anchors.top: parent.top
                anchors.topMargin: DefaultTheme.largeMargin
                width: 156
                height: 22
                font.bold: true
                font.family: DefaultTheme.fontFamily3
                font.pixelSize: DefaultTheme.textFontSizeXS
                horizontalAlignment: Text.AlignLeft
                color: DefaultTheme.textColor3
                text: qsTr("ENERGY CONSUMPTION")
            }

            Label {
                anchors.left: parent.left
                anchors.leftMargin: DefaultTheme.textFontSizeL
                anchors.top: parent.top
                anchors.topMargin: 54
                width: 151
                height: 44
                font.bold: true
                font.weight: Font.DemiBold
                font.family: DefaultTheme.fontFamily3
                font.pixelSize: 32
                font.letterSpacing: -3.75
                text: "351.2 " + qsTr("kWh")
                color: DefaultTheme.textColor
            }

            Image {
                id: energyConsumptionImage
                anchors.top: parent.top
                anchors.topMargin: 122
                anchors.horizontalCenter: parent.horizontalCenter
                width: 556
                height: 115.11
                source: "qrc:/Images/EnergyConsumptionImage.svg"
                fillMode: Image.Stretch
            }

            CustomPageIndicator {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 21
                width: 46
                height: 10
                pageIndicatorCount: 3
                z:1
            }
        }

        Rectangle {
            id: internalHumidity
            anchors.left: parent.left
            anchors.leftMargin: DefaultTheme.largeMargin
            anchors.top: suctionPressure.bottom
            anchors.topMargin: DefaultTheme.largeMargin
            width: 395
            height: 311
            color: DefaultTheme.buttonBackgroundColor
            radius: DefaultTheme.radius
            border.width: DefaultTheme.borderWidth
            border.color: DefaultTheme.borderColor
            clip: true

            Label {
                id:internalHumidityLabel
                anchors.top: parent.top
                anchors.topMargin: 29
                anchors.horizontalCenter: parent.horizontalCenter
                width: 253
                height: 33
                font.bold: true
                font.family: DefaultTheme.fontFamily3
                font.pixelSize: DefaultTheme.textFontSizeMS
                horizontalAlignment: Text.Center
                color: DefaultTheme.textColor3
                text: qsTr("INTERNAL HUMIDITY")
            }

            Label {
                anchors.top: parent.top
                anchors.topMargin: 70
                anchors.horizontalCenter: parent.horizontalCenter
                width: 253
                height: 65
                font.bold: true
                font.family: DefaultTheme.fontFamily3
                font.pixelSize: 48
                font.letterSpacing: -3.75
                horizontalAlignment: Text.Center
                color: DefaultTheme.textColor
                font.weight: Font.DemiBold
                text: "60 %"
            }

            Image {
                id: internalHumidityImage
                anchors.bottom: parent.bottom
                width: parent.width
                height:128
                opacity: 0.7
                source: "qrc:/Images/internalHumidityImage.svg"
                fillMode: Image.Stretch
                layer.enabled: true
                layer.effect: OpacityMask {
                    maskSource: Rectangle {
                        width: internalHumidityImage.width
                        height: internalHumidityImage.height
                        radius: DefaultTheme.radius
                    }
                }
            }

            CustomPageIndicator {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 21
                width: 46
                height: 10
                pageIndicatorCount: 3
                z:1
            }
        }

        Rectangle {
            id: fanSpeed
            anchors.left: internalHumidity.right
            anchors.leftMargin: DefaultTheme.largeMargin
            anchors.top: suctionPressure.bottom
            anchors.topMargin: DefaultTheme.largeMargin
            width: 394
            height: 311
            color: DefaultTheme.buttonBackgroundColor
            radius: DefaultTheme.radius
            border.width: DefaultTheme.borderWidth
            border.color: DefaultTheme.borderColor

            Label {
                id:fanSpeedLabel
                anchors.top: parent.top
                anchors.topMargin: 29
                anchors.horizontalCenter: parent.horizontalCenter
                width: 253
                height: 33
                font.bold: true
                font.family: DefaultTheme.fontFamily3
                font.pixelSize: DefaultTheme.textFontSizeMS
                horizontalAlignment: Text.Center
                color: DefaultTheme.textColor3
                text: qsTr("FAN SPEED")
            }

            Label {
                anchors.top: parent.top
                anchors.topMargin: 70
                anchors.horizontalCenter: parent.horizontalCenter
                width: 253
                height: 65
                font.bold: true
                font.family: DefaultTheme.fontFamily3
                font.pixelSize: 48
                font.letterSpacing: -3.75
                horizontalAlignment: Text.Center
                color: DefaultTheme.textColor
                text: "1200 " + qsTr("RPM")
            }

            Image {
                id: fanSpeedImage
                anchors.bottom: parent.bottom
                width: parent.width
                height:128
                opacity: 0.7
                source: "qrc:/Images/fanSpeedImage.svg"
                fillMode: Image.Stretch
                layer.enabled: true
                layer.effect: OpacityMask {
                    maskSource: Rectangle {
                        width: fanSpeedImage.width
                        height: fanSpeedImage.height
                        radius: DefaultTheme.radius
                    }
                }
            }

            CustomPageIndicator {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 21
                width: 46
                height: 10
                pageIndicatorCount: 3
                z:1
            }
        }

        Item {
            id: systemStatusContainer
            anchors.left: fanSpeed.right
            anchors.leftMargin: DefaultTheme.largeMargin
            anchors.top: suctionPressure.bottom
            anchors.topMargin: DefaultTheme.largeMargin
            width: 396.39
            height: 311

            state: "working"

            states: [
                State {
                    name: "working"
                    PropertyChanges { target: workingSystemStatus; visible: true }
                    PropertyChanges { target: faultSystemStatus; visible: false }
                },
                State {
                    name: "fault"
                    PropertyChanges { target: workingSystemStatus; visible: false }
                    PropertyChanges { target: faultSystemStatus; visible: true }
                }
            ]

            transitions: [
                Transition {
                    from: "*"
                    to: "*"
                    reversible: true
                    NumberAnimation {
                        properties: "opacity"; duration: 800
                    }
                }
            ]

            Rectangle {
                id: workingSystemStatus
                width: parent.width
                height: parent.height
                color: DefaultTheme.buttonBackgroundColor
                radius: DefaultTheme.radius
                border.width: DefaultTheme.borderWidth
                border.color: DefaultTheme.borderColor

                Label {
                    id: workingSystemStatusLabel
                    anchors.top: parent.top
                    anchors.topMargin: 29
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 253
                    height: 33
                    font.bold: true
                    font.family: DefaultTheme.fontFamily3
                    font.pixelSize: DefaultTheme.textFontSizeMS
                    horizontalAlignment: Text.Center
                    color: DefaultTheme.textColor3
                    text: qsTr("SYSTEM STATUS")
                }

                Label {
                    anchors.top: parent.top
                    anchors.topMargin: 70
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 253
                    height: 65
                    font.bold: true
                    font.family: DefaultTheme.fontFamily3
                    font.pixelSize: 48
                    font.letterSpacing: -3.75
                    horizontalAlignment: Text.Center
                    color: DefaultTheme.textColor
                    text: qsTr("Working")
                }

                Image {
                    id: workingSystemStatusImage
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 128
                    opacity: 0.7
                    source: "qrc:/Images/workingSystemStatus.svg"
                    fillMode: Image.Stretch
                    layer.enabled: true
                    layer.effect: OpacityMask {
                        maskSource: Rectangle {
                            width: workingSystemStatusImage.width
                            height: workingSystemStatusImage.height
                            radius: DefaultTheme.radius
                        }
                    }
                }

                CustomPageIndicator {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 21
                    width: 46
                    height: 10
                    pageIndicatorCount: 3
                    z: 1
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: systemStatusContainer.state = "fault"
                }
            }

            Rectangle {
                id: faultSystemStatus
                width: parent.width
                height: parent.height
                color: DefaultTheme.buttonBackgroundColor
                radius: DefaultTheme.radius
                border.width: DefaultTheme.borderWidth
                border.color: DefaultTheme.borderColor

                RowLayout {
                    anchors.top: parent.top
                    anchors.topMargin: 29
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 232
                    height: 40
                    spacing: 30

                    Image {
                        id: faultIcon
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 33.33
                        Layout.preferredHeight: 33.33
                        source: "qrc:/Images/faultIcon.svg"
                        fillMode: Image.PreserveAspectFit
                    }

                    Label {
                        id: faultSystemStatusLabel
                        Layout.alignment: Qt.AlignHCenter
                        Layout.preferredWidth: 184
                        Layout.preferredHeight: 33
                        font.bold: true
                        font.family: DefaultTheme.fontFamily3
                        font.pixelSize: DefaultTheme.textFontSizeMS
                        horizontalAlignment: Text.Center
                        color: "#BA0C2F"
                        text: qsTr("SYSTEM STATUS")
                    }
                }

                Label {
                    anchors.top: parent.top
                    anchors.topMargin: 80
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 232
                    height: 65
                    font.bold: true
                    font.family: DefaultTheme.fontFamily3
                    font.pixelSize: 48
                    font.letterSpacing: -3.75
                    horizontalAlignment: Text.Center
                    color: DefaultTheme.textColor
                    text: qsTr("Fault")
                }

                Image {
                    id: faultSystemStatusImage
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 229.51
                    opacity: 0.7
                    source: "qrc:/Images/faultSystemStatus.svg"
                    fillMode: Image.Stretch
                    layer.enabled: true
                    layer.effect: OpacityMask {
                        maskSource: Rectangle {
                            width: faultSystemStatusImage.width
                            height: faultSystemStatusImage.height
                            radius: DefaultTheme.radius
                        }
                    }
                }

                CustomPageIndicator {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 21
                    width: 46
                    height: 10
                    pageIndicatorCount: 3
                    z: 1
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        contentAreaItem.opacity = 0.4;
                        mobileScreenFlowPage.visible = true;
                        mobileScreenFlowPage.initialize();
                    }
                }
            }
        }
    }

    MobileScreenFlow {
        id: mobileScreenFlowPage
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        width: DefaultTheme.mobileScreenWidth
        height: DefaultTheme.mobileScreenHeight
        visible: false

        onLoadAlertManagement: {
            Backend.stopFaceRecognitionProcess();
            contentAreaItem.opacity = 1.0;
            systemStatusContainer.state = "working";
            mobileScreenFlowPage.visible = false;
        }
    }
}
