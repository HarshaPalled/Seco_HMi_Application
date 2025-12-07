import QtQuick 2.15
import QtQuick.Controls 1.4
import QtGraphicalEffects 1.15
import FaceRecognition 1.0
import AudioService 1.0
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
        accessRequiredPage.startLockAnimationVideo();
        timer.start();
        console.log("initialize start timer");
    }

    function backToHomeScreen() {
        timer.stop();
        loadHomeScreen();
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

        onCancelRequested: {
            backToHomeScreen();
        }
    }

    AuthenticationUser {
        id: authenticationUserPage
        anchors.centerIn: parent
        visible: false

        onAuthenticationUserClicked: {
            Backend.stopFaceRecognitionProcess();
            authenticationUserPage.visible = false;
            authenticationConfirmedPage.visible = true;
            authenticationConfirmedPage.startCheckMarkAnimationVideo()
            authenticationSuccessPage.userName = 'Max';
            timer.restart();
            console.log("onAuthenticationUserClicked start timer");
        }

        onCancelRequested: {
            backToHomeScreen();
        }
    }

    AuthenticationConfirmed {
        id: authenticationConfirmedPage
        anchors.centerIn: parent
        visible: false

        onAuthenticationConfirmedClicked: {
            authenticationConfirmedPage.visible = false;
            authenticationSuccessPage.visible = true;
            authenticationSuccessPage.startAudioWaveAnimationVideo();
            Backend.startAudioServiceProcess();
        }

        onCancelRequested: {
            backToHomeScreen();
        }
    }

    AuthenticationSuccess {
        id: authenticationSuccessPage
        anchors.centerIn: parent
        visible: false

        onLoadRequestReportPage: {
            authenticationSuccessPage.visible = false;
            requestingReportPage.visible = true;
        }

        onCancelRequested: {
            backToHomeScreen();
        }
    }

    RequestedReport {
        id: requestingReportPage
        anchors.centerIn: parent
        visible: false

        onLoadTemperaturePage: {
            requestingReportPage.visible = false;
            temperatureDataPage.visible = true;
        }

        onCancelRequested: {
            backToHomeScreen();
        }
    }

    TemperatureData {
        id: temperatureDataPage
        anchors.centerIn: parent
        visible: false

        onLoadPlantManagerFinalScreen: {
            temperatureDataPage.visible = false
            plantManagerFinalScreenPage.visible = true
        }

        onCancelRequested: {
            backToHomeScreen();
        }
    }

    PlantManagerFinalScreen {
        id:plantManagerFinalScreenPage
        anchors.centerIn: parent
        visible: false

        onCancelRequested: {
            backToHomeScreen();
        }

        onPageClicked: {
            backToHomeScreen();
        }
    }

    Connections {
        target: Backend.getFaceRecognition()

        function onFaceDetected(detectedFaceName){
            console.log("Detected Face Name: ", detectedFaceName)
            Backend.stopFaceRecognitionProcess();
            authenticationSuccessPage.userName = detectedFaceName;
            accessRequiredPage.visible = false;
            authenticationUserPage.visible = false;
            authenticationConfirmedPage.visible = true;
            authenticationConfirmedPage.startCheckMarkAnimationVideo();
            timer.restart();
            console.log("onFaceDetected start timer");
        }
    }

    Connections {
        target: Backend.getAudioService()

        function onWordDetected(wakeWordType) {
            console.log("word detected", wakeWordType);
            authenticationSuccessPage.stopAudioWaveAnimationVideo();

            if (wakeWordType === AudioServiceWakeWordType.AUDIO_SERVICE_SHOW_HOMESCREEN) {
                temperatureDataPage.visible = false;
                requestingReportPage.visible = false;
                plantManagerFinalScreenPage.visible = true;
                timer.restart();
                console.log("onWordDetected start timer");
            } else if (wakeWordType === AudioServiceWakeWordType.AUDIO_SERVICE_SHOW_REPORT_PAGE) {
                temperatureDataPage.visible = false;
                requestingReportPage.visible = true;
            } else if (wakeWordType === AudioServiceWakeWordType.AUDIO_SERVICE_SHOW_TEMPERATURE_PAGE) {
                requestingReportPage.visible = false;
                temperatureDataPage.visible = true;
            }
        }
    }

    Timer {
        id: timer
        interval: DefaultTheme.timerIntervel
        repeat: false
        running: false

        onTriggered: {
            console.log("timer triggered", accessRequiredPage.visible, authenticationConfirmedPage.visible, plantManagerFinalScreenPage.visible);
            if (accessRequiredPage.visible) {
                accessRequiredPage.visible = false;
                authenticationUserPage.visible = true;
                authenticationUserPage.startCircleLoadingAnimationVideo();
                Backend.startFaceRecognitionProcess();
            } else if (authenticationConfirmedPage.visible) {
                console.log("starting audio service");
                authenticationConfirmedPage.visible = false;
                authenticationSuccessPage.visible = true;
                authenticationSuccessPage.startAudioWaveAnimationVideo();
                Backend.startAudioServiceProcess();
            } else if(plantManagerFinalScreenPage.visible) {
                backToHomeScreen();
            }
        }
    }

    Component.onCompleted: {
        initialize();
    }
}
