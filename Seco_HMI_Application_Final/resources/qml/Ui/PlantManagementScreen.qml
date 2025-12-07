import QtQuick 2.15
import QtQuick.Controls 1.4

Item {
    id: plantManagementScreenRoot
    width: parent.width
    height: parent.height

    signal loadHomeScreen()

    function initialize() {
        accessRequiredPage.visible = true;
        authenticationUserPage.visible = false;
        authenticationConfirmedPage.visible = false;
    }

    AccessRequired {
        id: accessRequiredPage
        anchors.fill: parent
        visible: false

        onAccessRequiredClicked: {
            accessRequiredPage.visible = false
            authenticationUserPage.visible = true
        }
        onCancelRequested: {
            loadHomeScreen()
        }
    }

    AuthenticationUser {
        id: authenticationUserPage
        anchors.fill: parent
        visible: false

        onAuthenticationUserClicked: {
            authenticationUserPage.visible = false;
            authenticationConfirmedPage.visible = true;
        }
        onCancelRequested: {
            loadHomeScreen()
        }
    }

    AuthenticationConfirmed {
        id: authenticationConfirmedPage
        anchors.fill: parent
        visible: false

        onAuthenticationConfirmedClicked: {
            authenticationConfirmedPage.visible = false
            loadHomeScreen()
        }
        onCancelRequested: {
            loadHomeScreen()
        }
    }

//    StackView
//    {
//        id: stackView
//        anchors.fill: parent
//        initialItem: "qrc:/qml/Ui/AccessRequired.qml"
//    }

//    Connections
//    {
//        target: stackView.currentItem

//        function onAccessRequiredClicked()
//        {
//            stackView.push("qrc:/qml/Ui/AthenticationUser.qml");
//        }

//        function onAthenticationUserClicked()
//        {
//            stackView.push("qrc:/qml/Ui/AthenticationConfirmed.qml");
//        }

//        function onGoBack()
//        {
//            if (stackView.depth > 1)
//                stackView.pop();
//            else
//                loadHomeScreen();
//        }
//    }

}
