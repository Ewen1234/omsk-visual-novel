import QtQuick 2.6
import Sailfish.Silica 1.0

// Изображение с безопасной заглушкой: если файла нет или он не читается,
// показывается градиент с подписью, а не пустое место и не падение.
Item {
    id: root

    property url source
    property string placeholderText
    property int fillMode: Image.PreserveAspectCrop
    property bool showPlaceholder: true
    property color placeholderTop: "#2b3a55"
    property color placeholderBottom: "#121826"

    readonly property bool failed: source.toString() === "" || image.status === Image.Error
    // Готово к показу: картинка загружена либо точно не загрузится (тогда видна заглушка).
    readonly property bool ready: failed || image.status === Image.Ready

    Image {
        id: image
        anchors.fill: parent
        source: root.source
        fillMode: root.fillMode
        asynchronous: true
        smooth: true
        // Ограничиваем декодируемый размер высотой элемента — экономия памяти на телефоне.
        sourceSize.height: root.height > 0 ? Math.min(Math.ceil(root.height), 2048) : 0
        visible: !root.failed
        onStatusChanged: {
            if (status === Image.Error)
                console.warn("Image failed to load:", root.source)
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: root.failed && root.showPlaceholder
        gradient: Gradient {
            GradientStop { position: 0.0; color: root.placeholderTop }
            GradientStop { position: 1.0; color: root.placeholderBottom }
        }

        Label {
            anchors.centerIn: parent
            width: parent.width - 2 * Theme.horizontalPageMargin
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            color: "#80ffffff"
            font.pixelSize: Theme.fontSizeSmall
            text: root.placeholderText
        }
    }
}
