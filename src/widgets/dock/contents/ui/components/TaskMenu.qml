import QtQuick
import org.kde.plasma.extras as PlasmaExtras

// Menú de clic derecho. Se arma cada vez que se abre, según la app, sus ventanas y si reproduce
// algo. Es una ventana aparte, así que el panel no lo recorta.
QtObject {
    id: builder

    required property var tasks
    required property var desktops
    required property var players

    property var menu: null

    property Component menuComponent: PlasmaExtras.Menu {
        placement: PlasmaExtras.Menu.TopPosedLeftAlignedPopup
    }
    property Component itemComponent: PlasmaExtras.MenuItem {}

    function add(target, text, icon, run, extra) {
        const item = itemComponent.createObject(target);
        item.text = text;
        item.icon = icon;
        // En este orden: "checked" solo vale cuando ya es "checkable"
        for (const key of ["section", "separator", "enabled", "checkable", "checked"]) {
            if (extra?.[key] !== undefined) {
                item[key] = extra[key] === true;
            }
        }
        if (run) {
            item.clicked.connect(run);
        }
        target.addMenuItem(item);
        return item;
    }

    // Comprueba que un reproductor de MPRIS sea usable antes de leer sus propiedades.
    // Algunos reproductores envían metadatos malformados por D-Bus y libkmpris puede
    // devolver un QObject inválido, lo que derriba plasmashell al acceder a track,
    // canControl, etc.
    function esReproductorValido(player) {
        if (!player) {
            return false;
        }
        try {
            return (player.track ?? "") !== "";
        } catch (e) {
            return false;
        }
    }

    function separator() {
        add(menu, "", "", null, { separator: true });
    }

    function toggle(text, icon, checked, run) {
        add(menu, text, icon, run, { checkable: true, checked: checked });
    }

    function build(row, task) {
        menu?.destroy();
        menu = menuComponent.createObject(builder);

        // Índice persistente: las filas pueden cambiar con el menú abierto
        const index = tasks.makePersistentModelIndex(row);
        const isGroup = task.IsGroupParent === true;
        const isWindow = task.IsWindow === true || isGroup;
        const launcher = task.LauncherUrlWithoutIcon;

        // Acceso defensivo a MPRIS: un reproductor corrupto no debe derribar el menú.
        let player = null;
        try {
            player = players.playerForLauncherUrl(launcher, task.AppPid ?? 0);
        } catch (e) {
            player = null;
        }
        if (esReproductorValido(player) && player.canControl) {
            try {
                if (player.track) {
                    add(menu, player.track, "", null, { section: true });
                }
                add(menu, "Anterior", "media-skip-backward", () => player.Previous(), { enabled: player.canGoPrevious });
                add(menu, "Reproducir o pausar", "media-playback-start", () => player.PlayPause());
                add(menu, "Siguiente", "media-skip-forward", () => player.Next(), { enabled: player.canGoNext });
                separator();
            } catch (e) {
                // Si algún control de este reproductor falla, se omite el resto de acciones de música
            }
        }

        if (isGroup) {
            add(menu, "Ventanas", "", null, { section: true });
            for (let i = 0; i < task.ChildCount; i++) {
                const child = tasks.makeModelIndex(row, i);
                const title = String(tasks.data(child, Qt.DisplayRole));
                const short = title.length > 45 ? title.slice(0, 44) + "…" : title;
                add(menu, short, task.decoration, () => tasks.requestActivate(tasks.makeModelIndex(row, i)));
            }
            separator();
        }

        add(menu, "Nueva ventana", "window-new", () => tasks.requestNewInstance(index));
        const pinned = tasks.launcherPosition(launcher) !== -1;
        add(menu, pinned ? "Desfijar del dock" : "Fijar al dock", pinned ? "window-unpin" : "window-pin",
            () => pinned ? tasks.requestRemoveLauncher(launcher) : tasks.requestAddLauncher(launcher));

        if (!isWindow) {
            return menu;
        }
        separator();

        if (task.IsMinimizable) {
            toggle("Minimizar", "window-minimize", task.IsMinimized, () => tasks.requestToggleMinimized(index));
        }
        if (task.IsMaximizable) {
            toggle("Maximizar", "window-maximize", task.IsMaximized, () => tasks.requestToggleMaximized(index));
        }
        if (!isGroup) {
            if (task.IsFullScreenable) {
                toggle("Pantalla completa", "view-fullscreen", task.IsFullScreen, () => tasks.requestToggleFullScreen(index));
            }
            toggle("Mantener encima", "window-keep-above", task.IsKeepAbove, () => tasks.requestToggleKeepAbove(index));
        }

        if (task.IsVirtualDesktopsChangeable && desktops.numberOfDesktops > 1) {
            const entry = add(menu, "Mover al escritorio", "virtual-desktops", null);
            const submenu = menuComponent.createObject(menu, { visualParent: entry.action });
            add(submenu, "Todos los escritorios", "", () => tasks.requestVirtualDesktops(index, []),
                { checkable: true, checked: task.IsOnAllVirtualDesktops });
            desktops.desktopIds.forEach((id, i) => {
                add(submenu, desktops.desktopNames[i], "", () => tasks.requestVirtualDesktops(index, [id]),
                    { checkable: true, checked: !task.IsOnAllVirtualDesktops && task.VirtualDesktops.indexOf(id) !== -1 });
            });
            add(submenu, "Escritorio nuevo", "list-add", () => tasks.requestNewVirtualDesktop(index));
        }

        if (task.IsClosable) {
            separator();
            add(menu, isGroup ? "Cerrar todas" : "Cerrar", "window-close", () => tasks.requestClose(index));
        }
        return menu;
    }

    function show(item, row, task) {
        build(row, task);
        menu.visualParent = item;
        menu.openRelative();
    }
}
