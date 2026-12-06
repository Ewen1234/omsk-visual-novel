#include "SaveManager.h"

#include <QDebug>
#include <QDir>
#include <QStandardPaths>
#include <QStringList>

namespace {
const char *const kSaveVersionKey = "save/version";
const int kSaveVersion = 1;

double clampVolume(double v)
{
    if (v < 0.0) return 0.0;
    if (v > 1.0) return 1.0;
    return v;
}
}

SaveManager::SaveManager(QObject *parent)
    : QObject(parent)
{
    QString dir = QStandardPaths::writableLocation(QStandardPaths::AppDataLocation);
    if (dir.isEmpty())
        dir = QDir::homePath() + QStringLiteral("/.local/share/ru.example/OmskVisualNovel");
    QDir().mkpath(dir);
    m_settings.reset(new QSettings(dir + QStringLiteral("/progress.ini"), QSettings::IniFormat));
}

QString SaveManager::filePath() const
{
    return m_settings->fileName();
}

bool SaveManager::hasSave() const
{
    return m_settings->value(kSaveVersionKey).toInt() == kSaveVersion
        && !m_settings->value(QStringLiteral("save/node")).toString().isEmpty();
}

bool SaveManager::saveGame(const GameState &state)
{
    if (state.nodeId.isEmpty())
        return false;
    m_settings->setValue(kSaveVersionKey, kSaveVersion);
    m_settings->setValue(QStringLiteral("save/node"), state.nodeId);
    m_settings->setValue(QStringLiteral("save/name"), state.playerName);
    m_settings->setValue(QStringLiteral("save/flags"), state.flags);
    m_settings->sync();
    if (m_settings->status() != QSettings::NoError) {
        qWarning() << "SaveManager: failed to write" << filePath();
        return false;
    }
    return true;
}

bool SaveManager::loadGame(GameState &state) const
{
    if (!hasSave())
        return false;
    state.nodeId = m_settings->value(QStringLiteral("save/node")).toString();
    state.playerName = m_settings->value(QStringLiteral("save/name")).toString();
    state.flags = m_settings->value(QStringLiteral("save/flags")).toMap();
    return true;
}

void SaveManager::clearSave()
{
    m_settings->remove(QStringLiteral("save"));
    m_settings->sync();
}

QSet<QString> SaveManager::readNodes() const
{
    const QStringList list = m_settings->value(QStringLiteral("read/nodes")).toStringList();
    return QSet<QString>::fromList(list);
}

void SaveManager::storeReadNodes(const QSet<QString> &ids)
{
    m_settings->setValue(QStringLiteral("read/nodes"), QStringList(ids.toList()));
    m_settings->sync();
}

double SaveManager::musicVolume() const
{
    return clampVolume(m_settings->value(QStringLiteral("audio/music"), 0.6).toDouble());
}

double SaveManager::sfxVolume() const
{
    return clampVolume(m_settings->value(QStringLiteral("audio/sfx"), 0.8).toDouble());
}

void SaveManager::setVolumes(double music, double sfx)
{
    m_settings->setValue(QStringLiteral("audio/music"), clampVolume(music));
    m_settings->setValue(QStringLiteral("audio/sfx"), clampVolume(sfx));
    m_settings->sync();
}
