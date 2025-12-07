import QtQuick 2.15
import QtQuick.Window 2.15
import Themes 1.0
import Ui 1.0

Item {
    id: mainWindowRoot
    visible: true
    width: DefaultTheme.width
    height: DefaultTheme.height

    StartScreen {
        id: startScreenPage
        anchors.fill: parent
        visible: true
        opacity: 1.0

        onLoadHomeScreen: {
            homeScreenPage.visible = true
            parallelAnimation.start()
        }
    }

    HomeScreen {
        id: homeScreenPage
        anchors.fill: parent
        visible: false
        opacity: 0.0
    }

    ParallelAnimation {
        id: parallelAnimation
        running: false

        onStopped: {
            startScreenPage.visible = false
        }

        PropertyAnimation {
            target: startScreenPage
            property: "opacity"
            to: 0
            duration: 1200
            easing.type: Easing.InOutQuad
        }

        PropertyAnimation {
            target: homeScreenPage
            property: "opacity"
            to: 1
            duration: 1000
            easing.type: Easing.InOutQuad
        }
    }
}
