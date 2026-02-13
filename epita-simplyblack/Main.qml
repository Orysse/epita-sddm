/***********************************************************************/

import QtQuick 6.5
import QtQuick.Controls 6.5

Rectangle {
    width: 640
    height: 480

    QtObject {
        id: textConstants
        property string userName: "Username:"
        property string password: "Password:"
        property string login: "Login"
        property string shutdown: "Shutdown"
        property string reboot: "Reboot"
        property string session: "Session"
        property string layout: "Layout"
        property string loginSucceeded: "Login succeeded!"
        property string loginFailed: "Login failed. Please try again."
        property string prompt: "Please enter your credentials"
        property string loggingIn: "Logging in..."
        property string welcomeText: "Welcome to %1"
    }

    // Loading state
    property bool isLoggingIn: false

    Connections {
        target: sddm

        function onLoginSucceeded() {
            isLoggingIn = false
            errorMessage.color = "steelblue"
            errorMessage.text = textConstants.loginSucceeded
        }

        function onLoginFailed() {
            isLoggingIn = false
            password.text = ""
            password.forceActiveFocus()
            errorMessage.color = "red"
            errorMessage.text = textConstants.loginFailed
        }
    }

    function performLogin() {
        isLoggingIn = true
        errorMessage.color = "#1793d1"
        errorMessage.text = textConstants.loggingIn
        sddm.login(name.text, password.text, session.currentIndex)
    }

    Repeater {
        model: screenModel

        FocusScope {
            id: container
            x: geometry.x
            y: geometry.y
            width: geometry.width
            height: geometry.height

            Image {
                id: image
                anchors.fill: parent

                source: config.background

                clip: true
                focus: true
                smooth: true

                fillMode: Image.Stretch

                onStatusChanged: {
                    if (status == Image.Error && source != config.defaultBackground) {
                        source = config.defaultBackground
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: container.focus = true
            }
        }
    }

    Rectangle {
        property variant geometry: screenModel.geometry(screenModel.primary)
        x: geometry.x; y: geometry.y; width: geometry.width; height: geometry.height
        color: "transparent"
        transformOrigin: Item.Top

        Text {
            y: 50
            anchors.horizontalCenter: parent.horizontalCenter
            height: implicitHeight
            color: "white"
            text: config.title
            wrapMode: Text.WordWrap
            font.pixelSize: archlinux.height / 11.75
            elide: Text.ElideRight
            horizontalAlignment: Text.AlignHCenter
        }

        Image {
            id: epitalogo
            width: height * 3
            height: parent.height / 3
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -1 * height / 2
            anchors.horizontalCenterOffset: 0
            fillMode: Image.PreserveAspectFit
            transformOrigin: Item.Center
            source: config.logo
        }

        Rectangle {
            id: archlinux
            anchors.centerIn: parent
            height: parent.height / 10 * 3
            width: height * 1.8
            anchors.verticalCenterOffset: height * 2 / 3
            color: "#0C0C0C"

            Column {
                id: mainColumn
                anchors.centerIn: parent
                width: parent.width * 0.9
                spacing: archlinux.height / 22.5

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    verticalAlignment: Text.AlignVCenter
                    width: parent.width
                    height: implicitHeight
                    color: "white"
                    text: textConstants.welcomeText.arg(sddm.hostName)
                    wrapMode: Text.WordWrap
                    font.pixelSize: archlinux.height / 11.75
                    elide: Text.ElideRight
                    horizontalAlignment: Text.AlignHCenter
                }

                Row {
                    width: parent.width
                    spacing: Math.round(archlinux.height / 70)

                    Text {
                        id: lblName
                        width: parent.width * 0.20
                        height: archlinux.height / 9
                        color: "white"
                        text: textConstants.userName
                        verticalAlignment: Text.AlignVCenter
                        font.bold: true
                        font.pixelSize: archlinux.height / 22.5
                    }

                    TextField {
                        id: name
                        width: parent.width * 0.8
                        height: archlinux.height / 9
                        text: userModel.lastUser
                        font.pixelSize: archlinux.height / 20
                        focus: true
                        color: "black"
                        enabled: !isLoggingIn

                        background: Rectangle {
                            color: isLoggingIn ? "#f0f0f0" : "white"
                            border.color: name.activeFocus ? "#1793d1" : "#cccccc"
                            border.width: 2
                            opacity: isLoggingIn ? 0.6 : 1.0
                        }

                        Timer {
                            interval: 200
                            running: true
                            onTriggered: name.forceActiveFocus()
                        }

                        KeyNavigation.backtab: rebootButton
                        KeyNavigation.tab: password

                        Keys.onPressed: (event) => {
                            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                if (!isLoggingIn) {
                                    performLogin()
                                }
                                event.accepted = true
                            }
                        }
                    }
                }

                Row {
                    width: parent.width
                    spacing: Math.round(archlinux.height / 70)

                    Text {
                        id: lblPassword
                        width: parent.width * 0.2
                        height: archlinux.height / 9
                        color: "white"
                        text: textConstants.password
                        verticalAlignment: Text.AlignVCenter
                        font.bold: true
                        font.pixelSize: archlinux.height / 22.5
                    }

                    TextField {
                        id: password
                        width: parent.width * 0.8
                        height: archlinux.height / 9
                        font.pixelSize: archlinux.height / 20
                        echoMode: TextInput.Password
                        color: "black"
                        enabled: !isLoggingIn

                        background: Rectangle {
                            color: isLoggingIn ? "#f0f0f0" : "white"
                            border.color: password.activeFocus ? "#1793d1" : "#cccccc"
                            border.width: 2
                            opacity: isLoggingIn ? 0.6 : 1.0
                        }

                        KeyNavigation.backtab: name
                        KeyNavigation.tab: session

                        Keys.onPressed: (event) => {
                            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                if (!isLoggingIn) {
                                    performLogin()
                                }
                                event.accepted = true
                            }
                        }
                    }
                }

                Row {
                    spacing: Math.round(archlinux.height / 70)
                    width: parent.width / 2
                    z: 100

                    Row {
                        z: 100
                        width: parent.width * 1.2
                        spacing: Math.round(archlinux.height / 70)
                        anchors.bottom: parent.bottom

                        Text {
                            id: lblSession
                            width: parent.width / 3
                            height: archlinux.height / 9
                            text: textConstants.session
                            verticalAlignment: Text.AlignVCenter
                            color: "white"
                            wrapMode: TextEdit.WordWrap
                            font.bold: true
                            font.pixelSize: archlinux.height / 22.5
                        }

                        ComboBox {
                            id: session
                            width: parent.width * 2 / 3
                            height: archlinux.height / 9
                            font.pixelSize: archlinux.height / 20
                            enabled: !isLoggingIn

                            model: sessionModel
                            textRole: "name"
                            currentIndex: sessionModel.lastIndex

                            delegate: ItemDelegate {
                                width: session.width
                                text: model.name
                                font.pixelSize: archlinux.height / 20
                                highlighted: session.highlightedIndex === index
                            }

                            background: Rectangle {
                                color: isLoggingIn ? "#f0f0f0" : "white"
                                border.color: session.activeFocus ? "#1793d1" : "#cccccc"
                                border.width: 2
                                opacity: isLoggingIn ? 0.6 : 1.0
                            }

                            KeyNavigation.backtab: password
                            KeyNavigation.tab: layoutBox
                        }
                    }

                    Row {
                        z: 101
                        width: parent.width * 0.8
                        spacing: archlinux.height / 27
                        anchors.bottom: parent.bottom

                        Text {
                            id: lblLayout
                            width: parent.width / 3
                            height: archlinux.height / 9
                            text: textConstants.layout
                            verticalAlignment: Text.AlignVCenter
                            horizontalAlignment: Text.AlignHCenter
                            color: "white"
                            wrapMode: TextEdit.WordWrap
                            font.bold: true
                            font.pixelSize: archlinux.height / 22.5
                        }

                        ComboBox {
                            id: layoutBox
                            width: (parent.width * 2 / 3) - 10
                            height: archlinux.height / 9
                            font.pixelSize: archlinux.height / 20
                            enabled: !isLoggingIn

                            model: keyboard.layouts
                            textRole: "longName"
                            currentIndex: keyboard.currentLayout

                            onActivated: keyboard.currentLayout = currentIndex

                            delegate: ItemDelegate {
                                width: layoutBox.width
                                text: modelData.longName
                                font.pixelSize: archlinux.height / 20
                                highlighted: layoutBox.highlightedIndex === index
                            }

                            background: Rectangle {
                                color: isLoggingIn ? "#f0f0f0" : "white"
                                border.color: layoutBox.activeFocus ? "#1793d1" : "#cccccc"
                                border.width: 2
                                opacity: isLoggingIn ? 0.6 : 1.0
                            }

                            KeyNavigation.backtab: session
                            KeyNavigation.tab: loginButton
                        }
                    }
                }

                Column {
                    width: parent.width
                    spacing: archlinux.height / 45

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 10
                        visible: isLoggingIn

                        // Simple loading spinner
                        Rectangle {
                            id: spinner
                            width: archlinux.height / 15
                            height: width
                            radius: width / 2
                            color: "transparent"
                            border.color: "#1793d1"
                            border.width: 3
                            anchors.verticalCenter: parent.verticalCenter

                            Rectangle {
                                width: parent.width / 4
                                height: parent.height / 4
                                radius: width / 2
                                color: "#1793d1"
                                x: parent.width / 2 - width / 2
                                y: 0
                            }

                            RotationAnimation on rotation {
                                running: isLoggingIn
                                loops: Animation.Infinite
                                from: 0
                                to: 360
                                duration: 1000
                            }
                        }
                    }

                    Text {
                        id: errorMessage
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: textConstants.prompt
                        color: "white"
                        font.pixelSize: archlinux.height / 22.5
                    }
                }

                Row {
                    spacing: Math.round(archlinux.height / 70)
                    anchors.horizontalCenter: parent.horizontalCenter
                    property int btnWidth: Math.max(loginButton.implicitWidth,
                                                    shutdownButton.implicitWidth,
                                                    rebootButton.implicitWidth,
                                                    archlinux.height / 3) + 8

                    Button {
                        id: loginButton
                        text: textConstants.login
                        width: parent.btnWidth
                        height: archlinux.height / 9
                        font.pixelSize: archlinux.height / 20
                        enabled: !isLoggingIn

                        background: Rectangle {
                            color: {
                                if (!loginButton.enabled) return "#999999"
                                return loginButton.pressed ? "#1575a9" : "#1793d1"
                            }
                            border.color: loginButton.activeFocus ? "white" : "transparent"
                            border.width: 2
                            opacity: loginButton.enabled ? 1.0 : 0.6
                        }

                        contentItem: Text {
                            text: loginButton.text
                            font: loginButton.font
                            color: "white"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: {
                            if (!isLoggingIn) {
                                performLogin()
                            }
                        }

                        KeyNavigation.backtab: layoutBox
                        KeyNavigation.tab: shutdownButton
                    }

                    Button {
                        id: shutdownButton
                        text: textConstants.shutdown
                        width: parent.btnWidth
                        height: archlinux.height / 9
                        font.pixelSize: archlinux.height / 20
                        enabled: !isLoggingIn

                        background: Rectangle {
                            color: {
                                if (!shutdownButton.enabled) return "#999999"
                                return shutdownButton.pressed ? "#1575a9" : "#1793d1"
                            }
                            border.color: shutdownButton.activeFocus ? "white" : "transparent"
                            border.width: 2
                            opacity: shutdownButton.enabled ? 1.0 : 0.6
                        }

                        contentItem: Text {
                            text: shutdownButton.text
                            font: shutdownButton.font
                            color: "white"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: sddm.powerOff()

                        KeyNavigation.backtab: loginButton
                        KeyNavigation.tab: rebootButton
                    }

                    Button {
                        id: rebootButton
                        text: textConstants.reboot
                        width: parent.btnWidth
                        height: archlinux.height / 9
                        font.pixelSize: archlinux.height / 20
                        enabled: !isLoggingIn

                        background: Rectangle {
                            color: {
                                if (!rebootButton.enabled) return "#999999"
                                return rebootButton.pressed ? "#1575a9" : "#1793d1"
                            }
                            border.color: rebootButton.activeFocus ? "white" : "transparent"
                            border.width: 2
                            opacity: rebootButton.enabled ? 1.0 : 0.6
                        }

                        contentItem: Text {
                            text: rebootButton.text
                            font: rebootButton.font
                            color: "white"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        onClicked: sddm.reboot()

                        KeyNavigation.backtab: shutdownButton
                        KeyNavigation.tab: name
                    }
                }
            }
        }

        Text {
            anchors.right: parent.right
            anchors.rightMargin: 100
            y: parent.height - 100
            height: implicitHeight
            color: "white"
            text: config.footer
            wrapMode: Text.WordWrap
            font.pixelSize: archlinux.height / 20
            elide: Text.ElideRight
        }
    }

    Component.onCompleted: {
        if (name.text == "")
            name.focus = true
        else
            password.focus = true
    }
}

