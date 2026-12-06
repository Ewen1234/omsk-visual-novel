#include "GameController.h"
#include "SaveManager.h"

#include <QDebug>
#include <QFile>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonParseError>
#include <QPair>

namespace {
// Служебный флаг: какой персонаж сейчас «на сцене». Хранится вместе с флагами,
// поэтому восстанавливается при загрузке сохранения.
const QString kStageFlag = QStringLiteral("__stage");
const int kMaxBranchHops = 32;
}

GameController::GameController(QObject *parent)
    : QObject(parent)
    , m_save(new SaveManager(this))
{
    m_musicVolume = m_save->musicVolume();
    m_sfxVolume = m_save->sfxVolume();
    m_readNodes = m_save->readNodes();
}

void GameController::setAssetsRoot(const QString &path)
{
    m_assetsRoot = path;
}

bool GameController::loadStory(const QString &path)
{
    m_storyLoaded = false;
    m_storyError.clear();

    QFile file(path);
    if (!file.open(QIODevice::ReadOnly)) {
        m_storyError = tr("Не удалось открыть сценарий: %1").arg(path);
        qWarning() << "GameController:" << m_storyError;
        emit storyStatusChanged();
        return false;
    }

    QJsonParseError parseError;
    const QJsonDocument doc = QJsonDocument::fromJson(file.readAll(), &parseError);
    if (parseError.error != QJsonParseError::NoError || !doc.isObject()) {
        m_storyError = tr("Ошибка в файле сценария (позиция %1): %2")
                           .arg(parseError.offset).arg(parseError.errorString());
        qWarning() << "GameController:" << m_storyError;
        emit storyStatusChanged();
        return false;
    }

    const QJsonObject root = doc.object();
    const QJsonObject meta = root.value(QStringLiteral("meta")).toObject();
    m_gameTitle = meta.value(QStringLiteral("title")).toString(QStringLiteral("Омск: Город между строк"));
    m_defaultPlayerName = meta.value(QStringLiteral("defaultPlayerName")).toString(QStringLiteral("Андрей"));
    m_startId = meta.value(QStringLiteral("start")).toString();
    m_credits.clear();
    const QJsonArray credits = meta.value(QStringLiteral("credits")).toArray();
    for (const QJsonValue &line : credits)
        m_credits.append(line.toString());

    m_nodes = root.value(QStringLiteral("nodes")).toObject();
    m_locations = root.value(QStringLiteral("locations")).toObject();
    m_characters = root.value(QStringLiteral("characters")).toObject();

    if (m_startId.isEmpty() || !m_nodes.contains(m_startId)) {
        m_storyError = tr("В сценарии не найдена стартовая сцена «%1»").arg(m_startId);
        qWarning() << "GameController:" << m_storyError;
        emit storyStatusChanged();
        return false;
    }

    validateStory();
    computeNodeLocations();
    m_storyLoaded = true;
    emit storyStatusChanged();
    emit hasSaveChanged();
    return true;
}

// Проверка ссылок сценария при загрузке. Ошибки не фатальны: битая ссылка
// обрабатывается во время игры, а здесь выводится предупреждение для автора.
void GameController::validateStory()
{
    auto checkTarget = [this](const QString &from, const QString &to) {
        if (!to.isEmpty() && !m_nodes.contains(to))
            qWarning() << "Story: node" << from << "points to missing node" << to;
    };

    for (auto it = m_nodes.constBegin(); it != m_nodes.constEnd(); ++it) {
        const QJsonObject node = it.value().toObject();
        const QString loc = node.value(QStringLiteral("location")).toString();
        if (!loc.isEmpty() && !m_locations.contains(loc))
            qWarning() << "Story: node" << it.key() << "uses unknown location" << loc;
        checkTarget(it.key(), node.value(QStringLiteral("next")).toString());
        const QJsonArray choices = node.value(QStringLiteral("choices")).toArray();
        for (const QJsonValue &c : choices)
            checkTarget(it.key(), c.toObject().value(QStringLiteral("next")).toString());
        const QJsonObject branch = node.value(QStringLiteral("branch")).toObject();
        if (!branch.isEmpty()) {
            const QJsonObject cases = branch.value(QStringLiteral("cases")).toObject();
            for (auto c = cases.constBegin(); c != cases.constEnd(); ++c)
                checkTarget(it.key(), c.value().toString());
            checkTarget(it.key(), branch.value(QStringLiteral("default")).toString());
        }
        const bool terminal = node.value(QStringLiteral("end")).toBool()
                || !branch.isEmpty() || !choices.isEmpty()
                || node.contains(QStringLiteral("next"));
        if (!terminal)
            qWarning() << "Story: node" << it.key() << "has no next/choices/end";
    }
}

