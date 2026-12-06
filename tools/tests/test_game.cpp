// Прогон логики GameController на aarch64: все пути выборов, локации, сохранение/загрузка.
#include "GameController.h"
#include <QCoreApplication>
#include <QSet>
#include <QStandardPaths>
#include <cstdio>

static int fails = 0;
#define CHECK(cond, msg) do { if (!(cond)) { ++fails; std::printf("FAIL: %s\n", msg); } } while (0)

// Проходит игру, на i-й точке выбора берёт вариант picks[i] (или 0).
static bool playThrough(GameController &g, const QList<int> &picks, QSet<QString> &locs, QStringList &lines, int &choicePoints)
{
    g.newGame(QStringLiteral("Тест"));
    choicePoints = 0;
    for (int step = 0; step < 500; ++step) {
        locs.insert(g.locationKey());
        lines << g.nodeId();
        if (g.text().contains(QStringLiteral("{name}"))) { ++fails; std::printf("FAIL: unsubstituted name at %s\n", qPrintable(g.nodeId())); }
        if (g.isEnd()) return true;
        if (!g.choices().isEmpty()) {
            int pick = choicePoints < picks.size() ? picks.at(choicePoints) : 0;
            ++choicePoints;
            g.choose(pick);
        } else {
            g.advance();
        }
    }
    return false;
}

int main(int argc, char **argv)
{
    QCoreApplication app(argc, argv);
    QCoreApplication::setOrganizationName(QStringLiteral("ru.example.test"));
    QCoreApplication::setApplicationName(QStringLiteral("OmskVNTest"));
    QStandardPaths::setTestModeEnabled(true);
    const QString root = QString::fromLocal8Bit(argv[1]);

    GameController g;
    g.finishGame();
    g.setAssetsRoot(root + QStringLiteral("/assets"));
    CHECK(g.loadStory(root + QStringLiteral("/data/story.json")), "story loads");
    CHECK(!g.hasSave(), "no save at start");

    int paths = 0;
    QSet<QString> allLocs;
    QSet<QString> endingLines;
    for (int a = 0; a < 2; ++a)
        for (int b = 0; b < 2; ++b)
            for (int c = 0; c < 3; ++c) {
                QSet<QString> locs; QStringList lines; int cp = 0;
                bool ok = playThrough(g, QList<int>() << a << b << c, locs, lines, cp);
                CHECK(ok, "path reaches end");
                CHECK(cp == 3, "three choice points");
                allLocs += locs;
                endingLines.insert(lines.filter(QRegExp(QStringLiteral("^i1[28]"))).join(QLatin1Char(',')));
                ++paths;
            }
    std::printf("paths played: %d, distinct Mikhail/finale variants: %d\n", paths, endingLines.size());
    CHECK(endingLines.size() == 3, "3 different ending variants");
    allLocs.remove(QString());
    std::printf("locations seen: %s\n", qPrintable(QStringList(allLocs.toList()).join(QStringLiteral(", "))));
    CHECK(allLocs.contains(QStringLiteral("lubinsky")) && allLocs.contains(QStringLiteral("irtysh")), "both locations");

    // Сохранение и загрузка в середине игры (после выбора на Любинском, Аня на сцене).
    g.newGame(QStringLiteral("Саша"));
    for (int i = 0; i < 200 && g.nodeId() != QLatin1String("l08"); ++i) {
        if (!g.choices().isEmpty()) g.choose(0); else g.advance();
    }
    CHECK(g.nodeId() == QLatin1String("l08"), "reached Anya's choice");
    g.choose(1);
    g.advance();
    const QString savedNode = g.nodeId();
    const QUrl savedChar = g.character();
    CHECK(g.hasSave(), "autosave exists");
    CHECK(!savedChar.isEmpty(), "Anya on stage before save");

    GameController g2;
    g2.setAssetsRoot(root + QStringLiteral("/assets"));
    g2.loadStory(root + QStringLiteral("/data/story.json"));
    CHECK(g2.continueGame(), "continue works in a fresh controller");
    CHECK(g2.nodeId() == savedNode, "same node after load");
    CHECK(g2.character() == savedChar, "same character after load");
    CHECK(g2.playerName() == QStringLiteral("Саша"), "player name restored");
    CHECK(g2.alreadyRead(), "node marked as read");
    for (int i = 0; i < 200 && g2.nodeId() != QLatin1String("l13p") && !g2.isEnd() && g2.choices().isEmpty(); ++i) g2.advance();
    CHECK(g2.nodeId() == QLatin1String("l13p"), "flag 'walk=people' survived save/load");

    // Повреждённая ссылка не роняет игру.
    int errors = 0;
    QObject::connect(&g2, &GameController::runtimeError, [&errors](const QString &) { ++errors; });
    g2.choose(99);
    CHECK(errors == 0, "invalid choice index ignored");

    g.finishGame();
    CHECK(!g.hasSave(), "save cleared after finish");
    std::printf("g2 node=%s location=%s music=%s background=%s\n", qPrintable(g2.nodeId()), qPrintable(g2.locationKey()),
                qPrintable(g2.music().toString()), qPrintable(g2.background().toString()));
    CHECK(!g2.music().isEmpty(), "music resolved for location");
    CHECK(g2.locationKey() == QLatin1String("lubinsky"), "location restored after load");
    CHECK(!g2.background().isEmpty(), "background resolved");
    // Отсутствующий ресурс: подменяем корень ассетов на пустой каталог — игра продолжает работать.
    GameController g3;
    g3.setAssetsRoot(QStringLiteral("/nonexistent"));
    g3.loadStory(root + QStringLiteral("/data/story.json"));
    g3.newGame(QString());
    g3.advance();
    CHECK(g3.background().isEmpty() && g3.music().isEmpty(), "missing assets give empty urls");
    CHECK(g3.nodeId() == QLatin1String("p02"), "game continues without assets");
    std::printf("RESULT: %s (%d failures)\n", fails ? "FAILED" : "PASSED", fails);
    return fails ? 1 : 0;
}
