// SPDX-License-Identifier: GPL-3.0-or-later
// Choice of the UI language (src/utils/uilanguage.cpp), run by CI:
//   ui_language_test <folder with the built Internationalization_*.qm>
// The folder is the one of the build, so a language that loses its file
// fails here too.
#include "utils/uilanguage.h"

#include <QCoreApplication>
#include <QTextStream>
#include <QTranslator>

static QTextStream out(stdout);
static int failures = 0;

static void check(const QString& name,
                  const QString& actual,
                  const QString& expected)
{
    const bool ok = actual == expected;
    out << (ok ? "ok   " : "FAIL ") << name << " -> " << actual;
    if (!ok) {
        out << " (expected " << expected << ")";
        ++failures;
    }
    out << "\n";
}

static void checkResolve(const QStringList& preferred,
                         const QString& expected,
                         const QStringList& available)
{
    check(preferred.join(", "),
          UiLanguage::resolve(preferred, available),
          expected);
}

int main(int argc, char* argv[])
{
    QCoreApplication app(argc, argv);
    if (argc < 2) {
        out << "usage: ui_language_test <folder with the .qm files>\n";
        return 2;
    }
    const QString dir = QString::fromLocal8Bit(argv[1]);
    const QStringList all = UiLanguage::available({ dir });
    out << all.size() << " translations: " << all.join(' ') << "\n";

    // one language
    checkResolve({ "es-MX" }, "es", all);
    checkResolve({ "es-ES" }, "es", all);
    checkResolve({ "pt-BR" }, "pt_BR", all);
    checkResolve({ "pt-PT" }, "pt", all);
    checkResolve({ "zh-CN" }, "zh_CN", all);
    checkResolve({ "fil-PH" }, "fil", all);
    checkResolve({ "tl-PH" }, "fil", all);
    checkResolve({ "tl" }, "fil", all);
    checkResolve({ "hi-IN" }, "hi", all);
    checkResolve({ "id-ID" }, "id", all);
    checkResolve({ "de-AT" }, "de_DE", all);
    checkResolve({ "de" }, "de_DE", all);
    checkResolve({ "fr-CA" }, "fr", all);
    checkResolve({ "vi-VN" }, "vi", all);
    checkResolve({ "it-CH" }, "it_IT", all);
    checkResolve({ "nn-NO" }, "nb_NO", all);
    checkResolve({ "en-US" }, "en", all);

    // names as Linux gives them
    checkResolve({ "pt_BR.UTF-8" }, "pt_BR", all);
    checkResolve({ "de_AT@euro" }, "de_DE", all);
    checkResolve({ "C" }, "en", all);

    // Chinese: traditional never ends up simplified while it has its own file
    checkResolve({ "zh-TW" }, "zh_TW", all);
    checkResolve({ "zh-Hant-TW" }, "zh_TW", all);
    checkResolve({ "zh-Hant" }, "zh_TW", all);
    checkResolve({ "zh-HK" }, "zh_HK", all);
    checkResolve({ "zh-Hant-MO" }, "zh_HK", all);
    checkResolve({ "zh-Hans-CN" }, "zh_CN", all);
    checkResolve({ "zh-Hans-HK" }, "zh_CN", all);
    checkResolve({ "zh-SG" }, "zh_CN", all);
    checkResolve({ "zh" }, "zh_CN", all);
    checkResolve({ "zh-TW" }, "zh_HK", { "zh_CN", "zh_HK" });

    // no translation: English
    checkResolve({ "is-IS" }, "en", all);
    checkResolve({}, "en", all);
    checkResolve({ "de-DE" }, "en", {});

    // several preferred languages: the first one with a translation wins
    checkResolve({ "is-IS", "fr-CA", "de-DE" }, "fr", all);
    checkResolve({ "is-IS", "is", "tl-PH", "en-US" }, "fil", all);
    checkResolve({ "de-DE", "en-US", "vi-VN" }, "de_DE", all);
    checkResolve({ "en-US", "en", "vi-VN", "vi" }, "en", all);
    checkResolve({ "is-IS", "en-US", "vi-VN" }, "en", all);
    checkResolve(
      { "zh-Hant-TW", "zh-TW", "zh-Hant", "zh", "zh-Hans-CN" }, "zh_TW", all);

    // the file of each language also translates Qt's own buttons
    const QList<QPair<QString, QString>> cancel = {
        { "vi", "Hủy" },         { "de_DE", "Abbrechen" }, { "es", "Cancelar" },
        { "fil", "Kanselahin" }, { "fr", "Annuler" },      { "hi", "रद्द करें" },
        { "id", "Batal" },       { "pt_BR", "Cancelar" },  { "zh_CN", "取消" },
        { "zh_TW", "取消" },
    };
    for (const auto& [code, text] : cancel) {
        QTranslator translator;
        if (!translator.load("Internationalization_" + code, dir)) {
            check(code + ": Internationalization file", "missing", "loaded");
            continue;
        }
        check(code + ": Cancel button",
              translator.translate("QPlatformTheme", "Cancel"),
              text);
    }

    out << (failures ? "FAILED\n" : "PASS\n");
    return failures ? 1 : 0;
}