// Локация указывается только у первой реплики части истории. Чтобы игра, загруженная
// с любой реплики, знала свою локацию (музыку, фон), проходим граф от начала и
// наследуем локацию по переходам next / choices / branch.
void GameController::computeNodeLocations()
{
    m_nodeLocation.clear();
    QList<QPair<QString, QString> > queue;
    queue.append(qMakePair(m_startId, QString()));
    while (!queue.isEmpty()) {
        const QPair<QString, QString> item = queue.takeFirst();
        if (item.first.isEmpty() || m_nodeLocation.contains(item.first) || !m_nodes.contains(item.first))
            continue;
        const QJsonObject node = m_nodes.value(item.first).toObject();
        const QString loc = node.value(QStringLiteral("location")).toString(item.second);
        m_nodeLocation.insert(item.first, loc);

        QStringList targets;
        targets << node.value(QStringLiteral("next")).toString();
        const QJsonArray choices = node.value(QStringLiteral("choices")).toArray();
        for (const QJsonValue &c : choices)
            targets << c.toObject().value(QStringLiteral("next")).toString();
        const QJsonObject branch = node.value(QStringLiteral("branch")).toObject();
        const QJsonObject cases = branch.value(QStringLiteral("cases")).toObject();
        for (auto it = cases.constBegin(); it != cases.constEnd(); ++it)
            targets << it.value().toString();
        targets << branch.value(QStringLiteral("default")).toString();
        for (const QString &t : targets)
            queue.append(qMakePair(t, loc));
    }
}

bool GameController::hasSave() const
{
    return m_save->hasSave();
}

void GameController::newGame(const QString &playerName)
{
    if (!m_storyLoaded)
        return;
    const QString trimmed = playerName.trimmed();
    m_playerName = trimmed.isEmpty() ? m_defaultPlayerName : trimmed.left(24);
    m_flags.clear();
    m_locationKey.clear();
    enterNode(m_startId);
}

bool GameController::continueGame()
{
    if (!m_storyLoaded)
        return false;
    SaveManager::GameState state;
    if (!m_save->loadGame(state))
        return false;
    if (!m_nodes.contains(state.nodeId)) {
        qWarning() << "GameController: saved node" << state.nodeId << "no longer exists";
        m_save->clearSave();
        emit hasSaveChanged();
        return false;
    }
    m_playerName = state.playerName.isEmpty() ? m_defaultPlayerName : state.playerName;
    m_flags = state.flags;
    m_locationKey.clear();
    return enterNode(state.nodeId);
}

void GameController::advance()
{
    if (m_currentId.isEmpty() || m_isEnd || !m_choices.isEmpty())
        return;
    const QString next = m_currentNode.value(QStringLiteral("next")).toString();
    if (next.isEmpty()) {
        fail(tr("У сцены «%1» нет продолжения").arg(m_currentId));
        return;
    }
    enterNode(next);
}

void GameController::choose(int index)
{
    const QJsonArray choices = m_currentNode.value(QStringLiteral("choices")).toArray();
    if (index < 0 || index >= choices.size())
        return;
    const QJsonObject choice = choices.at(index).toObject();
    applySet(choice.value(QStringLiteral("set")));
    enterNode(choice.value(QStringLiteral("next")).toString());
}

bool GameController::saveNow()
{
    if (m_currentId.isEmpty() || m_isEnd)
        return false;
    SaveManager::GameState state;
    state.nodeId = m_currentId;
    state.playerName = m_playerName;
    state.flags = m_flags;
    const bool ok = m_save->saveGame(state);
    emit hasSaveChanged();
    return ok;
}

void GameController::finishGame()
{
    m_save->clearSave();
    emit hasSaveChanged();
}

void GameController::autosave()
{
    if (!m_isEnd)
        saveNow();
}

void GameController::fail(const QString &message)
{
    qWarning() << "GameController:" << message;
    emit runtimeError(message);
}

void GameController::applySet(const QJsonValue &setValue)
{
    const QJsonObject set = setValue.toObject();
    for (auto it = set.constBegin(); it != set.constEnd(); ++it)
        m_flags.insert(it.key(), it.value().toVariant());
}

QString GameController::substitute(const QString &text) const
{
    QString result = text;
    result.replace(QStringLiteral("{name}"), m_playerName);
    return result;
}

QUrl GameController::assetUrl(const QString &relativePath) const
{
    if (relativePath.isEmpty())
        return QUrl();
    const QString full = m_assetsRoot + QLatin1Char('/') + relativePath;
    if (!QFileInfo::exists(full)) {
        qWarning() << "GameController: missing asset" << full;
        return QUrl();
    }
    return QUrl::fromLocalFile(full);
}

void GameController::resetNodeState()
{
    m_speaker.clear();
    m_speakerColor.clear();
    m_text.clear();
    m_style.clear();
    m_choices.clear();
    m_isEnd = false;
    m_cardTitle.clear();
    m_cardText.clear();
    m_cardSource.clear();
    m_sfx = QUrl();
}

