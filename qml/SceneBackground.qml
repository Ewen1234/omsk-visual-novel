import QtQuick 2.6
import Sailfish.Silica 1.0

// Фон сцены: плавная смена кадров (новый фон проявляется поверх старого
// с лёгким «наездом» камеры) и затемнение сверху и снизу для читаемости текста.
Item {
    id: root

    property url source
    property string placeholderText
    // Насколько темнить низ кадра (под панелью диалога).
    property real bottomShade: 0.75

    clip: true

    property bool _pending: false

    function _show() {
        back.source = front.source
        front.opacity = 0
        front.scale = 1.06
        front.source = root.source
        _pending = true
        _tryStart()
    }

    function _tryStart() {
        if (_pending && front.ready) {
            _pending = false
            reveal.restart()
        }
    }

    onSourceChanged: _show()
    Component.onCompleted: {
        front.source = root.source
        front.opacity = 1
        front.scale = 1
    }

    // Предыдущий кадр остаётся под новым, пока тот проявляется.
    AssetImage {
        id: back
        anchors.fill: parent
        showPlaceholder: false
    }

    AssetImage {
        id: front
        anchors.fill: parent
        placeholderText: root.placeholderText
        onReadyChanged: root._tryStart()
    }

    ParallelAnimation {
        id: reveal
        NumberAnimation { target: front; property: "opacity"; to: 1; duration: 700; easing.type: Easing.InOutQuad }
        NumberAnimation { target: front; property: "scale"; to: 1; duration: 1800; easing.type: Easing.OutCubic }
        onStopped: back.source = ""
    }

    // Затемнение сверху — под системной строкой и шторкой.
    Rectangle {
        anchors { left: parent.left; right: parent.right; top: parent.top }
        height: parent.height * 0.22
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#99000000" }
            GradientStop { position: 1.0; color: "#00000000" }
        }
    }

    // Затемнение снизу — под панелью диалога.
    Rectangle {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: parent.height * 0.5
        opacity: root.bottomShade
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#00000000" }
            GradientStop { position: 0.55; color: "#99000000" }
            GradientStop { position: 1.0; color: "#ff000000" }
        }
    }
}
