import QtQuick 2.6
import Sailfish.Silica 1.0

// Основной экран игры: фон, персонаж, панель диалога, выборы,
// заставки локаций и справочные карточки. Состояние берётся из game.
Page {
    id: page

    allowedOrientations: appWindow.allowedOrientations
    backNavigation: false

    property bool skipMode: false
    property bool showingLocation: false
    property bool showingCard: false
    property int revealed: 0
    property bool leaving: false

    readonly property bool hasChoices: game.choices.length > 0
    readonly property bool textComplete: revealed >= game.text.length
    readonly property bool isCaption: game.style === "caption"
    readonly property bool isNote: game.style === "note"
    // Раскладка по фактической форме страницы, а не по ориентации устройства.
    readonly property bool wide: width > height
    readonly property real panelWidth: wide
                                       ? Math.min(width * 0.72, Theme.itemSizeHuge * 8)
                                       : width - 2 * Theme.paddingLarge

    function startNode() {
        revealed = 0
        showingCard = false
        // Читаем game напрямую: привязки страницы могут обновиться позже этого обработчика.
        if (skipMode && (!game.alreadyRead || game.choices.length > 0 || game.isEnd))
            skipMode = false
        if (skipMode)
            revealed = game.text.length
    }

    function goToEnding() {
        if (leaving)
            return
        leaving = true
        pageStack.replace(Qt.resolvedUrl("EndingScreen.qml"))
    }

    function handleTap() {
        if (showingLocation) {
            showingLocation = false
        } else if (showingCard) {
            showingCard = false
        } else if (!textComplete) {
            revealed = game.text.length
        } else if (game.isEnd) {
            goToEnding()
        } else if (!hasChoices) {
            game.advance()
        }
    }

    function showToast(message) {
        toastLabel.text = message
        toast.opacity = 1
        toastTimer.restart()
    }

    Component.onCompleted: {
        appWindow.inGame = true
        showingLocation = game.locationTitle !== ""
        startNode()
    }

    Connections {
        target: game
        onLocationChanged: page.showingLocation = game.locationTitle !== ""
        onNodeChanged: page.startNode()
        onRuntimeError: {
            page.showToast("Ошибка сценария: " + message)
            returnTimer.start()
        }
    }

    // --- Сцена -------------------------------------------------------------

    SceneBackground {
        id: background
        anchors.fill: parent
        source: game.background
        placeholderText: game.backgroundLabel
        bottomShade: page.isCaption ? 0 : 0.8
    }

    AssetImage {
        id: character
        width: Math.min(parent.width * (page.wide ? 0.4 : 0.85), parent.height * 0.5)
        height: parent.height * (page.wide ? 0.85 : 0.62)
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: page.wide ? -parent.width * 0.3 : 0
        anchors.bottom: parent.bottom
        anchors.bottomMargin: page.wide ? 0 : panel.height * 0.35
        fillMode: Image.PreserveAspectFit
        source: game.character
        showPlaceholder: false
        opacity: game.character.toString() !== "" && !page.isCaption ? 1 : 0
        Behavior on opacity { FadeAnimation { duration: 350 } }
        // Новый персонаж выходит на сцену: лёгкий подъём снизу.
        transform: Translate { id: characterShift }
        onSourceChanged: if (source.toString() !== "") enter.restart()
        NumberAnimation {
            id: enter
            target: characterShift; property: "y"
            from: Theme.paddingLarge * 2; to: 0
            duration: 500; easing.type: Easing.OutCubic
        }
    }

    // Финальная надпись: сцена уходит в темноту.
    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: page.isCaption ? 0.72 : 0
        Behavior on opacity { FadeAnimation { duration: 900 } }
    }

    // Притемнение сцены, пока игрок выбирает ответ.
    Rectangle {
        anchors.fill: parent
        color: "black"
        opacity: choicePanel.visible ? 0.35 : 0
        Behavior on opacity { FadeAnimation { duration: 300 } }
    }

    SilicaFlickable {
        id: flick
        anchors.fill: parent
        contentHeight: height

        PullDownMenu {
            MenuItem {
                text: "Главное меню"
                onClicked: {
                    game.saveNow()
                    pageStack.pop()
                }
            }
            MenuItem {
                text: "Настройки"
                onClicked: pageStack.push(Qt.resolvedUrl("SettingsPage.qml"))
            }
            MenuItem {
                text: "Сохранить"
                enabled: !game.isEnd
                onClicked: page.showToast(game.saveNow() ? "Игра сохранена" : "Не удалось сохранить")
            }
        }

        MouseArea {
            anchors.fill: parent
            onClicked: page.handleTap()
        }

        // --- Финальная надпись ---------------------------------------------
        Column {
            visible: page.isCaption
            anchors.centerIn: parent
            width: parent.width - 4 * Theme.horizontalPageMargin
            spacing: Theme.paddingLarge * 2

            Ornament {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(parent.width * 0.6, Theme.itemSizeHuge * 3)
            }

            Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                font.pixelSize: Theme.fontSizeExtraLarge
                font.family: Theme.fontFamilyHeading
                lineHeight: 1.15
                color: "#f6e9c8"
                text: game.text.substring(0, page.revealed)
            }

            Ornament {
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(parent.width * 0.6, Theme.itemSizeHuge * 3)
                opacity: page.textComplete ? 1 : 0
                Behavior on opacity { FadeAnimation { duration: 800 } }
            }
        }

        // --- Выборы --------------------------------------------------------
        ChoicePanel {
            id: choicePanel
            visible: page.hasChoices && page.textComplete && !page.showingLocation
            width: page.panelWidth
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: panel.top
            anchors.bottomMargin: panel.hasSpeaker ? Theme.itemSizeExtraSmall : Theme.paddingLarge * 1.5
            model: game.choices
            onChosen: game.choose(index)
        }

        // --- Панель диалога ------------------------------------------------
        Item {
            id: panel
            readonly property bool hasSpeaker: !page.isNote && game.speaker !== ""
            readonly property color accent: game.speakerColor !== "" ? game.speakerColor : "#d9bf86"
            visible: opacity > 0
            opacity: !page.isCaption && !page.showingLocation ? 1 : 0
            Behavior on opacity { FadeAnimation { duration: 300 } }
            width: page.panelWidth
            height: Math.max(panelColumn.height + 2 * Theme.paddingLarge, page.height * (page.wide ? 0.34 : 0.26))
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.horizontalCenterOffset: page.wide ? page.width * 0.12 : 0
            anchors.bottom: parent.bottom
            anchors.bottomMargin: Theme.paddingLarge

            // Тёмное «стекло» для реплик и рассказчика.
            Rectangle {
                anchors.fill: parent
                visible: !page.isNote
                radius: Theme.paddingMedium
                border.width: 2
                border.color: "#66d9bf86"
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#f01a2438" }
                    GradientStop { position: 1.0; color: "#f80b101b" }
                }
                // Тонкая цветная полоса сверху — цвет говорящего.
                Rectangle {
                    anchors { left: parent.left; right: parent.right; top: parent.top }
                    anchors.leftMargin: parent.radius
                    anchors.rightMargin: parent.radius
                    height: 3
                    color: panel.hasSpeaker ? panel.accent : "#80d9bf86"
                }
            }

            // Записка: лист бумаги с полями и полоской скотча.
            Rectangle {
                anchors.fill: parent
                visible: page.isNote
                radius: Theme.paddingSmall
                border.width: 1
                border.color: "#b39b6a"
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#fbf3df" }
                    GradientStop { position: 1.0; color: "#ecdcb6" }
                }
                Rectangle {
                    x: Theme.paddingLarge * 0.6
                    y: 0
                    width: 2
                    height: parent.height
                    color: "#55c0504a"
                }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: -height / 2
                    width: Theme.itemSizeLarge * 1.4
                    height: Theme.paddingLarge * 1.3
                    rotation: -3
                    color: "#a8e9dfc2"
                    border.width: 1
                    border.color: "#40a08a5a"
                }
            }

            // Табличка с именем говорящего над панелью.
            Rectangle {
                visible: panel.hasSpeaker
                anchors.left: parent.left
                anchors.leftMargin: Theme.paddingLarge
                anchors.bottom: parent.top
                anchors.bottomMargin: -Theme.paddingSmall
                width: speakerLabel.implicitWidth + 2 * Theme.paddingLarge
                height: speakerLabel.implicitHeight + Theme.paddingMedium * 1.5
                radius: Theme.paddingSmall
                color: "#f80b101b"
                border.width: 2
                border.color: panel.accent
                Label {
                    id: speakerLabel
                    anchors.centerIn: parent
                    font.pixelSize: Theme.fontSizeMedium
                    font.bold: true
                    font.letterSpacing: 1
                    color: panel.accent
                    text: game.speaker
                }
            }

            Column {
                id: panelColumn
                x: page.isNote ? Theme.paddingLarge * 1.4 : Theme.paddingLarge
                y: panel.hasSpeaker ? Theme.paddingLarge * 1.4 : Theme.paddingLarge
                width: parent.width - x - Theme.paddingLarge
                spacing: Theme.paddingSmall

                Label {
                    visible: page.isNote
                    width: parent.width
                    font.pixelSize: Theme.fontSizeSmall
                    font.letterSpacing: 2
                    font.bold: true
                    color: "#8a6630"
                    text: "ЗАПИСКА ДЕДУШКИ"
                }

                Label {
                    width: parent.width
                    wrapMode: Text.Wrap
                    font.pixelSize: Theme.fontSizeMedium
                    font.italic: page.isNote || game.style === "narration"
                    lineHeight: 1.1
                    color: page.isNote ? "#2d2416" : (game.style === "narration" ? "#ece2cc" : "white")
                    text: game.text.substring(0, page.revealed)
                }

                Item {
                    width: parent.width
                    height: Theme.itemSizeExtraSmall

                    BackgroundItem {
                        id: cardButton
                        visible: game.cardTitle !== "" && page.textComplete
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: cardLabel.width + 2 * Theme.paddingMedium
                        height: parent.height
                        onClicked: page.showingCard = true
                        Label {
                            id: cardLabel
                            anchors.centerIn: parent
                            font.pixelSize: Theme.fontSizeSmall
                            color: page.isNote ? "#5a4320" : "#e0c88a"
                            text: "ⓘ Справка"
                        }
                    }

                    BackgroundItem {
                        anchors.right: continueMark.left
                        anchors.verticalCenter: parent.verticalCenter
                        width: skipLabel.width + 2 * Theme.paddingMedium
                        height: parent.height
                        onClicked: {
                            page.skipMode = !page.skipMode
                            if (page.skipMode && !page.hasChoices && game.alreadyRead)
                                page.revealed = game.text.length
                        }
                        Label {
                            id: skipLabel
                            anchors.centerIn: parent
                            font.pixelSize: Theme.fontSizeSmall
                            color: page.skipMode ? "#e0c88a"
                                                 : (page.isNote ? "#7a6a50" : Theme.secondaryColor)
                            text: page.skipMode ? "▶▶ Пропуск" : "▷▷ Пропуск"
                        }
                    }

                    Label {
                        id: continueMark
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: Theme.itemSizeExtraSmall
                        horizontalAlignment: Text.AlignHCenter
                        color: page.isNote ? "#5a4320" : "#e0c88a"
                        text: "▼"
                        opacity: page.textComplete && !page.hasChoices ? blink.value : 0
                        QtObject { id: blink; property real value: 1 }
                        SequentialAnimation {
                            running: page.textComplete && !page.hasChoices && Qt.application.state === Qt.ApplicationActive
                            loops: Animation.Infinite
                            NumberAnimation { target: blink; property: "value"; to: 0.25; duration: 600 }
                            NumberAnimation { target: blink; property: "value"; to: 1; duration: 600 }
                        }
                    }
                }
            }
        }
    }

    // --- Заставка локации ----------------------------------------------------
    LocationScreen {
        anchors.fill: parent
        shown: page.showingLocation
        title: game.locationTitle
        subtitle: game.locationSubtitle
        playable: game.locationIsPlayable
        onDismissed: page.showingLocation = false
    }

    // --- Справочная карточка -------------------------------------------------
    FactCard {
        anchors.fill: parent
        shown: page.showingCard
        title: game.cardTitle
        body: game.cardText
        sourceText: game.cardSource
        onClosed: page.showingCard = false
    }

    // --- Уведомление -----------------------------------------------------------
    Rectangle {
        id: toast
        anchors.horizontalCenter: parent.horizontalCenter
        y: Theme.paddingLarge * 3 + Theme.statusbarHeight
        width: Math.min(parent.width - 2 * Theme.horizontalPageMargin, toastLabel.implicitWidth + 2 * Theme.paddingLarge)
        height: toastLabel.height + 2 * Theme.paddingMedium
        radius: Theme.paddingSmall
        color: "#ee000000"
        opacity: 0
        visible: opacity > 0
        Behavior on opacity { FadeAnimation {} }
        Label {
            id: toastLabel
            anchors.centerIn: parent
            width: parent.width - 2 * Theme.paddingLarge
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            color: "white"
        }
    }

    // --- Таймеры -------------------------------------------------------------

    // Эффект печатной машинки (лёгкий: только меняется длина строки).
    Timer {
        interval: 24
        repeat: true
        running: !page.textComplete && !page.showingLocation
        onTriggered: page.revealed = Math.min(game.text.length, page.revealed + 2)
    }

    // Пропуск уже прочитанного: останавливается на новом тексте и на выборах.
    Timer {
        interval: 140
        repeat: true
        running: page.skipMode && !page.showingCard
        onTriggered: {
            if (page.showingLocation) {
                page.showingLocation = false
            } else if (game.isEnd || page.hasChoices || !game.alreadyRead) {
                page.skipMode = false
            } else {
                game.advance()
            }
        }
    }

    Timer { id: toastTimer; interval: 2200; onTriggered: toast.opacity = 0 }
    Timer { id: returnTimer; interval: 2500; onTriggered: pageStack.pop() }
}
