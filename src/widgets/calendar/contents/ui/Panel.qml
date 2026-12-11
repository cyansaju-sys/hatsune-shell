import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.workspace.calendar as PlasmaCalendar
import "components"

// En vertical: el día elegido, las pestañas, el calendario en una tarjeta y los eventos
FocusScope {
    id: panel

    // Mediodía, para que ningún cambio de huso horario mueva la fecha de día
    function noon(date) {
        return new Date(date.getFullYear(), date.getMonth(), date.getDate(), 12);
    }

    readonly property var locale: Qt.locale()
    readonly property date today: noon(root.now)
    // Cambia solo al pasar de día, no cada segundo
    readonly property string todayKey: today.toDateString()
    property date selectedDate: noon(new Date())
    property var events: []
    // "days", "months" o "years"
    property string mode: "days"
    readonly property int decade: calendar.year - calendar.year % 10

    Layout.minimumWidth: 340
    Layout.preferredWidth: 340
    Layout.maximumWidth: 340
    Layout.minimumHeight: 580
    Layout.preferredHeight: 580
    Layout.maximumHeight: 580

    function capitalize(text) {
        return text.charAt(0).toUpperCase() + text.slice(1);
    }

    function select(date) {
        if (date.toDateString() !== selectedDate.toDateString()) {
            selectedDate = date;
        }
        refreshEvents();
    }

    function refreshEvents() {
        events = calendar.daysModel.eventsForDate(selectedDate);
    }

    function goToToday() {
        mode = "days";
        calendar.resetToToday();
        select(today);
    }

    // Avanza o retrocede un mes, un año o una década según la vista
    function step(direction) {
        if (mode === "days") {
            direction > 0 ? calendar.nextMonth() : calendar.previousMonth();
        } else if (mode === "months") {
            direction > 0 ? calendar.nextYear() : calendar.previousYear();
        } else {
            direction > 0 ? calendar.nextDecade() : calendar.previousDecade();
        }
    }

    function moveSelection(days) {
        const date = new Date(selectedDate);
        date.setDate(date.getDate() + days);
        calendar.goToYearAndMonth(date.getFullYear(), date.getMonth() + 1);
        select(date);
    }

    onTodayKeyChanged: goToToday()

    // Al reabrir vuelve a hoy
    Connections {
        target: root
        function onExpandedChanged() {
            if (root.expanded) {
                panel.goToToday();
                panel.forceActiveFocus();
            }
        }
    }

    focus: true
    Keys.onEscapePressed: event => {
        root.expanded = false;
        event.accepted = true;
    }
    Keys.onLeftPressed: moveSelection(-1)
    Keys.onRightPressed: moveSelection(1)
    Keys.onUpPressed: moveSelection(-7)
    Keys.onDownPressed: moveSelection(7)

    PlasmaCalendar.EventPluginsManager {
        id: plugins
        enabledPlugins: ["holidaysevents"]
    }

    PlasmaCalendar.Calendar {
        id: calendar
        days: 7
        weeks: 6
        firstDayOfWeek: panel.locale.firstDayOfWeek
        today: panel.today

        Component.onCompleted: {
            daysModel.setPluginsManager(plugins);
            panel.goToToday();
        }
    }

    // Los eventos llegan después, cuando cada plugin termina de cargarlos
    Connections {
        target: calendar.daysModel
        function onAgendaUpdated(updatedDate) {
            panel.refreshEvents();
        }
    }

    // Dentro del marco de Plasma (opaco y del mismo color) para conservar sus esquinas de abajo
    // redondeadas; el radio es el del marco (14) menos su margen (4). Arriba, pegado al panel,
    // sobresale y deja las esquinas rectas
    Rectangle {
        anchors.fill: parent
        anchors.topMargin: -16
        bottomLeftRadius: 10
        bottomRightRadius: 10
        color: root.bg
    }

    component Button: Tile {
        Layout.fillWidth: false
        Layout.preferredWidth: 34
        checked: false
    }

    // Casilla del calendario: día, mes o año. Redonda en los días y en píldora en el resto
    component Cell: Item {
        id: cell

        property alias text: main.text
        property bool current: true
        property bool isToday: false
        property bool isSelected: false
        property bool marked: false
        signal clicked()

        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.preferredWidth: 1
        Layout.preferredHeight: 1

        Rectangle {
            anchors.centerIn: parent
            width: Math.min(parent.width, 84)
            height: Math.min(parent.height, 42)
            radius: height / 2
            color: cell.isToday ? root.accent
                : (cell.isSelected ? root.selected : (area.containsMouse ? root.raised : "transparent"))

            Label {
                id: main
                anchors.centerIn: parent
                color: cell.isToday ? root.accentText : (cell.current ? root.fg : root.dim)
                opacity: cell.current ? 1 : 0.5
                font.bold: cell.isToday || cell.isSelected
            }

            // Punto: el día tiene eventos
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 1
                width: 4
                height: 4
                radius: 2
                visible: cell.marked
                color: cell.isToday ? root.accentText : root.accent
            }
        }

        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            onClicked: cell.clicked()
        }
    }

    Appear {
        items: [content]
    }

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        // Día elegido
        RowLayout {
            Layout.leftMargin: 6
            spacing: 12

            Label {
                text: panel.selectedDate.getDate()
                color: root.accent
                font.pointSize: 34
                font.bold: true
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Label {
                    Layout.fillWidth: true
                    text: panel.capitalize(panel.locale.toString(panel.selectedDate, "dddd"))
                    font.pointSize: 14
                    font.bold: true
                }
                Label {
                    Layout.fillWidth: true
                    text: panel.capitalize(panel.locale.toString(panel.selectedDate, "MMMM 'de' yyyy"))
                    color: root.accent
                }
            }
            Button {
                Layout.alignment: Qt.AlignTop
                icon: "configure-symbolic"
                tip: "Ajustes de fecha y hora"
                onClicked: root.openDateSettings()
            }
            Button {
                Layout.alignment: Qt.AlignTop
                checked: root.pinned
                icon: "window-pin-symbolic"
                tip: root.pinned ? "No mantener abierto" : "Mantener abierto"
                onClicked: root.pinned = !root.pinned
            }
        }

        // Pestañas
        RowLayout {
            spacing: 4

            Repeater {
                model: [{ key: "days", text: "Días" }, { key: "months", text: "Meses" }, { key: "years", text: "Años" }]

                delegate: TextButton {
                    id: tab

                    required property var modelData

                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    text: modelData.text
                    color: panel.mode === modelData.key ? root.selected : root.card
                    onClicked: panel.mode = tab.modelData.key
                }
            }
        }

        // Calendario
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 332
            radius: 16
            color: root.card

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 6

                RowLayout {
                    spacing: 4

                    Label {
                        Layout.fillWidth: true
                        Layout.leftMargin: 6
                        text: panel.mode === "days" ? panel.capitalize(panel.locale.standaloneMonthName(calendar.month - 1)) + " " + calendar.year
                            : (panel.mode === "months" ? calendar.year : panel.decade + " – " + (panel.decade + 9))
                        color: root.accent
                        font.bold: true
                    }
                    Button {
                        implicitHeight: 28
                        icon: "arrow-left-symbolic"
                        tip: "Anterior"
                        onClicked: panel.step(-1)
                    }
                    TextButton {
                        text: "Hoy"
                        color: root.raised
                        onClicked: panel.goToToday()
                    }
                    Button {
                        implicitHeight: 28
                        icon: "arrow-right-symbolic"
                        tip: "Siguiente"
                        onClicked: panel.step(1)
                    }
                }

                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    // La rueda cambia de mes, año o década
                    WheelHandler {
                        property int delta: 0
                        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                        onWheel: event => {
                            delta += event.angleDelta.y;
                            if (Math.abs(delta) >= 120) {
                                panel.step(delta > 0 ? -1 : 1);
                                delta = 0;
                            }
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        visible: panel.mode === "days"
                        spacing: 4

                        RowLayout {
                            spacing: 4

                            Repeater {
                                model: 7

                                delegate: Label {
                                    required property int index

                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1
                                    horizontalAlignment: Text.AlignHCenter
                                    text: panel.locale.dayName((panel.locale.firstDayOfWeek + index) % 7, Locale.ShortFormat)
                                    color: root.dim
                                    font.bold: true
                                }
                            }
                        }

                        GridLayout {
                            columns: 7
                            rowSpacing: 2
                            columnSpacing: 4
                            uniformCellWidths: true
                            uniformCellHeights: true

                            Repeater {
                                model: calendar.daysModel

                                delegate: Cell {
                                    id: day

                                    required property var model
                                    readonly property date date: new Date(model.yearNumber, model.monthNumber - 1, model.dayNumber, 12)
                                    text: model.dayNumber
                                    current: model.isCurrent
                                    isToday: date.toDateString() === panel.todayKey
                                    isSelected: date.toDateString() === panel.selectedDate.toDateString()
                                    marked: (model.eventCount ?? 0) > 0
                                    onClicked: {
                                        const target = day.date;
                                        if (!day.model.isCurrent) {
                                            calendar.goToYearAndMonth(target.getFullYear(), target.getMonth() + 1);
                                        }
                                        panel.select(target);
                                    }
                                }
                            }
                        }
                    }

                    GridLayout {
                        anchors.fill: parent
                        visible: panel.mode === "months"
                        columns: 3
                        uniformCellWidths: true
                        uniformCellHeights: true

                        Repeater {
                            model: 12

                            delegate: Cell {
                                required property int index

                                text: panel.capitalize(panel.locale.standaloneMonthName(index))
                                isToday: index === panel.today.getMonth() && calendar.year === panel.today.getFullYear()
                                isSelected: index === calendar.month - 1
                                onClicked: {
                                    calendar.goToMonth(index + 1);
                                    panel.mode = "days";
                                }
                            }
                        }
                    }

                    // La década, con un año antes y otro después
                    GridLayout {
                        anchors.fill: parent
                        visible: panel.mode === "years"
                        columns: 3
                        uniformCellWidths: true
                        uniformCellHeights: true

                        Repeater {
                            model: 12

                            delegate: Cell {
                                required property int index
                                readonly property int year: panel.decade - 1 + index

                                text: year
                                current: index > 0 && index < 11
                                isToday: year === panel.today.getFullYear()
                                isSelected: year === calendar.year
                                onClicked: {
                                    calendar.goToYear(year);
                                    panel.mode = "months";
                                }
                            }
                        }
                    }
                }
            }
        }

        // Eventos del día elegido
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            radius: 16
            color: root.card

            Label {
                x: 14
                y: 10
                text: "Eventos"
                color: root.accent
                font.bold: true
            }
            Label {
                anchors.centerIn: parent
                anchors.verticalCenterOffset: 10
                visible: panel.events.length === 0
                text: "No hay eventos para " + (panel.selectedDate.toDateString() === panel.todayKey ? "hoy" : "este día")
                color: root.dim
            }

                ListView {
                    anchors.fill: parent
                    anchors.margins: 10
                    anchors.topMargin: 34
                    clip: true
                    spacing: 6
                    model: panel.events

                    delegate: Rectangle {
                        id: entry

                        required property var modelData

                        width: ListView.view.width
                        height: info.implicitHeight + 14
                        radius: 12
                        color: root.raised

                        Rectangle {
                            x: 8
                            anchors.verticalCenter: parent.verticalCenter
                            width: 4
                            height: parent.height - 14
                            radius: 2
                            color: entry.modelData.eventColor || root.accent
                        }
                        Column {
                            id: info
                            x: 20
                            width: parent.width - 28
                            anchors.verticalCenter: parent.verticalCenter

                            Label {
                                width: parent.width
                                text: entry.modelData.title
                                wrapMode: Text.WordWrap
                            }
                            Label {
                                width: parent.width
                                text: entry.modelData.isAllDay ? "Todo el día"
                                    : root.formatTime(entry.modelData.startDateTime, false) + " – " + root.formatTime(entry.modelData.endDateTime, false)
                                color: root.dim
                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                            }
                        }
                    }
                }
        }
    }
}
