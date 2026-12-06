import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: page
    allowedOrientations: appWindow.allowedOrientations

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: column.height

        Column {
            id: column
            width: parent.width
            spacing: Theme.paddingLarge

            PageHeader { title: "Настройки" }

            Label {
                visible: !appWindow.audioAvailable
                x: Theme.horizontalPageMargin
                width: parent.width - 2 * x
                wrapMode: Text.Wrap
                color: Theme.secondaryHighlightColor
                font.pixelSize: Theme.fontSizeSmall
                text: "Звук недоступен на этом устройстве: модуль QtMultimedia не загружен. Игра работает без звука."
            }

            Slider {
                width: parent.width
                label: "Громкость музыки"
                minimumValue: 0
                maximumValue: 100
                stepSize: 5
                value: Math.round(game.musicVolume * 100)
                valueText: Math.round(value) + " %"
                onDownChanged: if (!down) game.musicVolume = value / 100
            }

            Slider {
                width: parent.width
                label: "Громкость звуков"
                minimumValue: 0
                maximumValue: 100
                stepSize: 5
                value: Math.round(game.sfxVolume * 100)
                valueText: Math.round(value) + " %"
                onDownChanged: if (!down) game.sfxVolume = value / 100
            }
        }
    }
}
