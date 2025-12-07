import QtQuick 2.15
import Ui 1.0
import Themes 1.0

Item {
    id: qualityInspectionFlowScreenRoot
    anchors.fill: parent

    signal loadHomeScreen()

    function initialize() {
        Backend.stopFaceRecognitionProcess();
        Backend.stopAudioServiceProcess();

        qualityInspectionFirstPage.visible = true;
        qualityInspectionFirstPage.startAnimation();

        cameraDeductionArea.visible = false;
    }

    QualityInspectionFirstPage {
        id: qualityInspectionFirstPage
        visible: true

        onStartClicked: {
            qualityInspectionFirstPage.visible = false;
            cameraDeductionArea.imagePath = "";
            cameraDeductionArea.visible = true;
            cameraDeductionArea.currentState = "loading";
        }

        onCancelRequested: {
            initialize()
            loadHomeScreen()
        }
    }

    CameraDeductionArea {
        id:cameraDeductionArea
        visible: false

        onCancelRequested: {
            initialize()
            loadHomeScreen()
        }
    }

    Connections {
        target: InspectionService

        function onCaptureInspectResponse(success, imageName, message) {
            console.log("received capture inspect response: ", success, imageName, message)
            cameraDeductionArea.imagePath = imageName;
            cameraDeductionArea.inspectionServiceData = message;
            cameraDeductionArea.currentState = success ? "compliantProduct" : "anomaliesDetected";
        }

        function onInspectResponse(success, message) {
            console.log("received inspect response: ", success, message);
            cameraDeductionArea.inspectionServiceData = message;
            cameraDeductionArea.currentState = success ? "compliantProduct" : "anomaliesDetected";
        }

        function onCaptureResponse(imageName) {
            console.log("received capture response: ", imageName);
            cameraDeductionArea.imagePath = imageName;
            cameraDeductionArea.inspectionServiceData = '';
            cameraDeductionArea.currentState = 'captured';
        }
    }

    Component.onCompleted: {
        initialize();
    }
}
