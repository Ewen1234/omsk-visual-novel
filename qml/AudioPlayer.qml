import QtQuick 2.6
import QtMultimedia 5.6

// Музыка и звуковые эффекты. Пустой адрес (файл отсутствует) — просто тишина.
Item {
    readonly property bool appActive: Qt.application.state === Qt.ApplicationActive

    Audio {
        id: music
        source: game.music
        loops: Audio.Infinite
        volume: game.musicVolume
        muted: !appWindow.inGame || !appActive
        onSourceChanged: {
            if (source.toString() !== "")
                play()
            else
                stop()
        }
        onError: console.warn("Music error:", errorString)
    }

    SoundEffect {
        id: effect
        volume: game.sfxVolume
        muted: !appActive
    }

    Connections {
        target: game
        onNodeChanged: {
            if (game.sfx.toString() !== "") {
                effect.source = game.sfx
                effect.play()
            }
        }
    }
}
