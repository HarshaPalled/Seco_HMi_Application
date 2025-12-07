import QtQuick 2.15
import Ui 1.0
import Themes 1.0

Item {
    id: qualityInspectionFlowScreenRoot
    anchors.fill: parent

    signal loadHomeScreen()

    function initialize() {
        qualityInspectionFirstPage.visible = true
        qualityInspectionFirstPage.startAnimation()

        cameraDeductionArea.visible = false
    }

    QualityInspectionFirstPage {
        id: qualityInspectionFirstPage
        visible: true

        onAnalyzeNextObjectButtonClickked: {
            qualityInspectionFirstPage.visible = false
            cameraDeductionArea.visible = true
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

    Component.onCompleted: {
        initialize()
    }
}
