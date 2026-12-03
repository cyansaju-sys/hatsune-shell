import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import SddmComponents 2.0

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: bgColor

    readonly property string fontFamily: config.font || "Cascadia Code"
    // Paleta Hatsune: la misma del esquema de color y de los widgets
    readonly property color bgColor: config.background_color || "#141a20"
    readonly property color fg: config.foreground || "#e6e9e5"
    readonly property color accent: config.accent || "#7cc7e0"
    readonly property color accentText: "#050505"
    readonly property color alert: config.alert || "#da4453"
    readonly property color card: mix(fg, 0.08)
    readonly property color raised: mix(fg, 0.17)
    readonly property color dim: mix(fg, 0.65)
    readonly property color selected: mix(accent, 0.28)
    function mix(c, amount) { return Qt.tint(bgColor, Qt.alpha(c, amount)) }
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
        Rectangle { anchors.fill: parent; color: root.bgColor; opacity: 0.82 }
        Rectangle {  // borde derecho
            anchors.right: parent.right
            width: 1; height: parent.height
            color: root.fg; opacity: 0.12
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
                color: root.fg
                font.pixelSize: Math.min(96, panel.width * 0.3); font.bold: true
                text: Qt.formatTime(new Date(), "hh:mm")
            }
            Text { font.family: root.fontFamily;
                id: date
                anchors.horizontalCenter: parent.horizontalCenter
                color: root.accent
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
                color: ma.containsMouse ? root.raised : root.card
                border.width: 1
                border.color: root.showUsers ? root.accent : color
                Row {
                    anchors.centerIn: parent; spacing: 8
                    Text { font.family: root.fontFamily; color: root.fg; font.pixelSize: 16; font.bold: true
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
                radius: 12; color: root.card; clip: true
                Behavior on height { NumberAnimation { duration: 150 } }
                ListView {
                    id: userList
                    anchors.fill: parent; anchors.margins: 6
                    model: userModel
                    clip: true
                    delegate: Rectangle {
                        width: userList.width; height: 40; radius: 12
                        color: index === root.currentUser ? root.selected
                             : (dm.containsMouse ? root.raised : "transparent")
                        Text { font.family: root.fontFamily;
                            anchors.verticalCenter: parent.verticalCenter
                            x: 14
                            color: root.fg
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
                color: root.card
                border.width: root.failed ? 2 : 1
                border.color: root.failed ? root.alert : (password.activeFocus ? root.accent : root.card)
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
                    color: root.fg; font.pixelSize: 16
                    selectionColor: root.accent
                    selectedTextColor: root.accentText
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
                        color: root.dim; font.pixelSize: 16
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
                color: root.alert; font.pixelSize: 14
                text: "Contraseña incorrecta"
            }

            Rectangle {
                id: loginBtn
                width: parent.width; height: 42; radius: 21
                color: lm.pressed ? Qt.darker(root.accent, 1.25) : (lm.containsMouse ? Qt.lighter(root.accent, 1.12) : root.accent)
                Text { font.family: root.fontFamily; anchors.centerIn: parent; color: root.accentText; font.pixelSize: 16; font.bold: true; text: "Iniciar sesión" }
                MouseArea { id: lm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: doLogin() }
            }

            // sesión
            Item {
                width: parent.width; height: 24
                Text { font.family: root.fontFamily;
                    anchors.centerIn: parent
                    color: root.dim; font.pixelSize: 13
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
                radius: 12; color: root.card; clip: true
                ListView {
                    id: sessList
                    anchors.fill: parent; anchors.margins: 6
                    model: sessionModel; clip: true
                    delegate: Rectangle {
                        width: sessList.width; height: 36; radius: 12
                        color: index === root.currentSession ? root.selected : (sm.containsMouse ? root.raised : "transparent")
                        Text { font.family: root.fontFamily;
                            anchors.verticalCenter: parent.verticalCenter; x: 14
                            color: root.fg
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
        Rectangle {
            anchors.bottom: powerRow.top
            anchors.bottomMargin: 18
            anchors.horizontalCenter: parent.horizontalCenter
            width: form.width; height: 1
            color: root.raised
        }
        Row {
            id: powerRow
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
                        color: pm.pressed ? Qt.darker(root.raised, 1.25)
                             : (pm.containsMouse ? root.raised : root.card)
                        Image { anchors.centerIn: parent; width: 22; height: 22; sourceSize: Qt.size(44, 44)
                                source: ["assets/poweroff.svg", "assets/reboot.svg", "assets/suspend.svg", "assets/hibernate.svg"][modelData.a] }
                    }
                    Text { font.family: root.fontFamily;
                        anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter
                        color: root.dim; font.pixelSize: 12; text: modelData.t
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

    // Entrada suave, la misma de los popups: el contenido aparece creciendo un poco
    ParallelAnimation {
        id: appear
        NumberAnimation { targets: [clock, form]; property: "scale"; from: 0.94; to: 1; duration: 220; easing.type: Easing.OutCubic }
        NumberAnimation { targets: [clock, form]; property: "opacity"; from: 0; to: 1; duration: 180 }
    }

    Component.onCompleted: {
        appear.start()
        password.forceActiveFocus()
    }
}
