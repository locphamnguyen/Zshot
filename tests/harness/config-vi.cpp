// Offscreen harness for issue #15: opens the real settings window with the
// Vietnamese translation, visits every page (and every tab) and lists the
// texts still shown in English, i.e. equal to a source string of the .ts
// that has a different Vietnamese translation.
// usage: config-vi.exe <Internationalization_vi.qm>
// <Internationalization_vi.ts> Build and run: tests/harness/README.md
#include "config/configwindow.h"
#include <QAbstractButton>
#include <QApplication>
#include <QComboBox>
#include <QFile>
#include <QGroupBox>
#include <QLabel>
#include <QLineEdit>
#include <QListWidget>
#include <QRegularExpression>
#include <QSet>
#include <QStackedWidget>
#include <QTabWidget>
#include <QTableWidget>
#include <QTextStream>
#include <QTimer>
#include <QTranslator>
#include <QXmlStreamReader>

static QTextStream out(stdout);

static void pump(int ms = 150)
{
    QEventLoop loop;
    QTimer::singleShot(ms, &loop, &QEventLoop::quit);
    loop.exec();
}

// sources of the .ts whose translation is not the source itself (a source
// kept as is on purpose, e.g. "Auto" for the output ratio, is not listed)
static QSet<QString> englishSources(const QString& ts)
{
    QSet<QString> result;
    QSet<QString> kept;
    QFile f(ts);
    if (!f.open(QIODevice::ReadOnly)) {
        return result;
    }
    QXmlStreamReader xml(&f);
    QString source;
    while (!xml.atEnd()) {
        xml.readNext();
        if (!xml.isStartElement()) {
            continue;
        }
        if (xml.name() == QLatin1String("source")) {
            source = xml.readElementText();
        } else if (xml.name() == QLatin1String("translation")) {
            const auto type = xml.attributes().value("type");
            const QString tr = xml.readElementText();
            if (type == QLatin1String("vanished") ||
                type == QLatin1String("obsolete") || source.length() <= 2) {
                continue;
            }
            if (tr == source) {
                kept.insert(source);
            } else {
                result.insert(source);
            }
        }
    }
    return result - kept;
}

static QStringList texts(QWidget* root)
{
    QStringList t;
    for (auto* w : root->findChildren<QWidget*>()) {
        if (auto* l = qobject_cast<QLabel*>(w)) {
            t << l->text();
        } else if (auto* b = qobject_cast<QAbstractButton*>(w)) {
            t << b->text();
        } else if (auto* g = qobject_cast<QGroupBox*>(w)) {
            t << g->title();
        } else if (auto* c = qobject_cast<QComboBox*>(w)) {
            for (int i = 0; i < c->count(); ++i) {
                t << c->itemText(i);
            }
        } else if (auto* tab = qobject_cast<QTabWidget*>(w)) {
            for (int i = 0; i < tab->count(); ++i) {
                t << tab->tabText(i);
            }
        } else if (auto* tw = qobject_cast<QTableWidget*>(w)) {
            for (int r = 0; r < tw->rowCount(); ++r) {
                for (int c = 0; c < tw->columnCount(); ++c) {
                    if (auto* item = tw->item(r, c)) {
                        t << item->text();
                    }
                }
            }
        } else if (auto* lw = qobject_cast<QListWidget*>(w)) {
            for (int i = 0; i < lw->count(); ++i) {
                t << lw->item(i)->text();
            }
        }
        if (!w->toolTip().isEmpty()) {
            t << w->toolTip();
        }
    }
    return t;
}

int main(int argc, char* argv[])
{
    QApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("zshot"));
    app.setOrganizationName(QStringLiteral("zshot"));
    if (argc < 3) {
        out << "usage: config-vi <vi.qm> <vi.ts>\n";
        return 2;
    }
    QTranslator translator;
    if (!translator.load(QString::fromLocal8Bit(argv[1]))) {
        out << "cannot load " << argv[1] << "\n";
        return 2;
    }
    app.installTranslator(&translator);
    const QSet<QString> english =
      englishSources(QString::fromLocal8Bit(argv[2]));

    auto* w = new ConfigWindow();
    w->resize(1000, 760);
    w->show();
    pump(400);

    QSet<QString> seen;
    QStringList all;
    auto* nav = w->findChild<QListWidget*>();
    const int pages = nav ? nav->count() : 1;
    for (int p = 0; p < pages; ++p) {
        if (nav) {
            nav->setCurrentRow(p);
            pump();
        }
        all << texts(w);
    }
    QStringList left;
    for (QString s : all) {
        s = s.trimmed();
        if (s.isEmpty() || seen.contains(s)) {
            continue;
        }
        seen.insert(s);
        if (english.contains(s)) {
            left << s;
        }
    }
    out << seen.size() << " texts on " << pages << " pages, " << left.size()
        << " still in English\n";
    for (const auto& s : left) {
        out << "  english: " << s.left(100).replace('\n', ' ') << "\n";
    }
    out.flush();
    delete w;
    return left.isEmpty() ? 0 : 1;
}
