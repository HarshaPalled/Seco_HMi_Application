import QtQuick 2.15
import QtQuick.Controls 1.4
import QtGraphicalEffects 1.15
import Components 1.0
import Themes 1.0
import Ui 1.0

Item {
    id:plantManagementFlowScreenRoot
    anchors.fill: parent

    signal loadHomeScreen()

    function initialize() {
        accessRequiredPage.visible = true;
        authenticationUserPage.visible = false;
        authenticationConfirmedPage.visible = false;
        authenticationSuccessPage.visible = false
        requestingReportPage.visible = false
        temperatureDataPage.visible = false
        plantManagerFinalScreenPage.visible = false

        accessRequiredPage.startLockAnimationVideo()
    }

    function backToHomeScreen() {
        initialize()
        Backend.stopProcessing()
        loadHomeScreen()
        timer.stop()
    }

    Image {
        id: backGroundImage
        anchors.fill: parent
        source: "qrc:/Images/BackGroundImage.png"
        smooth: true
        visible: false
    }

    FastBlur {
        anchors.fill: backGroundImage
        source: backGroundImage
        radius: 50
    }

    AccessRequired {
        id: accessRequiredPage
        anchors.centerIn: parent
        visible: true

        onAccessRequiredClicked: {
            accessRequiredPage.visible = false
            authenticationUserPage.visible = true
            authenticationUserPage.startCircleLoadingAnimationVideo()
        }

        onCancelRequested: {
            backToHomeScreen()
        }
    }

    AuthenticationUser {
        id: authenticationUserPage
        anchors.centerIn: parent
        visible: false

        onAuthenticationUserClicked: {
            authenticationUserPage.visible = false;
            authenticationConfirmedPage.visible = true;
            authenticationConfirmedPage.startCheckMarkAnimationVideo()
        }

        onCancelRequested: {
            backToHomeScreen()
        }
    }

    AuthenticationConfirmed {
        id: authenticationConfirmedPage
        anchors.centerIn: parent
        visible: false

        onAuthenticationConfirmedClicked: {
            authenticationConfirmedPage.visible = false
            authenticationSuccessPage.visible = true
            authenticationSuccessPage.startAudioWaveAnimationVideo()
        }

        onCancelRequested: {
            backToHomeScreen()
        }
    }

    AuthenticationSuccess {
        id: authenticationSuccessPage
        anchors.centerIn: parent
        visible: false

        onLoadRequestReportPage: {
            authenticationSuccessPage.visible = false
            requestingReportPage.visible = true
        }

        onTimerTriggered: {
            timer.start()
        }

        onCancelRequested: {
            backToHomeScreen()
        }
    }

    RequestedReport {
        id: requestingReportPage
        anchors.centerIn: parent
        visible: false

        onLoadTemperaturePage: {
            requestingReportPage.visible = false
            temperatureDataPage.visible = true
        }

        onCancelRequested: {
            backToHomeScreen()
        }
    }

    TemperatureData {
        id:temperatureDataPage
        anchors.centerIn: parent
        visible: false

        onLoadPlantManagerFinalScreen: {
            temperatureDataPage.visible = false
            plantManagerFinalScreenPage.visible = true
        }

        onCancelRequested: {
            backToHomeScreen()
        }
    }

    PlantManagerFinalScreen {
        id:plantManagerFinalScreenPage
        anchors.centerIn: parent
        visible: false

        onCancelRequested: {
            backToHomeScreen()
        }

        onPageClicked: {
            backToHomeScreen()
        }
    }

    Connections {
        target: Backend

       function onStatusUpdate(message) {

            console.log("Recived message: ",message)
            if (message === "serverRunning") {
                console.log("Server is running")
                accessRequiredPage.visible = false
                authenticationUserPage.visible = true
                authenticationUserPage.startCircleLoadingAnimationVideo()
            } else if (message === "faceDetected") {
                console.log("Face detected")
                authenticationUserPage.visible = false;
                authenticationConfirmedPage.visible = true;
                authenticationConfirmedPage.startCheckMarkAnimationVideo()
            } else if (message === "faceMatched") {
                console.log("Face matched")
                authenticationConfirmedPage.visible = false
                authenticationSuccessPage.visible = true
                authenticationSuccessPage.startAudioWaveAnimationVideo()
            }
        }
    }

    Timer {
        id:timer
        interval: 3000
        repeat: true
        running: false

        onTriggered: {
            console.log("TIMER TRIGGERED")

            if(authenticationSuccessPage.visible){
                authenticationSuccessPage.visible = false
                requestingReportPage.visible = true
            } else if(requestingReportPage.visible) {
                requestingReportPage.visible = false
                temperatureDataPage.visible = true
            } else if(temperatureDataPage.visible) {
                temperatureDataPage.visible = false
                plantManagerFinalScreenPage.visible = true
            } else if(plantManagerFinalScreenPage.visible) {
                backToHomeScreen()
            }
        }
    }

    Component.onCompleted: {
        initialize()
        Backend.startProcessing()
    }
}
