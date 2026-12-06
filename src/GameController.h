#ifndef GAMECONTROLLER_H
#define GAMECONTROLLER_H

#include <QHash>
#include <QJsonObject>
#include <QObject>
#include <QSet>
#include <QString>
#include <QStringList>
#include <QUrl>
#include <QVariantMap>

class SaveManager;

// Логика сюжета. Читает сценарий из data/story.json и отдаёт в QML
// только состояние текущей реплики; интерфейс ничего не знает о формате сценария.
class GameController : public QObject
{
    Q_OBJECT

    Q_PROPERTY(bool storyLoaded READ storyLoaded NOTIFY storyStatusChanged)
    Q_PROPERTY(QString storyError READ storyError NOTIFY storyStatusChanged)
    Q_PROPERTY(QString gameTitle READ gameTitle NOTIFY storyStatusChanged)
    Q_PROPERTY(QString defaultPlayerName READ defaultPlayerName NOTIFY storyStatusChanged)
    Q_PROPERTY(QStringList credits READ credits NOTIFY storyStatusChanged)
    Q_PROPERTY(bool hasSave READ hasSave NOTIFY hasSaveChanged)
    Q_PROPERTY(QString playerName READ playerName NOTIFY nodeChanged)

    Q_PROPERTY(int nodeSerial READ nodeSerial NOTIFY nodeChanged)
    Q_PROPERTY(QString nodeId READ nodeId NOTIFY nodeChanged)
    Q_PROPERTY(QString speaker READ speaker NOTIFY nodeChanged)
    Q_PROPERTY(QString speakerColor READ speakerColor NOTIFY nodeChanged)
    Q_PROPERTY(QString text READ text NOTIFY nodeChanged)
    Q_PROPERTY(QString style READ style NOTIFY nodeChanged)
    Q_PROPERTY(QUrl background READ background NOTIFY nodeChanged)
    Q_PROPERTY(QString backgroundLabel READ backgroundLabel NOTIFY nodeChanged)
    Q_PROPERTY(QUrl character READ character NOTIFY nodeChanged)
    Q_PROPERTY(QString characterLabel READ characterLabel NOTIFY nodeChanged)
    Q_PROPERTY(QStringList choices READ choices NOTIFY nodeChanged)
    Q_PROPERTY(bool isEnd READ isEnd NOTIFY nodeChanged)
    Q_PROPERTY(bool alreadyRead READ alreadyRead NOTIFY nodeChanged)
    Q_PROPERTY(QString cardTitle READ cardTitle NOTIFY nodeChanged)
    Q_PROPERTY(QString cardText READ cardText NOTIFY nodeChanged)
    Q_PROPERTY(QString cardSource READ cardSource NOTIFY nodeChanged)
    Q_PROPERTY(QUrl sfx READ sfx NOTIFY nodeChanged)

    Q_PROPERTY(QString locationKey READ locationKey NOTIFY locationChanged)
    Q_PROPERTY(QString locationTitle READ locationTitle NOTIFY locationChanged)
    Q_PROPERTY(QString locationSubtitle READ locationSubtitle NOTIFY locationChanged)
    Q_PROPERTY(bool locationIsPlayable READ locationIsPlayable NOTIFY locationChanged)
    Q_PROPERTY(QUrl music READ music NOTIFY musicChanged)

    Q_PROPERTY(double musicVolume READ musicVolume WRITE setMusicVolume NOTIFY volumesChanged)
    Q_PROPERTY(double sfxVolume READ sfxVolume WRITE setSfxVolume NOTIFY volumesChanged)

public:
    explicit GameController(QObject *parent = nullptr);

    void setAssetsRoot(const QString &path);
    bool loadStory(const QString &path);

    Q_INVOKABLE void newGame(const QString &playerName);
    Q_INVOKABLE bool continueGame();
    Q_INVOKABLE void advance();
    Q_INVOKABLE void choose(int index);
    Q_INVOKABLE bool saveNow();
    Q_INVOKABLE void finishGame();

    bool storyLoaded() const { return m_storyLoaded; }
    QString storyError() const { return m_storyError; }
    QString gameTitle() const { return m_gameTitle; }
    QString defaultPlayerName() const { return m_defaultPlayerName; }
    QStringList credits() const { return m_credits; }
    bool hasSave() const;
    QString playerName() const { return m_playerName; }

    int nodeSerial() const { return m_nodeSerial; }
    QString nodeId() const { return m_currentId; }
    QString speaker() const { return m_speaker; }
    QString speakerColor() const { return m_speakerColor; }
    QString text() const { return m_text; }
    QString style() const { return m_style; }
    QUrl background() const { return m_background; }
    QString backgroundLabel() const { return m_backgroundLabel; }
    QUrl character() const { return m_character; }
    QString characterLabel() const { return m_characterLabel; }
    QStringList choices() const { return m_choices; }
    bool isEnd() const { return m_isEnd; }
    bool alreadyRead() const { return m_alreadyRead; }
    QString cardTitle() const { return m_cardTitle; }
    QString cardText() const { return m_cardText; }
    QString cardSource() const { return m_cardSource; }
    QUrl sfx() const { return m_sfx; }

    QString locationKey() const { return m_locationKey; }
    QString locationTitle() const { return m_locationTitle; }
    QString locationSubtitle() const { return m_locationSubtitle; }
    bool locationIsPlayable() const { return m_locationIsPlayable; }
    QUrl music() const { return m_music; }

    double musicVolume() const { return m_musicVolume; }
    double sfxVolume() const { return m_sfxVolume; }
    void setMusicVolume(double v);
    void setSfxVolume(double v);

signals:
    void storyStatusChanged();
    void hasSaveChanged();
    void nodeChanged();
    void locationChanged();
    void musicChanged();
    void volumesChanged();
    void gameFinished();
    void runtimeError(const QString &message);

private:
    bool enterNode(const QString &id);
    void applySet(const QJsonValue &setValue);
    QString substitute(const QString &text) const;
    QUrl assetUrl(const QString &relativePath) const;
    void validateStory();
    void computeNodeLocations();
    void resetNodeState();
    void autosave();
    void fail(const QString &message);

    SaveManager *m_save;
    QString m_assetsRoot;

    bool m_storyLoaded = false;
    QString m_storyError;
    QString m_gameTitle;
    QString m_defaultPlayerName;
    QString m_startId;
    QStringList m_credits;
    QJsonObject m_nodes;
    QJsonObject m_locations;
    QJsonObject m_characters;
    QHash<QString, QString> m_nodeLocation; // локация каждой реплики (наследуется по графу)

    QString m_playerName;
    QVariantMap m_flags;
    QSet<QString> m_readNodes;

    int m_nodeSerial = 0;
    QString m_currentId;
    QJsonObject m_currentNode;
    QString m_speaker;
    QString m_speakerColor;
    QString m_text;
    QString m_style;
    QUrl m_background;
    QString m_backgroundLabel;
    QUrl m_character;
    QString m_characterLabel;
    QStringList m_choices;
    bool m_isEnd = false;
    bool m_alreadyRead = false;
    QString m_cardTitle;
    QString m_cardText;
    QString m_cardSource;
    QUrl m_sfx;

    QString m_locationKey;
    QString m_locationTitle;
    QString m_locationSubtitle;
    bool m_locationIsPlayable = false;
    QUrl m_music;

    double m_musicVolume = 0.6;
    double m_sfxVolume = 0.8;
};

#endif // GAMECONTROLLER_H
