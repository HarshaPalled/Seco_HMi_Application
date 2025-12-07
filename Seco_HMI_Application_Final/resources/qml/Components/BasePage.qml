import QtQuick 2.15
import QtQuick.Controls 2.15
import Components 1.0
import Themes 1.0

Rectangle {
    id:basePageRoot

    width: DefaultTheme.plantManagerFlowScreenWidth
    height: DefaultTheme.plantManagerFlowScreenHeight
    color: DefaultTheme.backgroundColor
    radius: DefaultTheme.radius
    border.width: DefaultTheme.borderWidth
    border.color: DefaultTheme.borderColor

    property real logoWidth: DefaultTheme.companyLogoHeaderWidth
    property real logoHeight: DefaultTheme.companyLogoHeaderHeight
    property real headerHeight: DefaultTheme.smallHeaderHeight
    property bool isCloseButtonVisible: true
    property alias contentArea: contentItem.data

    signal cancelRequested()

    Item {
        id:header
        anchors.top: parent.top

        width:parent.width
        height: basePageRoot.headerHeight

        CustomButton {
            id:backButton
            anchors.left: parent.left
            anchors.leftMargin: DefaultTheme.margins
            anchors.top: parent.top
            anchors.topMargin: DefaultTheme.margins
            width: DefaultTheme.buttonWidth
            height: DefaultTheme.buttonHeight
            color: DefaultTheme.backgroundColor
            radius: DefaultTheme.buttonRadius
            visible: basePageRoot.isCloseButtonVisible
            iconSource:"qrc:/Images/closeIcon.svg"

            onClicked: {
                cancelRequested()
            }
        }

        Image {
            id:logo
            anchors.centerIn: parent
            width: basePageRoot.logoWidth
            height: basePageRoot.logoHeight
            fillMode: Image.PreserveAspectFit
            source: "qrc:/Images/secoLogo.svg"
        }
    }

    Item {
        id: contentItem
        anchors.top: header.bottom
        width:parent.width
        height: parent.height - header.height
    }
}
