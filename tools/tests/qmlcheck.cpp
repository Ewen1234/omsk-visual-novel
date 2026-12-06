// Компилирует каждый QML-файл через QQmlComponent (разбор, импорты, типы, свойства)
// без создания объектов. Запускается внутри цели aarch64 через sb2/qemu.
#include <QGuiApplication>
#include <QQmlComponent>
#include <QQmlEngine>
#include <QQmlContext>
#include <QDir>
#include <QObject>
#include <QUrl>
#include <cstdio>

int main(int argc, char **argv)
{
    QGuiApplication app(argc, argv);
    QQmlEngine engine;
    QObject dummyGame;
    engine.rootContext()->setContextProperty(QStringLiteral("game"), &dummyGame);
    const QString dir = argc > 1 ? QString::fromLocal8Bit(argv[1]) : QStringLiteral("qml");
    int failures = 0;
    const QStringList files = QDir(dir).entryList(QStringList() << QStringLiteral("*.qml"), QDir::Files, QDir::Name);
    for (const QString &f : files) {
        QQmlComponent c(&engine, QUrl::fromLocalFile(QDir(dir).absoluteFilePath(f)), QQmlComponent::PreferSynchronous);
        while (c.isLoading())
            app.processEvents();
        if (c.isError()) {
            ++failures;
            std::printf("FAIL %s\n", qPrintable(f));
            for (const QQmlError &e : c.errors())
                std::printf("   %s\n", qPrintable(e.toString()));
        } else {
            std::printf("OK   %s\n", qPrintable(f));
        }
    }
    std::printf("failures: %d\n", failures);
    return failures ? 1 : 0;
}
