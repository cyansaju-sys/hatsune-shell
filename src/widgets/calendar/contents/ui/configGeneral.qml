import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    // Plasma enlaza cada cfg_ con su entrada de config/main.xml
    property alias cfg_timeFormat: format.currentIndex
    property alias cfg_showSeconds: seconds.checked

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: format
            Kirigami.FormData.label: "Formato de hora:"
            // El orden es el valor que se guarda en timeFormat
            model: ["Según el sistema", "24 horas (17:30)", "12 horas con AM/PM (5:30 PM)", "12 horas sin AM/PM (5:30)"]
        }

        QQC2.CheckBox {
            id: seconds
            Kirigami.FormData.label: "Segundos:"
            text: "Mostrar en el panel"
        }
    }
}
