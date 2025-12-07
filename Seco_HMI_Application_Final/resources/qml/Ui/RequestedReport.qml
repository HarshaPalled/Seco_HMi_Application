import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.Layouts 1.14
import Components 1.0
import Themes 1.0

BasePage {
    id: requestedReportRoot
    logoWidth:DefaultTheme.companyLogoSmallHeaderWidth
    logoHeight:DefaultTheme.companyLogoSmallHeaderHeight
    headerHeight: DefaultTheme.smallHeaderHeight

    signal loadTemperaturePage()

    MouseArea {
        id:mouseArea
        anchors.fill: parent
        z: -2

        onClicked: {
            loadTemperaturePage()
        }
    }

    contentArea: Flickable {
        id: flickable
        anchors.centerIn: parent
        width: 866
        height: 397
        contentWidth: width
        contentHeight: contentColumn.implicitHeight
        clip: true

        property bool isExpanded: false

        MouseArea {
            anchors.fill: parent
            z: -1

            onClicked: {
                loadTemperaturePage()
            }
        }

        ColumnLayout {
            id: contentColumn
            width: flickable.width
            spacing: DefaultTheme.margins

            Label {
                id: text1

                Layout.fillWidth: true
                Layout.preferredHeight:  48
                font.bold: true
                font.pixelSize: DefaultTheme.textFontSizeL
                font.family: DefaultTheme.fontFamily
                horizontalAlignment: Text.Center
                color: DefaultTheme.textColor
                wrapMode: Text.WordWrap
                text: qsTr("Of course, here's the last report")
            }

            Rectangle {
                id: expandableRect
                Layout.alignment: Qt.AlignHCenter
                Layout.preferredWidth: 682
                Layout.preferredHeight: flickable.isExpanded ? requestedReportText.height + textParagraph1.height + textParagraph2.height + expandButton.height + 41 :
                                                               requestedReportText.height + textParagraph1.height + expandButton.height + 31
                color: DefaultTheme.backgroundColor
                radius: DefaultTheme.buttonRadius
                border.width: DefaultTheme.borderWidth
                border.color: DefaultTheme.textColor

                Text {
                    id: requestedReportText
                    anchors.top: parent.top
                    anchors.topMargin: DefaultTheme.smallMargins
                    horizontalAlignment: Text.AlignHCenter
                    width: parent.width
                    height: 32
                    font.family: DefaultTheme.fontFamily
                    font.pixelSize: DefaultTheme.textFontSizeS
                    color: DefaultTheme.textColor
                    wrapMode: Text.WordWrap
                    text: qsTr("Requested report")
                }

                Text {
                    id:textParagraph1
                    anchors.top: requestedReportText.bottom
                    anchors.topMargin: 8
                    horizontalAlignment: Text.AlignHCenter
                    width: parent.width
                    height: 157
                    font.pixelSize: DefaultTheme.textFontSizeXS
                    font.weight: Font.Normal
                    font.family: DefaultTheme.fontFamily
                    lineHeight: DefaultTheme.textLineHeightS
                    wrapMode: Text.WrapAnywhere
                    color: DefaultTheme.textColor
                    text:   qsTr(" Lorem ipsum dolor sit amet, consectetur adipiscing elit. Aenean fermentum\n"
                                 + " eget justo quis molestie. Donec cursus diam eget orci efficitur, nec imperdiet\n"
                                 + " enim commodo. Quisque varius pulvinar libero, sed rutrum felis commodo ut.\n"
                                 + "    Suspendisse feugiat diam at commodo consequat.\n\n"
                                 + "  Lorem ipsum dolor sit amet, consectetur adipiscing elit.")
                }

                Text {
                    id:textParagraph2
                    anchors.top: textParagraph1.bottom
                    anchors.topMargin: DefaultTheme.smallMargins
                    anchors.horizontalCenter: parent.horizontalCenter
                    horizontalAlignment: Text.AlignHCenter
                    width: parent.width
                    visible: flickable.isExpanded
                    font.pixelSize: DefaultTheme.textFontSizeXS
                    font.weight: Font.Normal
                    font.family: DefaultTheme.fontFamily
                    lineHeight: DefaultTheme.textLineHeightS
                    wrapMode: Text.WrapAnywhere
                    color: DefaultTheme.textColor
                    text: qsTr( " \nInterdum et malesuada fames ac ante ipsum primis in faucibus. Mauris
ullamcorper risus ac justo aliquam, sit amet vulputate ex fringilla. Phasellus
vitae ornare magna, vel tincidunt leo. Quisque tincidunt, tortor at auctor
lobortis, arcu sapien feugiat lectus, ac tempor velit lectus non dolor. Etiam
auctor risus ut purus ultricies, quis suscipit mauris vestibulum. Ut
condimentum auctor malesuada. Nam hendrerit neque lorem, ac congue
arcu pretium nec. Mauris sit amet enim in elit faucibus faucibus a ultrices
libero. Cras eget mauris quis risus suscipit interdum a quis risus. Nunc at justo
vitae sapien mollis facilisis eu sit amet nunc. Fusce quis molestie neque. Nunc
risus elit, sagittis in sem et, blandit varius quam. Vivamus eget aliquam ligula.
Duis vel neque ut nulla porttitor tempus id vitae leo. Etiam eget semper mi.\n
Aenean id nibh id augue fringilla ornare id ut sapien. Nullam non consequat
diam, at scelerisque tellus. Donec mollis posuere tortor nec sodales.\n
Cras a risus eu eros.")
                }

                CustomButton {
                    id: expandButton
                    anchors.top: flickable.isExpanded ? textParagraph2.bottom : textParagraph1.bottom
                    anchors.topMargin: flickable.isExpanded ? (DefaultTheme.mediumMargins - height / 2): DefaultTheme.mediumMargins
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: DefaultTheme.buttonWidth
                    height: DefaultTheme.buttonHeight
                    color: DefaultTheme.transparentColor
                    radius: DefaultTheme.buttonRadius
                    iconSource: "qrc:/Images/keyboard_arrow_downIcon.svg"
                    rotation: flickable.isExpanded ? 180 : 0

                    onClicked: {
                        flickable.contentY = flickable.isExpanded ? textParagraph2.y : textParagraph1.y
                        flickable.isExpanded = !flickable.isExpanded
                    }
                }
            }

            Label {
                Layout.fillWidth: true
                Layout.preferredHeight:  48
                font.bold: true
                font.pixelSize: DefaultTheme.textFontSizeL
                font.family: DefaultTheme.fontFamily
                color: DefaultTheme.textColor
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
                text: qsTr("Do you need anything else?")
            }
        }
    }
}
