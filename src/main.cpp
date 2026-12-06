#include <auroraapp.h>

#include <QGuiApplication>
#include <QQmlContext>
#include <QQuickView>
#include <QScopedPointer>

#include "GameController.h"

int main(int argc, char *argv[])
{
    QScopedPointer<QGuiApplication> application(Aurora::Application::application(argc, argv));
    application->setOrganizationName(QStringLiteral("ru.example"));
    application->setApplicationName(QStringLiteral("OmskVisualNovel"));

    GameController game;
    game.setAssetsRoot(Aurora::Application::pathTo(QStringLiteral("assets")).toLocalFile());
    // Ошибка загрузки сценария не роняет приложение: меню покажет сообщение.
    game.loadStory(Aurora::Application::pathTo(QStringLiteral("data/story.json")).toLocalFile());

    QScopedPointer<QQuickView> view(Aurora::Application::createView());
    view->rootContext()->setContextProperty(QStringLiteral("game"), &game);
    // Запуск на ПК (tools/run_on_pc.sh): без домашнего экрана Авроры обложка
    // рисовалась бы прямо в окне игры, поэтому в этом режиме она отключается.
    view->rootContext()->setContextProperty(QStringLiteral("desktopPreview"),
                                            qgetenv("OMSK_DESKTOP_PREVIEW") == "1");
    view->setSource(Aurora::Application::pathTo(QStringLiteral("qml/Main.qml")));
    view->show();

    return application->exec();
}