bool GameController::enterNode(const QString &startId)
{
    // Разворачиваем невидимые узлы-развилки ("branch"), выбирающие продолжение по флагу.
    QString id = startId;
    QJsonObject node;
    for (int hop = 0; ; ++hop) {
        if (hop > kMaxBranchHops) {
            fail(tr("Слишком длинная цепочка развилок у «%1»").arg(startId));
            return false;
        }
        if (id.isEmpty() || !m_nodes.contains(id)) {
            fail(tr("Сцена «%1» не найдена в сценарии").arg(id));
            return false;
        }
        node = m_nodes.value(id).toObject();
        applySet(node.value(QStringLiteral("set")));
        const QJsonObject branch = node.value(QStringLiteral("branch")).toObject();
        if (branch.isEmpty())
            break;
        const QString flagValue = m_flags.value(branch.value(QStringLiteral("flag")).toString()).toString();
        const QJsonObject cases = branch.value(QStringLiteral("cases")).toObject();
        id = cases.contains(flagValue) ? cases.value(flagValue).toString()
                                       : branch.value(QStringLiteral("default")).toString();
    }

    resetNodeState();
    m_currentId = id;
    m_currentNode = node;

    // Локация
    const QString loc = node.value(QStringLiteral("location")).toString(
                m_nodeLocation.value(id, m_locationKey));
    const QJsonObject location = m_locations.value(loc).toObject();
    if (loc != m_locationKey) {
        // При загрузке сохранения m_locationKey пуст: персонаж на сцене восстанавливается из флагов.
        const bool restoring = m_locationKey.isEmpty();
        m_locationKey = loc;
        m_locationTitle = location.value(QStringLiteral("title")).toString();
        m_locationSubtitle = location.value(QStringLiteral("subtitle")).toString();
        m_locationIsPlayable = location.value(QStringLiteral("playable")).toBool();
        if (!restoring && !node.contains(QStringLiteral("show")))
            m_flags.remove(kStageFlag);
        emit locationChanged();
    }

    // Музыка: у узла можно переопределить трек локации.
    const QUrl music = assetUrl(node.value(QStringLiteral("music"))
                                    .toString(location.value(QStringLiteral("music")).toString()));
    if (music != m_music) {
        m_music = music;
        emit musicChanged();
    }

    // Фон
    const QString bgPath = node.value(QStringLiteral("background"))
                               .toString(location.value(QStringLiteral("background")).toString());
    m_background = assetUrl(bgPath);
    m_backgroundLabel = location.value(QStringLiteral("placeholder")).toString(bgPath);

    // Персонаж на сцене
    if (node.contains(QStringLiteral("show")))
        m_flags.insert(kStageFlag, node.value(QStringLiteral("show")).toString());
    const QString stageKey = m_flags.value(kStageFlag).toString();
    const QJsonObject stageChar = m_characters.value(stageKey).toObject();
    m_character = assetUrl(stageChar.value(QStringLiteral("sprite")).toString());
    m_characterLabel = stageChar.value(QStringLiteral("name")).toString();

    // Реплика
    const QString speakerKey = node.value(QStringLiteral("speaker")).toString();
    const QJsonObject speakerObj = m_characters.value(speakerKey).toObject();
    m_speaker = speakerKey == QLatin1String("hero")
            ? m_playerName
            : speakerObj.value(QStringLiteral("name")).toString();
    m_speakerColor = speakerObj.value(QStringLiteral("color")).toString();
    m_text = substitute(node.value(QStringLiteral("text")).toString());
    m_style = node.value(QStringLiteral("style")).toString(
                m_speaker.isEmpty() ? QStringLiteral("narration") : QStringLiteral("dialogue"));

    const QJsonArray choices = node.value(QStringLiteral("choices")).toArray();
    for (const QJsonValue &c : choices)
        m_choices.append(substitute(c.toObject().value(QStringLiteral("text")).toString()));
    m_isEnd = node.value(QStringLiteral("end")).toBool();

    const QJsonObject card = node.value(QStringLiteral("card")).toObject();
    m_cardTitle = card.value(QStringLiteral("title")).toString();
    m_cardText = card.value(QStringLiteral("text")).toString();
    m_cardSource = card.value(QStringLiteral("source")).toString();

    m_sfx = assetUrl(node.value(QStringLiteral("sfx")).toString());

    // Отметка «прочитано» глобальна: пропуск работает и в новой партии.
    m_alreadyRead = m_readNodes.contains(id);
    if (!m_alreadyRead) {
        m_readNodes.insert(id);
        m_save->storeReadNodes(m_readNodes);
    }

    ++m_nodeSerial;
    emit nodeChanged();

    if (m_isEnd)
        emit gameFinished();
    else
        autosave();
    return true;
}

void GameController::setMusicVolume(double v)
{
    if (qFuzzyCompare(v + 1.0, m_musicVolume + 1.0))
        return;
    m_musicVolume = qBound(0.0, v, 1.0);
    m_save->setVolumes(m_musicVolume, m_sfxVolume);
    emit volumesChanged();
}

void GameController::setSfxVolume(double v)
{
    if (qFuzzyCompare(v + 1.0, m_sfxVolume + 1.0))
        return;
    m_sfxVolume = qBound(0.0, v, 1.0);
    m_save->setVolumes(m_musicVolume, m_sfxVolume);
    emit volumesChanged();
}
