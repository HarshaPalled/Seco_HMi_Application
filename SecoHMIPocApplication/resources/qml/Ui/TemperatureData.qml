import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.14
import Components 1.0
import Themes 1.0

BasePage {
    id: temperatureDataPageRoot
    logoWidth:DefaultTheme.companyLogoSmallHeaderWidth
    logoHeight:DefaultTheme.companyLogoSmallHeaderHeight
    headerHeight: DefaultTheme.smallHeaderHeight

    signal loadPlantManagerFinalScreen()

    contentArea: Item {
        anchors.fill:parent

        ColumnLayout {
            anchors.centerIn: parent
            width: parent.width
            height: 268
            spacing: DefaultTheme.margins

            Label {
                Layout.alignment: Qt.AlignCenter
                horizontalAlignment: Text.Center
                Layout.preferredWidth: 866
                Layout.preferredHeight:  48
                font.family: DefaultTheme.fontFamily
                font.bold: true
                font.pixelSize: DefaultTheme.textFontSizeL
                lineHeight: 48
                lineHeightMode: Text.FixedHeight
                color: DefaultTheme.textColor
                text: qsTr("Of course, here's the latest temperature for you")
            }

            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 190
                Layout.preferredHeight: 108
                spacing: 20

                Label {
                    id: temperatureValue
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    // Layout.preferredWidth: parent.width
                    Layout.preferredWidth: 140
                    Layout.preferredHeight: 108
                    font.bold: true
                    font.pixelSize: DefaultTheme.textFontSizeXXL
                    font.family: DefaultTheme.fontFamily
                    color: DefaultTheme.textColor
                    text: qsTr("36.3")
                }

                Label {
                    Layout.alignment: Qt.AlignTop | Qt.AlignLeft
                    Layout.leftMargin: 15
                    Layout.topMargin: 3
                    font.pixelSize: 47
                    font.family: DefaultTheme.fontFamily
                    font.bold: true
                    color: DefaultTheme.textColor
                    text: "c"
                }

                Image {
                    Layout.preferredWidth: 40
                    Layout.preferredHeight: 80
                    source: "qrc:/Images/temperatureIcon.png"
                    fillMode: Image.PreserveAspectFit
                }
            }

            Label {
                Layout.alignment: Qt.AlignHCenter
                horizontalAlignment: Text.Center
                Layout.preferredWidth: 705
                // Layout.preferredWidth: parent.width
                Layout.fillWidth: true
                Layout.preferredHeight: 48
                font.bold: true
                font.pixelSize: DefaultTheme.textFontSizeL
                font.family: DefaultTheme.fontFamily
                lineHeight: DefaultTheme.textLineHeightXL
                color: DefaultTheme.textColor
                text: qsTr("Do you need anything else?")
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: loadPlantManagerFinalScreen()
        }
    }
}
