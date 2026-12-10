import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.plasma5support as P5Support
import org.kde.plasma.private.systemtray as SystemTray

// Apps en segundo plano (Telegram, Spotify, Discord…). Plasma no deja usar las funciones de
// la bandeja desde otro widget, así que se habla con cada app por D-Bus (con busctl):
// org.kde.StatusNotifierItem para activarla y com.canonical.dbusmenu para su menú.
RowLayout {
    id: apps

    spacing: Kirigami.Units.smallSpacing

    // Los nombres los registra cada app: solo se usan en un comando si son D-Bus válidos
    function target(source) {
        const match = String(source).match(/^([A-Za-z0-9_.:-]+)(\/[A-Za-z0-9_\/]+)$/);
        return match ? { service: match[1], path: match[2] } : null;
    }

    function exec(command, callback) {
        const unique = command + " # " + Date.now();
        shell.callbacks[unique] = callback;
        shell.connectSource(unique);
    }

    P5Support.DataSource {
        id: shell
        property var callbacks: ({})
        engine: "executable"
        onNewData: (source, data) => {
            const callback = callbacks[source];
            delete callbacks[source];
            disconnectSource(source);
            if (callback) {
                callback(data["exit code"], data.stdout);
            }
        }
    }

    function call(item, method, args) {
        return "busctl --user call " + item.service + " " + item.path + " org.kde.StatusNotifierItem " + method + " " + args;
    }

    // Clic izquierdo: activar; si la app solo ofrece menú, mostrarlo
    function activate(source, isMenu, anchor) {
        const item = target(source);
        if (!item) {
            return;
        }
        if (isMenu) {
            showMenu(source, anchor);
            return;
        }
        exec(call(item, "Activate", "ii 0 0"), code => {
            if (code !== 0) {
                showMenu(source, anchor);
            }
        });
    }

    function showMenu(source, anchor) {
        const item = target(source);
        if (!item) {
            return;
        }
        const property = "busctl --user --json=short get-property " + item.service + " " + item.path
            + " org.kde.StatusNotifierItem Menu";
        exec(property, (code, out) => {
            let menuPath = "";
            try {
                menuPath = JSON.parse(out).data;
            } catch (error) {
            }
            if (code !== 0 || !/^\/[A-Za-z0-9_\/]+$/.test(menuPath) || menuPath === "/NO_DBUSMENU") {
                // Sin menú exportado: que lo pinte la propia app
                exec(call(item, "ContextMenu", "ii 0 0"));
                return;
            }
            const base = "busctl --user --json=short call " + item.service + " " + menuPath + " com.canonical.dbusmenu ";
            exec(base + "AboutToShow i 0 >/dev/null 2>&1; " + base + "GetLayout iias 0 -- -1 0", (status, layout) => {
                if (status !== 0) {
                    return;
                }
                const children = JSON.parse(layout).data[1][2];
                if (menu.current) {
                    menu.current.destroy();
                }
                menu.current = menuComponent.createObject(apps, { visualParent: anchor });
                fill(menu.current, children, item, menuPath);
                menu.current.openRelative();
            });
        });
    }

    // Cada hijo llega como { data: [id, propiedades, hijos] }
    function fill(parentMenu, children, item, menuPath) {
        for (const child of children) {
            const [id, props, nested] = child.data;
            const value = (name, fallback) => props[name] ? props[name].data : fallback;
            if (!value("visible", true)) {
                continue;
            }
            const entry = entryComponent.createObject(parentMenu, {
                separator: value("type", "") === "separator",
                text: String(value("label", "")).replace(/_(?!_)/g, ""),
                icon: value("icon-name", ""),
                enabled: value("enabled", true),
                checkable: value("toggle-type", "") !== "",
                checked: value("toggle-state", 0) === 1
            });
            parentMenu.addMenuItem(entry);
            if (nested.length > 0) {
                const submenu = menuComponent.createObject(entry, { visualParent: entry.action });
                fill(submenu, nested, item, menuPath);
            } else {
                entry.clicked.connect(() => exec("busctl --user call " + item.service + " " + menuPath
                    + " com.canonical.dbusmenu Event isvu " + Math.trunc(Number(id)) + " clicked s '' 0"));
            }
        }
    }

    QtObject {
        id: menu
        property var current: null
    }
    Component {
        id: menuComponent
        PlasmaExtras.Menu {
            placement: PlasmaExtras.Menu.BottomPosedLeftAlignedPopup
        }
    }
    Component {
        id: entryComponent
        PlasmaExtras.MenuItem {}
    }

    Repeater {
        model: SystemTray.StatusNotifierModel {}

        delegate: PlasmaCore.ToolTipArea {
            id: app

            required property var model

            // Se muestran todas, también las "pasivas" (Spotify se declara así)
            visible: (model.itemId ?? "") !== ""
            Layout.preferredWidth: Kirigami.Units.iconSizes.smallMedium
            Layout.fillHeight: true
            mainText: model.ToolTipTitle || model.Title || model.itemId || ""

            Kirigami.Icon {
                anchors.centerIn: parent
                width: Kirigami.Units.iconSizes.small
                height: width
                source: (app.model.Status === PlasmaCore.Types.NeedsAttentionStatus && app.model.AttentionIcon) || app.model.Icon || app.model.IconName
                opacity: area.containsMouse ? 0.75 : 1
            }
            MouseArea {
                id: area
                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                onClicked: mouse => {
                    if (mouse.button === Qt.RightButton) {
                        apps.showMenu(app.model.DataEngineSource, app);
                    } else if (mouse.button === Qt.MiddleButton) {
                        const item = apps.target(app.model.DataEngineSource);
                        if (item) {
                            apps.exec(apps.call(item, "SecondaryActivate", "ii 0 0"));
                        }
                    } else {
                        apps.activate(app.model.DataEngineSource, app.model.ItemIsMenu === true, app);
                    }
                }
            }
        }
    }
}
