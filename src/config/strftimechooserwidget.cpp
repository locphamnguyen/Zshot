// SPDX-License-Identifier: GPL-3.0-or-later
// SPDX-FileCopyrightText: 2017-2019 Alejandro Sirgo Rica & Contributors

#include "strftimechooserwidget.h"

#include <QGridLayout>
#include <QMap>
#include <QPushButton>

StrftimeChooserWidget::StrftimeChooserWidget(QWidget* parent)
  : QWidget(parent)
{
    const quint8 MAXCOLUMNS = 2;
    auto* layout = new QGridLayout(this);
    quint8 row = 0;
    quint8 col = 0;
    QMapIterator<QString, QString> iterator(m_buttonData);

    while (iterator.hasNext()) {
        iterator.next();

        QString variable = iterator.value();
        auto* button = new QPushButton(this);
        button->setText(tr(iterator.key().toStdString().data()));
        button->setToolTip(variable);
        button->setSizePolicy(QSizePolicy::Expanding, QSizePolicy::Expanding);
        button->setMinimumHeight(25);
        layout->addWidget(button, row, col);
        connect(button, &QPushButton::clicked, this, [variable, this]() {
            emit variableEmitted(variable);
        });

        col++;
        if (col >= MAXCOLUMNS) {
            row++;
            col = 0;
        }
    }

    setLayout(layout);
}

QMap<QString, QString> StrftimeChooserWidget::m_buttonData{
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Century (00-99)"), "%C" },
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Year (00-99)"), "%y" },
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Year (2000)"), "%Y" },
#ifndef Q_OS_WIN
    // TODO - fix localized names on windows (ex. Cyrillic)
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Month Name (jan)"), "%b" },
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Month Name (january)"),
      "%B" },
#endif
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Month (01-12)"), "%m" },
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Week Day (1-7)"), "%u" },
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Week (01-53)"), "%V" },
#ifndef Q_OS_WIN
    // TODO - fix localized names on windows (ex. Cyrillic)
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Day Name (mon)"), "%a" },
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Day Name (monday)"), "%A" },
#endif
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Day (01-31)"), "%d" },
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Day of Month (1-31)"), "%e" },
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Day (001-366)"), "%j" },
#ifndef Q_OS_WIN
    // TODO - fix localized names on windows (ex. Cyrillic)
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Time (%H-%M-%S)"), "%T" },
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Time (%H-%M)"), "%R" },
#endif
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Hour (00-23)"), "%H" },
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Hour (01-12)"), "%I" },
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Minute (00-59)"), "%M" },
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Second (00-59)"), "%S" },
#ifndef Q_OS_WIN
    // TODO - fix localized names on windows (ex. Cyrillic)
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Full Date (%m/%d/%y)"),
      "%D" },
#endif
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Full Date (%Y-%m-%d)"),
      "%F" },
    { QT_TRANSLATE_NOOP("StrftimeChooserWidget", "Full Date (%d-%m-%Y)"),
      "%d-%m-%Y" },

};
