import QtQuick
import QtQuick.Layouts
import QtCore
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import "../components"

PC3.ScrollView {
    id: scroll

    contentWidth: availableWidth
    PC3.ScrollBar.horizontal.policy: PC3.ScrollBar.AlwaysOff

    ColumnLayout {
        width: scroll.availableWidth
        spacing: 6

        Loader {
            Layout.fillWidth: true
            source: "../sections/Media.qml"
        }

        Loader {
            Layout.fillWidth: true
            source: "../sections/Toggles.qml"
        }
        Loader {
            Layout.fillWidth: true
            source: "../sections/Sliders.qml"
        }

        Loader {
            Layout.fillWidth: true
            source: "../sections/Shortcuts.qml"
        }

        // Carpetas
        Card {
            GridLayout {
                columns: 2
                rowSpacing: 2

                Repeater {
                    model: [
                        { name: "Descargas", icon: "folder-download-symbolic", path: StandardPaths.writableLocation(StandardPaths.DownloadLocation) },
                        { name: "Documentos", icon: "folder-documents-symbolic", path: StandardPaths.writableLocation(StandardPaths.DocumentsLocation) },
                        { name: "Vídeos", icon: "folder-videos-symbolic", path: StandardPaths.writableLocation(StandardPaths.MoviesLocation) },
                        { name: "Imágenes", icon: "folder-pictures-symbolic", path: StandardPaths.writableLocation(StandardPaths.PicturesLocation) },
                        { name: "Proyectos", icon: "folder-script-symbolic", path: StandardPaths.writableLocation(StandardPaths.HomeLocation) + "/Proyectos" },
                        { name: "Inicio", icon: "user-home-symbolic", path: StandardPaths.writableLocation(StandardPaths.HomeLocation) }
                    ]
                    delegate: MouseArea {
                        id: folder
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        implicitHeight: 22
                        hoverEnabled: true
                        onClicked: root.openUrl(modelData.path)

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 4
                            
                            Kirigami.Icon {
                                Layout.preferredWidth: 16
                                Layout.preferredHeight: 16
                                source: folder.modelData.icon
                                isMask: true
                                color: root.accent
                            }
                            Label {
                                Layout.fillWidth: true
                                text: folder.modelData.name
                                color: folder.containsMouse ? root.accent : root.fg
                                font.bold: true
                            }
                        }
                    }
                }
            }
        }

        Loader {
            Layout.fillWidth: true
            source: "../sections/Stats.qml"
        }
    }
}
