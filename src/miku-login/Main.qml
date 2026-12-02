import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#000000"

    readonly property string fontFamily: config.font || "Cascadia Code"
    readonly property color accent: config.accent || "#8fb8d8"
    readonly property string panelCfg: String(config.panelWidth || "20%")
    readonly property real panelW: Math.min(panelCfg.indexOf("%") >= 0
                                            ? width * parseFloat(panelCfg) / 100
                                            : parseFloat(panelCfg) || 420,
                                            width * 0.9)
    property int currentUser: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int currentSession: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property bool showUsers: false
    property bool showSessions: false
    property bool failed: false

    function userName(i)  { return userModel.data(userModel.index(i, 0), 257) || "" }  // Qt::UserRole+1 = name
    function userReal(i)  { return userModel.data(userModel.index(i, 0), 258) || userName(i) }
    function sessName(i)  { return sessionModel.data(sessionModel.index(i, 0), 260) || "" }

    TextConstants { id: textConstants }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.failed = true
            password.text = ""
            password.forceActiveFocus()
            shake.start()
        }
        function onLoginSucceeded() { root.failed = false }
    }

    // ---------- Fondo ----------
    Image {
        id: bg
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
    }

    // ---------- Panel lateral izquierdo con cristal difuminado ----------
    Item {
        id: panel
        x: 0; y: 0
        width: root.panelW
        height: root.height

        ShaderEffectSource {
            id: snap
            anchors.fill: parent
            sourceItem: bg
            sourceRect: Qt.rect(0, 0, panel.width, panel.height)
            visible: false
        }
        MultiEffect {
            anchors.fill: parent
            source: snap
            blurEnabled: true
            blur: 1.0
            blurMax: 64
            brightness: -0.15
            saturation: -0.1
        }
        Rectangle { anchors.fill: parent; color: "#0b1012"; opacity: 0.75 }
        Rectangle {  // borde derecho
            anchors.right: parent.right
            width: 1; height: parent.height
            color: "#ffffff"; opacity: 0.12
        }

        // ---- Reloj ----
        Column {
            id: clock
            anchors.top: parent.top
            anchors.topMargin: parent.height * 0.1
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 4
            Text { font.family: root.fontFamily;
                id: time
                anchors.horizontalCenter: parent.horizontalCenter
                color: "white"
                font.pixelSize: Math.min(96, panel.width * 0.3); font.bold: true
                text: Qt.formatTime(new Date(), "hh:mm")
            }
            Text { font.family: root.fontFamily;
                id: date
                anchors.horizontalCenter: parent.horizontalCenter
                color: "white"; opacity: 0.85
                font.pixelSize: Math.min(22, panel.width * 0.1); font.bold: true
                text: Qt.formatDate(new Date(), "dddd d MMMM")
            }
            Timer {
                interval: 1000; running: true; repeat: true
                onTriggered: {
                    var d = new Date()
                    time.text = Qt.formatTime(d, "hh:mm")
                    date.text = Qt.formatDate(d, "dddd d MMMM")
                }
            }
        }

        // ---- Formulario ----
        Column {
            id: form
            width: parent.width - Math.min(80, parent.width * 0.12)
            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.45
            spacing: 14

            Rectangle {
                id: userBtn
                width: parent.width; height: 42; radius: 21
                color: ma.containsMouse ? "#2c3b40" : "#1a2326"
                opacity: 0.95
                Row {
                    anchors.centerIn: parent; spacing: 8
                    Text { font.family: root.fontFamily; color: "white"; font.pixelSize: 16; font.bold: true
                           text: root.userReal(root.currentUser) }
                    Image { width: 16; height: 16; anchors.verticalCenter: parent.verticalCenter
                            source: "assets/chevron-down.svg"; sourceSize: Qt.size(32, 32) }
                }
                MouseArea {
                    id: ma; anchors.fill: parent; hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: { root.showUsers = !root.showUsers; root.showSessions = false }
                }
            }

            // lista de usuarios desplegable
            Rectangle {
                width: parent.width
                height: root.showUsers ? Math.min(userList.contentHeight, 200) + 12 : 0
                visible: height > 0
                radius: 14; color: "#10181a"; clip: true
                Behavior on height { NumberAnimation { duration: 150 } }
                ListView {
                    id: userList
                    anchors.fill: parent; anchors.margins: 6
                    model: userModel
                    clip: true
                    delegate: Rectangle {
                        width: userList.width; height: 40; radius: 10
                        color: index === root.currentUser ? root.accent
                             : (dm.containsMouse ? "#2c3b40" : "transparent")
                        Text { font.family: root.fontFamily;
                            anchors.verticalCenter: parent.verticalCenter
                            x: 14
                            color: index === root.currentUser ? "#000000" : "white"
                            font.pixelSize: 15
                            text: (model.realName || model.name) + "  (" + model.name + ")"
                        }
                        MouseArea {
                            id: dm; anchors.fill: parent; hoverEnabled: true
                            onClicked: {
                                root.currentUser = index
                                root.showUsers = false
                                root.failed = false
                                password.forceActiveFocus()
                            }
                        }
                    }
                }
            }

            // contraseña
            Rectangle {
                width: parent.width; height: 42; radius: 21
                color: "#1a2326"
                border.width: root.failed ? 2 : 0
                border.color: "#e06c75"
                transform: Translate { id: shakeT }
                SequentialAnimation {
                    id: shake
                    NumberAnimation { target: shakeT; property: "x"; to: -10; duration: 50 }
                    NumberAnimation { target: shakeT; property: "x"; to: 10; duration: 80 }
                    NumberAnimation { target: shakeT; property: "x"; to: 0; duration: 50 }
                }
                TextInput { font.family: root.fontFamily;
                    id: password
                    anchors.fill: parent
                    anchors.leftMargin: 20; anchors.rightMargin: 48
                    verticalAlignment: TextInput.AlignVCenter
                    color: "white"; font.pixelSize: 16
                    echoMode: reveal.checked ? TextInput.Normal : TextInput.Password
                    passwordCharacter: "•"
                    focus: true
                    clip: true
                    selectByMouse: true
                    Keys.onPressed: function(e) {
                        if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) {
                            doLogin(); e.accepted = true
                        }
                    }
                    Text { font.family: root.fontFamily;
                        visible: !password.text.length
                        anchors.verticalCenter: parent.verticalCenter
                        color: "white"; opacity: 0.45; font.pixelSize: 16
                        text: "Contraseña"
                    }
                }
                // ojo para mostrar/ocultar
                Image {
                    id: reveal
                    property bool checked: false
                    width: 20; height: 20
                    anchors.right: parent.right; anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    opacity: checked ? 1 : 0.6
                    source: checked ? "assets/eye-off.svg" : "assets/eye.svg"
                    sourceSize: Qt.size(40, 40)
                    MouseArea {
                        anchors.fill: parent; anchors.margins: -8
                        cursorShape: Qt.PointingHandCursor
                        onClicked: reveal.checked = !reveal.checked
                    }
                }
            }

            Text { font.family: root.fontFamily;
                visible: root.failed
                anchors.horizontalCenter: parent.horizontalCenter
                color: "#e06c75"; font.pixelSize: 14
                text: "Contraseña incorrecta"
            }

            Rectangle {
                id: loginBtn
                width: parent.width; height: 42; radius: 21
                color: lm.pressed ? "#000000" : (lm.containsMouse ? "#232f33" : "#000000")
                Text { font.family: root.fontFamily; anchors.centerIn: parent; color: "white"; font.pixelSize: 16; font.bold: true; text: "Iniciar sesión" }
                MouseArea { id: lm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: doLogin() }
            }

            // sesión
            Item {
                width: parent.width; height: 24
                Text { font.family: root.fontFamily;
                    anchors.centerIn: parent
                    color: "white"; opacity: 0.7; font.pixelSize: 13
                    text: "Sesión: " + root.sessName(root.currentSession) + "  ▾"
                    MouseArea {
                        anchors.fill: parent; cursorShape: Qt.PointingHandCursor
                        onClicked: { root.showSessions = !root.showSessions; root.showUsers = false }
                    }
                }
            }
            Rectangle {
                width: parent.width
                height: root.showSessions ? Math.min(sessList.contentHeight, 160) + 12 : 0
                visible: height > 0
                radius: 14; color: "#10181a"; clip: true
                ListView {
                    id: sessList
                    anchors.fill: parent; anchors.margins: 6
                    model: sessionModel; clip: true
                    delegate: Rectangle {
                        width: sessList.width; height: 36; radius: 10
                        color: index === root.currentSession ? root.accent : (sm.containsMouse ? "#2c3b40" : "transparent")
                        Text { font.family: root.fontFamily;
                            anchors.verticalCenter: parent.verticalCenter; x: 14
                            color: index === root.currentSession ? "#000000" : "white"
                            font.pixelSize: 14; text: model.name
                        }
                        MouseArea {
                            id: sm; anchors.fill: parent; hoverEnabled: true
                            onClicked: { root.currentSession = index; root.showSessions = false; password.forceActiveFocus() }
                        }
                    }
                }
            }
        }

        // ---- Botones de energía ----
        Row {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 40
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 0
            Repeater {
                model: [
                    { t: "Apagar",    ok: sddm.canPowerOff, a: 0 },
                    { t: "Reiniciar", ok: sddm.canReboot,   a: 1 },
                    { t: "Suspender", ok: sddm.canSuspend,  a: 2 },
                    { t: "Hibernar",  ok: sddm.canHibernate,a: 3 }
                ]
                delegate: Item {
                    visible: modelData.ok
                    width: visible ? Math.min(70, (panel.width - 16) / 4) : 0; height: 64
                    Rectangle {
                        width: Math.min(44, parent.width - 4); height: width; radius: width / 2
                        anchors.horizontalCenter: parent.horizontalCenter
                        color: pm.containsMouse ? "#2c3b40" : "#1a2326"
                        Image { anchors.centerIn: parent; width: 22; height: 22; sourceSize: Qt.size(44, 44)
                                source: ["assets/poweroff.svg", "assets/reboot.svg", "assets/suspend.svg", "assets/hibernate.svg"][modelData.a] }
                    }
                    Text { font.family: root.fontFamily;
                        anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter
                        color: "white"; opacity: 0.8; font.pixelSize: 12; text: modelData.t
                        visible: parent.width >= 60
                    }
                    MouseArea {
                        id: pm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onClicked: [sddm.powerOff, sddm.reboot, sddm.suspend, sddm.hibernate][modelData.a]()
                    }
                }
            }
        }
    }

    function doLogin() {
        sddm.login(userName(currentUser), password.text, currentSession)
    }

    Component.onCompleted: password.forceActiveFocus()
}
