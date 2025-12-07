import QtQuick 2.15
import QtQuick.Layouts 1.14
import QtQuick.Controls 2.15
import Themes 1.0

Item {
    id: pageIndicatorRoot
    property int pageIndicatorCount: 0
    property int currentIndex: 0

    RowLayout {
        anchors.fill: parent
        spacing: 8

        Repeater {
            model: pageIndicatorCount

            Rectangle {
                id: indicatorRect
                Layout.preferredWidth: 10
                Layout.preferredHeight: 10
                radius: width / 2
                color: index === pageIndicatorRoot.currentIndex ? DefaultTheme.textColor : "#6D6D6D"

                // MouseArea {
                //     anchors.fill: parent
                //     onClicked: {
                //         pageIndicatorRoot.currentIndex = index
                //     }
                // }
            }
        }
    }
}
