import QtQuick
import QtQuick.Layouts
import org.kde.coreaddons as KCoreAddons
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.plasma5support as P5Support
import "components"

// Una tarjeta por apartado, plegadas, y abajo los accesos y el pin
FocusScope {
    id: panel

    property string openSection: ""

    // Lo que devuelve probe.sh
    property var temps: []
    property var fans: []
    property var battery: null
    property var disks: []
    property var addresses: []

    readonly property string probe: "sh '" + decodeURIComponent(Qt.resolvedUrl("../code/probe.sh").toString().replace(/^file:\/\//, "")) + "'"

    Layout.minimumWidth: 340
    Layout.preferredWidth: 340
    Layout.maximumWidth: 340
    Layout.minimumHeight: 520
    Layout.preferredHeight: 520
    Layout.maximumHeight: 520

    focus: true
    Keys.onEscapePressed: event => {
        root.expanded = false;
        event.accepted = true;
    }

    Connections {
        target: root
        function onExpandedChanged() {
            if (root.expanded) {
                panel.forceActiveFocus();
            }
        }
    }

    function number(sensor) {
        return Number(sensor.value) || 0;
    }

    function percent(value) {
        return Math.round(value) + "%";
    }

    function bytes(value) {
        return KCoreAddons.Format.formatByteSize(value, 1);
    }

    function rate(value) {
        return bytes(value) + "/s";
    }

    function degrees(value) {
        return value > 0 ? Math.round(value) + " °C" : "—";
    }

    function duration(seconds) {
        const days = Math.floor(seconds / 86400);
        const hours = Math.floor(seconds % 86400 / 3600);
        const minutes = Math.floor(seconds % 3600 / 60);
        return (days > 0 ? days + "d " : "") + hours + "h " + minutes + "m";
    }

    // Número final de la etiqueta, para que "Core 4" vaya antes que "Core 10"
    function order(label) {
        return Number(label.match(/\d+$/)?.[0] ?? 0);
    }

    function parse(output) {
        const found = { temp: [], fan: [], disk: [], ip: [], bat: [] };
        for (const line of output.split("\n")) {
            const fields = line.split("|");
            found[fields[0]]?.push(fields.slice(1));
        }
        temps = found.temp.map(f => ({ chip: f[0], label: f[1], value: Number(f[2]) / 1000 })).filter(t => t.value > 0)
            .sort((a, b) => a.chip.localeCompare(b.chip) || b.label.startsWith("Package") - a.label.startsWith("Package")
                || order(a.label) - order(b.label) || a.label.localeCompare(b.label));
        fans = found.fan.map(f => ({ chip: f[0], label: f[1], value: Number(f[2]) }));
        disks = found.disk.map(f => ({ mount: f[0], used: Number(f[1]), total: Number(f[2]) }));
        addresses = found.ip.map(f => [f[0], f[1]]);
        const b = found.bat[0];
        battery = b ? {
            percent: Number(b[0]), status: b[1], full: Number(b[2]), design: Number(b[3]),
            cycles: Number(b[4]), watts: Number(b[5]) / 1000000
        } : null;
    }

    // Nombre legible del sensor; los del procesador ya lo traen ("Core 0")
    function sensorName(temp) {
        if (temp.chip === "coretemp" || temp.chip === "k10temp") {
            return temp.label.replace("Package id 0", "Procesador").replace("Core", "Núcleo") || "Procesador";
        }
        const names = { nvme: "SSD", acpitz: "Placa", iwlwifi_1: "Wi-Fi", amdgpu: "Gráfica" };
        const name = names[temp.chip] ?? temp.chip;
        return temp.label && temp.label !== "Composite" ? name + " · " + temp.label : name;
    }

    // El paquete del procesador; si el equipo no lo informa, la media de Plasma
    readonly property real cpuTemp: {
        const main = temps.find(t => t.label.startsWith("Package") || t.label === "Tctl");
        return main ? main.value : number(cpuTempSensor);
    }

    P5Support.DataSource {
        id: executable
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source);
            if (source === panel.probe) {
                panel.parse(String(data.stdout));
            }
        }
    }

    Timer {
        interval: 2000
        repeat: true
        running: root.expanded
        triggeredOnStart: true
        onTriggered: executable.connectSource(panel.probe)
    }

    function launch(command) {
        // El motor "executable" ignora una fuente ya conectada: el comentario la hace única
        executable.connectSource(command + " # " + Date.now());
        root.expanded = false;
    }

    // Siempre activo: la suscripción a un sensor se comparte en plasmashell y, si se
    // desactiva al cerrar el popup, congela los mismos sensores en otros widgets del panel
    component Reading: Sensors.Sensor {
        updateRateLimit: 2000
    }

    Reading { id: cpu; sensorId: "cpu/all/usage" }
    Reading { id: cpuSystem; sensorId: "cpu/all/system" }
    Reading { id: cpuUser; sensorId: "cpu/all/user" }
    Reading { id: cpuFrequency; sensorId: "cpu/all/averageFrequency" }
    Reading { id: cpuCores; sensorId: "cpu/all/coreCount" }
    Reading { id: cpuTempSensor; sensorId: "cpu/all/averageTemperature" }
    Reading { id: load1; sensorId: "cpu/loadaverages/loadaverage1" }
    Reading { id: load5; sensorId: "cpu/loadaverages/loadaverage5" }
    Reading { id: load15; sensorId: "cpu/loadaverages/loadaverage15" }
    Reading { id: memFree; sensorId: "memory/physical/free" }
    Reading { id: memCache; sensorId: "memory/physical/cache" }
    Reading { id: swapUsed; sensorId: "memory/swap/used" }
    Reading { id: swapTotal; sensorId: "memory/swap/total" }
    Reading { id: gpuName; sensorId: "gpu/gpu0/name" }
    Reading { id: gpuFrequency; sensorId: "gpu/gpu0/coreFrequency" }
    Reading { id: gpuTemp; sensorId: "gpu/gpu0/temperature" }
    Reading { id: gpuPower; sensorId: "gpu/gpu0/power" }
    Reading { id: vramUsed; sensorId: "gpu/gpu0/usedVram" }
    Reading { id: vramTotal; sensorId: "gpu/gpu0/totalVram" }
    Reading { id: download; sensorId: "network/all/download" }
    Reading { id: upload; sensorId: "network/all/upload" }
    Reading { id: totalDownload; sensorId: "network/all/totalDownload" }
    Reading { id: totalUpload; sensorId: "network/all/totalUpload" }
    Reading { id: diskUsed; sensorId: "disk/all/used" }
    Reading { id: diskTotal; sensorId: "disk/all/total" }
    Reading { id: diskRead; sensorId: "disk/all/read" }
    Reading { id: diskWrite; sensorId: "disk/all/write" }
    Reading { id: uptime; sensorId: "os/system/uptime" }
    Reading { id: hostname; sensorId: "os/system/hostname" }
    Reading { id: system; sensorId: "os/system/prettyName" }
    Reading { id: kernel; sensorId: "os/kernel/prettyName" }
    Reading { id: plasma; sensorId: "os/plasma/plasmaVersion" }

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
        Layout.preferredWidth: 40
        checked: false
    }

    Appear {
        items: [content]
    }

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: 10
        spacing: 8

        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: sections.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            ColumnLayout {
                id: sections
                width: parent.width
                spacing: 6

                Section {
                    key: "temperature"
                    icon: "temperature-normal-symbolic"
                    title: "Temperatura"
                    value: panel.degrees(panel.cpuTemp)
                    warn: panel.cpuTemp >= 85
                    details: panel.temps.map(t => [panel.sensorName(t), panel.degrees(t.value)])
                }
                Section {
                    visible: panel.fans.length > 0
                    key: "fan"
                    icon: Qt.resolvedUrl("../images/fan.svg")
                    title: "Ventilador"
                    value: Math.max(0, ...panel.fans.map(f => f.value)) + " RPM"
                    details: panel.fans.map((f, i) => [f.label || "Ventilador " + (i + 1), f.value + " RPM"])
                }
                Section {
                    key: "memory"
                    icon: "memory-symbolic"
                    title: "Memoria"
                    ratio: root.memTotal > 0 ? root.memUsed / root.memTotal : 0
                    value: panel.percent(ratio * 100)
                    warn: ratio >= 0.9
                    details: [
                        ["Usada", panel.bytes(root.memUsed)],
                        ["Total", panel.bytes(root.memTotal)],
                        ["Libre", panel.bytes(panel.number(memFree))],
                        ["Caché", panel.bytes(panel.number(memCache))],
                        ["Swap", panel.bytes(panel.number(swapUsed)) + " de " + panel.bytes(panel.number(swapTotal))]
                    ]
                }
                Section {
                    key: "cpu"
                    icon: "cpu-symbolic"
                    title: "Procesador"
                    ratio: panel.number(cpu) / 100
                    value: panel.percent(panel.number(cpu))
                    warn: ratio >= 0.9
                    details: [
                        ["Usuario", panel.percent(panel.number(cpuUser))],
                        ["Sistema", panel.percent(panel.number(cpuSystem))],
                        ["Frecuencia media", Math.round(panel.number(cpuFrequency)) + " MHz"],
                        ["Hilos", String(panel.number(cpuCores))],
                        ["Carga (1, 5, 15 min)", [load1, load5, load15].map(s => panel.number(s).toFixed(2)).join("  ")]
                    ]
                }
                Section {
                    visible: panel.battery !== null
                    key: "battery"
                    icon: "battery-100-symbolic"
                    title: "Batería"
                    ratio: (panel.battery?.percent ?? 0) / 100
                    value: (panel.battery?.percent ?? 0) + "%"
                    warn: (panel.battery?.percent ?? 100) <= 20 && panel.battery?.status === "Discharging"
                    details: {
                        const b = panel.battery;
                        if (!b) {
                            return [];
                        }
                        const states = { Charging: "Cargando", Discharging: "Descargando", Full: "Completa", "Not charging": "Sin cargar" };
                        const lines = [["Estado", states[b.status] ?? b.status]];
                        if (b.watts > 0) {
                            lines.push(["Potencia", b.watts.toFixed(1) + " W"]);
                        }
                        if (b.design > 0) {
                            lines.push(["Salud", panel.percent(Math.min(100, b.full / b.design * 100))]);
                        }
                        if (b.cycles > 0) {
                            lines.push(["Ciclos", String(b.cycles)]);
                        }
                        return lines;
                    }
                }
                Section {
                    key: "system"
                    icon: "computer-symbolic"
                    title: "Sistema"
                    value: panel.duration(panel.number(uptime))
                    details: [
                        ["Equipo", String(hostname.value ?? "")],
                        ["Sistema", String(system.value ?? "")],
                        ["Kernel", String(kernel.value ?? "")],
                        ["Plasma", String(plasma.value ?? "")]
                    ]
                }
                Section {
                    key: "network"
                    icon: "network-wired-symbolic"
                    title: "Red"
                    value: panel.rate(panel.number(download) + panel.number(upload))
                    details: [
                        ["Bajada", panel.rate(panel.number(download))],
                        ["Subida", panel.rate(panel.number(upload))],
                        ["Descargado", panel.bytes(panel.number(totalDownload))],
                        ["Enviado", panel.bytes(panel.number(totalUpload))],
                        ...panel.addresses
                    ]
                }
                Section {
                    key: "storage"
                    icon: "drive-harddisk-symbolic"
                    title: "Almacenamiento"
                    ratio: panel.number(diskTotal) > 0 ? panel.number(diskUsed) / panel.number(diskTotal) : 0
                    value: panel.percent(ratio * 100)
                    warn: ratio >= 0.9
                    details: [
                        ...panel.disks.map(d => [d.mount, panel.bytes(d.used) + " de " + panel.bytes(d.total)]),
                        ["Lectura", panel.rate(panel.number(diskRead))],
                        ["Escritura", panel.rate(panel.number(diskWrite))]
                    ]
                }
                Section {
                    key: "gpu"
                    icon: Qt.resolvedUrl("../images/gpu.svg")
                    title: "GPU"
                    ratio: root.gpuUsage / 100
                    value: panel.percent(root.gpuUsage)
                    // Las gráficas integradas no informan de todo: se omite lo que venga a cero
                    details: {
                        const lines = [["Modelo", String(gpuName.value ?? "")]];
                        if (panel.number(gpuFrequency) > 0) {
                            lines.push(["Frecuencia", Math.round(panel.number(gpuFrequency)) + " MHz"]);
                        }
                        if (panel.number(gpuTemp) > 0) {
                            lines.push(["Temperatura", panel.degrees(panel.number(gpuTemp))]);
                        }
                        if (panel.number(gpuPower) > 0) {
                            lines.push(["Potencia", panel.number(gpuPower).toFixed(1) + " W"]);
                        }
                        if (panel.number(vramTotal) > 0) {
                            lines.push(["Memoria de vídeo", panel.bytes(panel.number(vramUsed)) + " de " + panel.bytes(panel.number(vramTotal))]);
                        }
                        return lines;
                    }
                }
            }
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            Layout.fillWidth: false
            spacing: 6

            Button {
                icon: "utilities-system-monitor-symbolic"
                tip: "Monitor del sistema"
                onClicked: panel.launch("plasma-systemmonitor")
            }
            Button {
                icon: "documentinfo-symbolic"
                tip: "Información del equipo"
                onClicked: panel.launch("kinfocenter")
            }
            Button {
                checked: root.pinned
                icon: "window-pin-symbolic"
                tip: root.pinned ? "No mantener abierto" : "Mantener abierto"
                onClicked: root.pinned = !root.pinned
            }
        }
    }
}
