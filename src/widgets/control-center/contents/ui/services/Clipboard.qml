import org.kde.plasma.private.clipboard as Klipper

// Mantener un modelo vivo arranca Klipper dentro de plasmashell: así se guarda lo copiado
// aunque no esté la bandeja del sistema
Klipper.HistoryModel {}
