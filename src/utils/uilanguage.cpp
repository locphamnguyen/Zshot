// SPDX-License-Identifier: GPL-3.0-or-later

#include "uilanguage.h"

#include <QDir>
#include <QHash>
#include <QLocale>

namespace {
const QString FILE_PREFIX = QStringLiteral("Internationalization_");
const QString FILE_SUFFIX = QStringLiteral(".qm");
const QString ENGLISH = QStringLiteral("en");

struct Tag
{
    QString language;
    QString script;
    QString territory;
};

// "zh-Hant-TW", "zh_TW.UTF-8", "pt_BR@latin" -> its parts
Tag parse(QString name)
{
    name = name.section('.', 0, 0).section('@', 0, 0).replace('_', '-');
    const QStringList parts = name.split('-', Qt::SkipEmptyParts);
    Tag tag;
    if (parts.isEmpty()) {
        return tag;
    }
    tag.language = parts.first().toLower();
    for (int i = 1; i < parts.size(); ++i) {
        const QString& part = parts.at(i);
        if (part.size() == 4 && part.at(0).isLetter()) {
            tag.script = part.toLower();
        } else if (part.size() == 2 || part.size() == 3) {
            tag.territory = part.toUpper();
            break;
        }
    }

    // Other codes for a language that has a translation
    static const QHash<QString, QString> aliases = {
        { "tl", "fil" }, { "in", "id" }, { "iw", "he" },    { "no", "nb" },
        { "nn", "nb" },  { "c", "en" },  { "posix", "en" },
    };
    tag.language = aliases.value(tag.language, tag.language);
    return tag;
}

// Traditional and simplified Chinese are not interchangeable: the script (or
// the territory, when no script is given) picks the order to try
QStringList chineseCandidates(const Tag& tag)
{
    const QString cn = QStringLiteral("zh_CN");
    const QString tw = QStringLiteral("zh_TW");
    const QString hk = QStringLiteral("zh_HK");
    const bool hongKong = tag.territory == "HK" || tag.territory == "MO";
    const bool traditional = tag.script.isEmpty()
                               ? (hongKong || tag.territory == "TW")
                               : tag.script == "hant";
    if (!traditional) {
        return { cn, tw, hk };
    }
    return hongKong ? QStringList{ hk, tw, cn } : QStringList{ tw, hk, cn };
}
}

QString UiLanguage::automatic()
{
    return QStringLiteral("auto");
}

QStringList UiLanguage::available(const QStringList& directories)
{
    QStringList codes;
    for (const QString& directory : directories) {
        const QStringList files = QDir(directory).entryList(
          { FILE_PREFIX + "*" + FILE_SUFFIX }, QDir::Files);
        for (const QString& file : files) {
            codes << file.mid(FILE_PREFIX.size(),
                              file.size() - FILE_PREFIX.size() -
                                FILE_SUFFIX.size());
        }
    }
    codes.removeDuplicates();
    codes.sort();
    return codes;
}

QString UiLanguage::resolve(const QStringList& preferred,
                            const QStringList& available)
{
    for (const QString& name : preferred) {
        const Tag tag = parse(name);
        if (tag.language.isEmpty()) {
            continue;
        }
        if (tag.language == ENGLISH) {
            return ENGLISH;
        }

        QStringList candidates;
        if (tag.language == "zh") {
            candidates = chineseCandidates(tag);
        } else {
            if (!tag.territory.isEmpty()) {
                candidates << tag.language + "_" + tag.territory;
            }
            candidates << tag.language;
            // de_AT with only de_DE available: the same language of another
            // territory is better than English
            for (const QString& code : available) {
                if (code.section('_', 0, 0) == tag.language) {
                    candidates << code;
                }
            }
        }
        for (const QString& code : candidates) {
            if (available.contains(code)) {
                return code;
            }
        }
    }
    return ENGLISH;
}

QStringList UiLanguage::systemLanguages()
{
    return QLocale::system().uiLanguages();
}
