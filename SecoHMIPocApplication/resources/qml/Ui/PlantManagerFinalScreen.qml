import QtQuick 2.15
import QtQuick.Controls 2.15
import Components 1.0
import Themes 1.0

BasePage {
    id:plantManagerFinalScreenRoot
    logoWidth:DefaultTheme.companyLogoSmallHeaderWidth
    logoHeight:DefaultTheme.companyLogoSmallHeaderHeight
    headerHeight: DefaultTheme.smallHeaderHeight

    signal pageClicked()

    contentArea: Item {
        anchors.fill:parent

        Label {
            id:text
            anchors.top: parent.top
            anchors.topMargin: 226
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalAlignment: Text.AlignHCenter
            height: 48
            font.bold: true
            font.pixelSize: DefaultTheme.textFontSizeL
            font.weight: Font.Normal
            font.family: DefaultTheme.fontFamily
            lineHeight: DefaultTheme.textLineHeightXL
            color: DefaultTheme.textColor
            text: qsTr("Ok, I will take you back to the home page")
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                plantManagerFinalScreenRoot.pageClicked()
            }
        }
    }
}
