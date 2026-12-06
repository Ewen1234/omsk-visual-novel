#ifndef SAVEMANAGER_H
#define SAVEMANAGER_H

#include <QObject>
#include <QScopedPointer>
#include <QSet>
#include <QSettings>
#include <QString>
#include <QVariantMap>

// Хранит сохранение партии, глобальный список прочитанных реплик
// и настройки громкости в INI-файле в каталоге данных приложения.
class SaveManager : public QObject
{
    Q_OBJECT
public:
    struct GameState {
        QString nodeId;
        QString playerName;
        QVariantMap flags;
    };

    explicit SaveManager(QObject *parent = nullptr);

    bool hasSave() const;
    bool saveGame(const GameState &state);
    bool loadGame(GameState &state) const;
    void clearSave();

    QSet<QString> readNodes() const;
    void storeReadNodes(const QSet<QString> &ids);

    double musicVolume() const;
    double sfxVolume() const;
    void setVolumes(double music, double sfx);

    QString filePath() const;

private:
    QScopedPointer<QSettings> m_settings;
};

#endif // SAVEMANAGER_H
