import QtQuick 2.15
import QtQuick.Controls 2.15
import QtMultimedia 5.15
import Themes 1.0
import Components 1.0

BasePage {
    id: mobileDataAuthenticateRoot
    width: DefaultTheme.mobileScreenWidth
    height: DefaultTheme.mobileScreenHeight
    radius: DefaultTheme.radius
    logoWidth: DefaultTheme.mobileLogoWidth
    logoHeight: DefaultTheme.mobileLogoHeight
    headerHeight: DefaultTheme.smallHeaderHeight

    property bool isAnimationRunning: false
    signal dataAuthenticateClicked

    contentArea: Item {
        anchors.fill:parent

        Label {
            id:text1
            anchors.top: parent.top
            anchors.topMargin: 232
            anchors.horizontalCenter: parent.horizontalCenter
            horizontalAlignment: Text.Center
            width: 317
            height: 36
            font.bold: true
            font.pixelSize: DefaultTheme.textFontSizeM
            font.weight: Font.Normal
            font.family: DefaultTheme.fontFamily
            lineHeight: DefaultTheme.textLineHeightL
            color: DefaultTheme.textColor
            text: qsTr("Checking, please wait")
        }

        Rectangle {
            id: loadingCircle
            anchors.top: text1.bottom
            anchors.topMargin: 48
            anchors.horizontalCenter: parent.horizontalCenter
            width: 48
            height: 48
            color: "transparent"

            RotationAnimator on rotation {
                from: 0
                to: 360
                duration: 1000
                loops: Animation.Infinite
                running: mobileDataAuthenticateRoot.isAnimationRunning
            }

            Canvas {
                id: arcCanvas
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    ctx.clearRect(0, 0, width, height);

                    var radius = width / 3;
                    var cx = width / 2;
                    var cy = height / 2;

                    ctx.beginPath();
                    ctx.lineWidth = width / 8;
                    ctx.strokeStyle = "#888888";
                    ctx.shadowBlur = 0;
                    ctx.shadowColor = "white";
                    ctx.arc(cx, cy, radius, 0, Math.PI * 2, false);
                    ctx.stroke();

                    ctx.beginPath();
                    ctx.lineWidth = width / 8;
                    ctx.strokeStyle = "#0d0e0e";
                    ctx.shadowBlur = 0;
                    ctx.shadowColor = "white";
                    ctx.arc(cx, cy, radius, 0, Math.PI / 2, false);
                    ctx.stroke();
                }

                Component.onCompleted: requestPaint()
            }
        }

        MouseArea{
            anchors.fill: parent

            onClicked: {
                mobileDataAuthenticateRoot.isAnimationRunning = true
                mobileDataAuthenticateRoot.dataAuthenticateClicked()
            }
        }
    }
}
