import QtQuick 2.15
import Themes 1.0
import MobileUi 1.0

Item {
    id: mobileScreenFlowRoot

    signal loadAlertManagement()
    signal alertSolved()

    function initialize() {
        mobileAccessRequiredPage.visible = true;
        mobileAuthenticationUserPage.visible = false
        mobileAuthenticationConfirmedPage.visible = false
    }

    function backToAlertManagementScreen() {
        initialize()
        timer.stop()
        loadAlertManagement()
    }

    MobileAccessRequired {
        id: mobileAccessRequiredPage
        visible: true

        onAccessRequiredClicked: {
            mobileAccessRequiredPage.visible = false
            mobileAuthenticationUserPage.visible = true
            mobileAuthenticationUserPage.startCircleLoadingAnimationVideo()
        }

        onCancelRequested: {
            mobileScreenFlowRoot.backToAlertManagementScreen()
        }
    }

    MobileAuthenticationUser {
        id: mobileAuthenticationUserPage
        visible: false

        onAuthenticationUserClicked: {
            mobileAuthenticationUserPage.visible = false
            mobileAuthenticationConfirmedPage.visible = true
            mobileAuthenticationConfirmedPage.startCheckMarkAnimationVideo()
        }

        onCancelRequested: {
            mobileScreenFlowRoot.backToAlertManagementScreen()
        }
    }

    MobileAuthenticationConfirmed {
        id: mobileAuthenticationConfirmedPage
        visible: false

        onAuthenticationConfirmedClicked :{
            mobileAuthenticationConfirmedPage.visible = false
            mobileAlertMessagePage.visible = true
        }

        onCancelRequested: {
            mobileScreenFlowRoot.backToAlertManagementScreen()
        }
    }

    MobileAlertMessage {
        id: mobileAlertMessagePage
        visible: false

        onAlertMessageClicked: {
            mobileAlertMessagePage.visible = false
            mobileDataAuthenicatePage.visible = true
            mobileDataAuthenicatePage.isAnimationRunning = true
        }

        onCancelRequested: {
            mobileScreenFlowRoot.backToAlertManagementScreen()
        }
    }

    MobileDataAuthenticate {
        id: mobileDataAuthenicatePage
        visible: false

        onDataAuthenticateClicked: {
            mobileDataAuthenicatePage.visible = false
            mobileAlertSolvedPage.visible = true
            mobileAlertSolvedPage.startCheckMarkAnimationVideo()
        }

        onCancelRequested: {
            mobileScreenFlowRoot.backToAlertManagementScreen()
        }
    }

    MobileAlertSolved {
        id: mobileAlertSolvedPage
        visible: false

        onAlertSolvedClicked: {
            mobileAlertSolvedPage.visible = false
            mobileScreenFlowRoot.backToAlertManagementScreen()
        }

        onCancelRequested: {
            mobileScreenFlowRoot.backToAlertManagementScreen()
        }
    }

    Connections {
        target: Backend

       function onStatusUpdate(message) {

            console.log("Recived message: ",message)
            if (message === "serverRunning") {
                console.log("Server is running")
                mobileAccessRequiredPage.visible = false
                mobileAuthenticationUserPage.visible = true
                mobileAuthenticationUserPage.startCircleLoadingAnimationVideo()
            } else if (message === "faceDetected") {
                console.log("Face detected")
                mobileAuthenticationUserPage.visible = false
                mobileAuthenticationConfirmedPage.visible = true
                mobileAuthenticationConfirmedPage.startCheckMarkAnimationVideo()
            } else if (message === "faceMatched") {
                console.log("Face matched")
                mobileAuthenticationConfirmedPage.visible = false
                mobileAlertMessagePage.visible = true
                timer.start()
            }
        }
    }

    Timer {
        id:timer
        interval: 3000
        repeat: true
        running: false

        onTriggered: {
            if(mobileAlertMessagePage.visible){
                mobileAlertMessagePage.visible = false
                mobileDataAuthenicatePage.visible = true
                mobileDataAuthenicatePage.isAnimationRunning = true
            } else if(mobileDataAuthenicatePage.visible) {
                mobileDataAuthenicatePage.visible = false
                mobileAlertSolvedPage.visible = true
                mobileAlertSolvedPage.startCheckMarkAnimationVideo()
            } else if(mobileAlertSolvedPage.visible) {
                mobileAlertSolvedPage.visible = false
                mobileScreenFlowRoot.alertSolved()
            }
        }
    }

    Component.onCompleted: {
        mobileScreenFlowRoot.initialize()
    }
}
