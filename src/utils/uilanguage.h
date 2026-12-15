// SPDX-License-Identifier: GPL-3.0-or-later

#pragma once

#include <QStringList>

/**
 * Choice of the UI language: which Internationalization_<code>.qm to load.
 * Only needs QtCore, so it is tested on its own (tests/ui_language_test.cpp).
 */
namespace UiLanguage {
/// Value of the `uiLanguage` setting that follows the language of the system
QString automatic();

/// Codes (`de_DE`, `es`, `zh_CN`...) of the translations in `directories`
QStringList available(const QStringList& directories);

/**
 * Translation for the first language of `preferred` (BCP 47 or POSIX names,
 * best first) that has one in `available`. English needs no translation, so
 * it ends the search; it is also the answer when nothing matches.
 */
QString resolve(const QStringList& preferred, const QStringList& available);

/// Preferred languages of this computer, best first
QStringList systemLanguages();
}
