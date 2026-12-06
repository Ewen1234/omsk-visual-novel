// Снимает скриншоты настоящего интерфейса игры (Main.qml + GameController) на aarch64.
#include "GameController.h"
#include <QGuiApplication>
#include <QQmlContext>
#include <QQmlEngine>
#include <QQmlExpression>
#include <QQuickItem>
#include <QQuickView>
#include <QTimer>
#include <QEventLoop>
#include <QImage>
#include <cstdio>

static void wait(int ms)
{
    QEventLoop loop;
    QTimer::singleShot(ms, &loop, &QEventLoop::quit);
    loop.exec();
}

static void js(QQuickView &view, const QString &code)
{
    QQmlExpression e(view.rootContext(), view.rootObject(), code);
    e.evaluate();
    if (e.hasError())
        std::printf("JS error: %s\n", qPrintable(e.error().toString()));
}

static void shot(QQuickView &view, const QString &dir, const QString &name, int settleMs = 1500)
{
    wait(settleMs);
    QImage img = view.grabWindow();
    const bool ok = img.save(dir + QLatin1Char('/') + name + QStringLiteral(".png"));
    std::printf("%s %s %dx%d\n", ok ? "saved" : "FAILED", qPrintable(name), img.width(), img.height());
}

static void goTo(GameController &g, const QString &id)
{
    for (int i = 0; i < 300 && g.nodeId() != id; ++i) {
        if (!g.choices().isEmpty()) g.choose(0); else g.advance();
    }
}

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    QCoreApplication::setOrganizationName(QStringLiteral("ru.example.shots"));
    QCoreApplication::setApplicationName(QStringLiteral("OmskVNShots"));
    const QString root = QString::fromLocal8Bit(argv[1]);
    const QString out = QString::fromLocal8Bit(argv[2]);

    GameController game;
    game.finishGame();
    game.setAssetsRoot(root + QStringLiteral("/assets"));
    game.loadStory(root + QStringLiteral("/data/story.json"));

    QQuickView view;
    view.rootContext()->setContextProperty(QStringLiteral("game"), &game);
    view.setResizeMode(QQuickView::SizeRootObjectToView);
    view.resize(540, 960);
    view.setSource(QUrl::fromLocalFile(root + QStringLiteral("/qml/Main.qml")));
    for (const QQmlError &e : view.errors())
        std::printf("QML error: %s\n", qPrintable(e.toString()));
    view.show();

    shot(view, out, QStringLiteral("01_menu"), 4000);

    game.newGame(QStringLiteral("Андрей"));
    js(view, QStringLiteral("pageStack.push('file://") + root + QStringLiteral("/qml/DialogueScreen.qml')"));
    shot(view, out, QStringLiteral("02_prologue_title"), 4000);
    js(view, QStringLiteral("pageStack.currentPage.showingLocation = false"));
    shot(view, out, QStringLiteral("03_prologue_station"), 4000);

    goTo(game, QStringLiteral("p06"));
    shot(view, out, QStringLiteral("04_note"), 9000);
    goTo(game, QStringLiteral("p07"));
    shot(view, out, QStringLiteral("05_choice"), 4000);

    goTo(game, QStringLiteral("l01"));
    shot(view, out, QStringLiteral("06_location_lubinsky"), 4500);
    js(view, QStringLiteral("pageStack.currentPage.showingLocation = false"));
    goTo(game, QStringLiteral("l06"));
    shot(view, out, QStringLiteral("07_anya"), 8000);
    goTo(game, QStringLiteral("lh01"));
    js(view, QStringLiteral("pageStack.currentPage.revealed = 1000; pageStack.currentPage.showingCard = true"));
    shot(view, out, QStringLiteral("08_fact_card"), 2000);
    js(view, QStringLiteral("pageStack.currentPage.showingCard = false"));

    goTo(game, QStringLiteral("i01"));
    js(view, QStringLiteral("pageStack.currentPage.showingLocation = false"));
    goTo(game, QStringLiteral("i11"));
    shot(view, out, QStringLiteral("09_mikhail_choice"), 9000);
    goTo(game, QStringLiteral("i17"));
    shot(view, out, QStringLiteral("10_final_note_evening"), 9000);
    goTo(game, QStringLiteral("end"));
    shot(view, out, QStringLiteral("11_caption"), 5000);

    js(view, QStringLiteral("pageStack.currentPage.goToEnding()"));
    shot(view, out, QStringLiteral("12_credits"), 6000);

    view.resize(960, 540);
    js(view, QStringLiteral("pageStack.replaceAbove(null, 'file://") + root + QStringLiteral("/qml/MainMenu.qml')"));
    shot(view, out, QStringLiteral("13_landscape_menu"), 3000);

    game.newGame(QStringLiteral("Андрей"));
    goTo(game, QStringLiteral("i04"));
    js(view, QStringLiteral("pageStack.push('file://") + root + QStringLiteral("/qml/DialogueScreen.qml')"));
    wait(2500);
    js(view, QStringLiteral("pageStack.currentPage.showingLocation = false"));
    shot(view, out, QStringLiteral("14_landscape_dialogue"), 8000);

    view.resize(540, 960);
    js(view, QStringLiteral("pageStack.replaceAbove(null, 'file://") + root + QStringLiteral("/qml/MainMenu.qml')"));
    wait(2000);
    js(view, QStringLiteral("pageStack.push('file://") + root + QStringLiteral("/qml/NameDialog.qml')"));
    shot(view, out, QStringLiteral("15_name_dialog"), 4000);
    return 0;
}
