import QtQuick 2.15
import QtQuick.Controls 1.4
import QtQuick.Layouts 1.5
import Components 1.0
import Themes 1.0

Item {
    id: homeScreenRoot
    anchors.fill: parent

    Loader {
        id: loader
        anchors.fill: parent

        sourceComponent: homeScreenComponent
    }

    Component {
        id: homeScreenComponent

        Item {
            anchors.fill: parent

            Image {
                id: secoLogo
                anchors.top: parent.top
                anchors.topMargin: 72
                anchors.horizontalCenter: parent.horizontalCenter
                width: 253
                height: 52
                fillMode: Image.PreserveAspectFit
                source: "qrc:/Images/secoLogo.svg"
            }

            Text {
                id:text1
                anchors.top: parent.top
                anchors.topMargin: 202
                anchors.horizontalCenter: parent.horizontalCenter
                width: 365
                height: 36
                font.pixelSize: DefaultTheme.textFontSizeM
                font.bold: true
                horizontalAlignment: Text.Center
                lineHeight: 36
                lineHeightMode: Text.FixedHeight
                color: DefaultTheme.textColor
                text: qsTr("What would you like to do?")
            }

            Label {
                id:text2
                anchors.top: parent.top
                anchors.topMargin: 254
                anchors.horizontalCenter: parent.horizontalCenter
                width: 379
                height: 26
                font.family: DefaultTheme.fontFamily2
                font.weight: Font.Normal
                font.pixelSize: DefaultTheme.textFontSizeXS
                lineHeight: DefaultTheme.textLineHeightM
                horizontalAlignment: Text.Center
                color: DefaultTheme.textColor2
                text: qsTr("Choose one of the options below to get started.")
            }

            RowLayout {
                anchors.top: parent.top
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.topMargin: 343
                width:1183
                height: 307
                spacing: 24

                OptionButton {
                    Layout.preferredWidth: 378.33
                    Layout.preferredHeight: 307
                    titleText: qsTr("Plant Management")
                    descriptionText: qsTr("Get reports and insights as the plant manager.")
                    imageSource : "qrc:/Images/plantManagementIcon.svg"

                    onButtonClicked: {
                        loader.sourceComponent = plantManagementFlowScreenComponent
                    }
                }

                OptionButton {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    titleText: qsTr("Alert Management")
                    descriptionText: qsTr("View and resolve machine alerts.")
                    imageSource : "qrc:/Images/alertManagemetnIcon.svg"

                    onButtonClicked: {
                        loader.sourceComponent = alertManagementFlowScreenComponent;
                    }
                }

                OptionButton {
                    Layout.fillHeight: true
                    Layout.fillWidth: true
                    titleText: qsTr("Quality Inspection")
                    descriptionText: qsTr("Inspect objects and analyze their faults and conformity.")
                    imageSource : "qrc:/Images/qualityInspectionIcon.svg"

                    onButtonClicked: {
                        loader.sourceComponent = qualityInspectionFlowScreenComponent;
                    }
                }
            }

            Component.onCompleted: {
                Backend.stopFaceRecognitionProcess();
                Backend.stopAudioServiceProcess();
            }
        }
    }

    Component {
        id: plantManagementFlowScreenComponent

        PlantManagementFlowScreen {

        }
    }

    Component {
        id: alertManagementFlowScreenComponent

        AlertManagementFlowScreen {

        }
    }

    Component {
        id: qualityInspectionFlowScreenComponent

        QualityInspectionFlowScreen {

        }
    }

    Connections {
        target: loader.item
        ignoreUnknownSignals: true

        function onLoadHomeScreen() {
            loader.sourceComponent = homeScreenComponent;
        }

        function onCancelRequested() {
             loader.sourceComponent = homeScreenComponent;
         }
    }
}
