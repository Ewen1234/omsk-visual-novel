import QtQuick 2.6
import Sailfish.Silica 1.0

ApplicationWindow {
    id: appWindow

    // true, пока игрок на экране игры или титров; в меню музыка приглушается.
    property bool inGame: false
    readonly property bool audioAvailable: audioLoader.status === Loader.Ready

    initialPage: Component { MainMenu {} }
    // Фоны игры уходят под системную строку состояния — без чёрной полосы сверху.
    displayMode: ApplicationDisplayMode.FillScreen
    cover: (typeof desktopPreview !== "undefined" && desktopPreview) ? null : Qt.resolvedUrl("CoverPage.qml")

    // Основная ориентация — вертикальная; горизонтальная поддерживается адаптивной вёрсткой.
    // Страницы берут это значение через appWindow.allowedOrientations.
    allowedOrientations: Orientation.Portrait | Orientation.Landscape | Orientation.LandscapeInverted

    // Звук вынесен в отдельный компонент: если модуль QtMultimedia недоступен,
    // Loader просто перейдёт в состояние Error, а игра продолжит работу без звука.
    Loader {
        id: audioLoader
        source: Qt.resolvedUrl("AudioPlayer.qml")
        onStatusChanged: {
            if (status === Loader.Error)
                console.warn("Audio disabled: QtMultimedia is not available")
        }
    }
}
