import QtQuick 2.15
import FaceRecognition 1.0
import Themes 1.0
import MobileUi 1.0

Item {
    id: mobileScreenFlowRoot

    signal loadAlertManagement()
    signal alertSolved()

    function initialize() {
        mobileAccessRequiredPage.visible = true;
        mobileAuthenticationUserPage.visible = false;
        mobileAuthenticationConfirmedPage.visible = false;
        mobileAlertMessagePage.visible = false;
        mobileDataAuthenicatePage.visible = false;
        mobileAlertSolvedPage.visible = false;

        timer.start();
    }

    function backToAlertManagementScreen() {
        timer.stop();
        loadAlertManagement();
    }

    MobileAccessRequired {
        id: mobileAccessRequiredPage
        visible: true

        onCancelRequested: {
            mobileScreenFlowRoot.backToAlertManagementScreen();
        }
    }

    MobileAuthenticationUser {
        id: mobileAuthenticationUserPage
        visible: false

        onAuthenticationUserClicked: {
            mobileAuthenticationUserPage.visible = false;
            mobileAuthenticationConfirmedPage.visible = true;
            mobileAuthenticationConfirmedPage.startCheckMarkAnimationVideo();
        }

        onCancelRequested: {
            mobileScreenFlowRoot.backToAlertManagementScreen();
        }
    }

    MobileAuthenticationConfirmed {
        id: mobileAuthenticationConfirmedPage
        visible: false

        onCancelRequested: {
            mobileScreenFlowRoot.backToAlertManagementScreen();
        }
    }

    MobileAlertMessage {
        id: mobileAlertMessagePage
        visible: false

        onAlertMessageClicked: {
            mobileAlertMessagePage.visible = false;
            mobileDataAuthenicatePage.visible = true;
            mobileDataAuthenicatePage.isAnimationRunning = true;
            timer.start();
        }

        onCancelRequested: {
            mobileScreenFlowRoot.backToAlertManagementScreen();
        }
    }

    MobileDataAuthenticate {
        id: mobileDataAuthenicatePage
        visible: false

        onDataAuthenticateClicked: {
            mobileDataAuthenicatePage.visible = false;
            mobileAlertSolvedPage.visible = true;
            mobileAlertSolvedPage.startCheckMarkAnimationVideo();
        }

        onCancelRequested: {
            mobileScreenFlowRoot.backToAlertManagementScreen()
        }
    }

    MobileAlertSolved {
        id: mobileAlertSolvedPage
        visible: false

        onAlertSolvedClicked: {
            mobileAlertSolvedPage.visible = false;
            mobileScreenFlowRoot.backToAlertManagementScreen();
        }

        onCancelRequested: {
            mobileScreenFlowRoot.backToAlertManagementScreen();
        }
    }

    Connections {
        target: Backend.getFaceRecognition()

        function onFaceDetected(detectedFaceName){
            Backend.stopFaceRecognitionProcess();
            mobileAlertMessagePage.userName = detectedFaceName;
            mobileAccessRequiredPage.visible = false;
            mobileAuthenticationUserPage.visible = false;
            mobileAuthenticationConfirmedPage.visible = true;
            mobileAuthenticationConfirmedPage.startCheckMarkAnimationVideo();
            timer.start();
        }
    }

    Timer {
        id: timer
        interval: DefaultTheme.timerIntervel
        repeat: false
        running: false

        onTriggered: {
            if (mobileAccessRequiredPage.visible) {
                mobileAccessRequiredPage.visible = false;
                mobileAuthenticationUserPage.visible = true;
                mobileAuthenticationUserPage.startCircleLoadingAnimationVideo();
                Backend.startFaceRecognitionProcess();
            } else if(mobileAuthenticationConfirmedPage.visible) {
                mobileAuthenticationConfirmedPage.visible = false;
                mobileAlertMessagePage.visible = true;
            } else if(mobileDataAuthenicatePage.visible) {
                mobileDataAuthenicatePage.visible = false;
                mobileAlertSolvedPage.visible = true;
                timer.start();
            } else if(mobileAlertSolvedPage.visible) {
                mobileAlertSolvedPage.visible = false;
                backToAlertManagementScreen();
            }
        }
    }

//    Component.onCompleted: {
//        mobileScreenFlowRoot.initialize();
//    }
}
