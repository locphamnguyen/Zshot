// Pictures of the settings window, the capture overlay (buttons, help box,
// side panel), the launcher and the background editor in one language, plus
// the list of texts that do not fit in their widget.
// usage: ui-language.exe settings|capture <folder with .qm> <language> <out>
// "settings" runs on the normal Windows platform with windows that are never
// shown on screen (real fonts); "capture" needs QT_QPA_PLATFORM=offscreen,
// so that it never takes a picture of the real screen.
// Build and run: tests/harness/README.md
#include "config/configwindow.h"
#include "core/capturerequest.h"
#include "core/flameshot.h"
#include "widgets/backgroundwindow.h"
#include "widgets/capture/capturewidget.h"
#include "widgets/capture/overlaymessage.h"
#include "widgets/capturelauncher.h"
#include "widgets/panel/sidepanelwidget.h"
#include "widgets/panel/utilitypanel.h"
#include <QAbstractButton>
#include <QApplication>
#include <QComboBox>
#include <QDir>
#include <QGroupBox>
#include <QLabel>
#include <QListWidget>
#include <QMessageBox>
#include <QScrollArea>
#include <QScrollBar>
#include <QTabWidget>
#include <QTextStream>
#include <QTimer>
#include <QTranslator>

static QTextStream out(stdout);

static void pump(int ms = 250)
{
    QEventLoop loop;
    QTimer::singleShot(ms, &loop, &QEventLoop::quit);
    loop.exec();
}

// texts wider than the widget that shows them
static void clipped(QWidget* root, const QString& where)
{
    for (auto* w : root->findChildren<QWidget*>()) {
        if (!w->isVisible()) {
            continue;
        }
        QString text;
        if (auto* l = qobject_cast<QLabel*>(w)) {
            if (!l->wordWrap() && l->pixmap().isNull()) {
                text = l->text();
            } else if (l->wordWrap() &&
                       l->height() < l->heightForWidth(l->width())) {
                text = l->text();
                out << "  " << where << ": too low: " << text.left(80) << "\n";
                continue;
            }
        } else if (auto* b = qobject_cast<QAbstractButton*>(w)) {
            text = b->text();
        } else if (auto* c = qobject_cast<QComboBox*>(w)) {
            text = c->currentText();
        }
        if (text.isEmpty()) {
            continue;
        }
        const int need = w->minimumSizeHint().width();
        const QRect inRoot(w->mapTo(root, QPoint(0, 0)), w->size());
        const bool outside = inRoot.right() > root->width();
        if (need > w->width() || outside) {
            out << "  " << where << ": " << (outside ? "outside" : "narrow")
                << " " << w->width() << "/" << need << ": " << text.left(80)
                << "\n";
        }
    }
}

static void picture(QWidget* w, const QString& file, const QString& where)
{
    w->grab().save(file);
    clipped(w, where);
}

static void showHidden(QWidget* w)
{
    if (QGuiApplication::platformName() != "offscreen") {
        w->setAttribute(Qt::WA_DontShowOnScreen);
    }
    w->show();
    pump();
}

static void settings(const QString& dir)
{
    auto* w = new ConfigWindow();
    showHidden(w);
    auto* nav = w->findChild<QListWidget*>();
    for (int page = 0; nav && page < nav->count(); ++page) {
        nav->setCurrentRow(page);
        pump();
        const QString name = QStringLiteral("settings-%1").arg(page);
        picture(w, dir + "/" + name + ".png", name);
        for (auto* tabs : w->findChildren<QTabWidget*>()) {
            if (tabs->count() == nav->count()) {
                continue; // the pages themselves
            }
            for (int t = 1; tabs->isVisible() && t < tabs->count(); ++t) {
                tabs->setCurrentIndex(t);
                pump();
                const QString tab = name + QStringLiteral("-tab%1").arg(t);
                picture(w, dir + "/" + tab + ".png", tab);
            }
        }
        for (auto* area : w->findChildren<QScrollArea*>()) {
            auto* bar = area->verticalScrollBar();
            if (!area->isVisible() || bar->maximum() == 0) {
                continue;
            }
            for (int y = bar->pageStep(), n = 1; n < 8; y += bar->pageStep()) {
                bar->setValue(y);
                pump(100);
                w->grab().save(
                  QStringLiteral("%1/%2-scroll%3.png").arg(dir, name).arg(n++));
                if (bar->value() == bar->maximum()) {
                    break;
                }
            }
        }
    }
    for (auto* combo : w->findChildren<QComboBox*>()) {
        if (combo->findData(QStringLiteral("auto")) >= 0) {
            out << "  language picker: " << combo->currentText() << "\n";
        }
    }

    QMessageBox box(QMessageBox::Question,
                    ConfigWindow::tr("Configuration"),
                    CaptureWidget::tr("Are you sure you want to quit capture?"),
                    QMessageBox::Yes | QMessageBox::No | QMessageBox::Cancel |
                      QMessageBox::Ok);
    showHidden(&box);
    picture(&box, dir + "/buttons.png", "buttons");
    for (auto* b : box.buttons()) {
        out << "  Qt button: " << b->text() << "\n";
    }
    box.close();

    QImage sample(900, 500, QImage::Format_RGB32);
    sample.fill(QColor(230, 235, 240));
    auto* background =
      new BackgroundWindow(QPixmap::fromImage(sample),
                           QRect(0, 0, 900, 500),
                           CaptureRequest(CaptureRequest::GRAPHICAL_MODE),
                           nullptr);
    showHidden(background);
    picture(background, dir + "/background.png", "background");
    delete background;
    delete w;

    auto* launcher = new CaptureLauncher();
    showHidden(launcher);
    picture(launcher, dir + "/launcher.png", "launcher");
    delete launcher;

    // The parts of the capture overlay that show text, with the real fonts:
    // the offscreen platform has no font fallback and draws boxes for many
    // Chinese characters.
    QPixmap shot = QPixmap::fromImage(sample);
    auto* side = new SidePanelWidget(&shot);
    showHidden(side);
    picture(side, dir + "/side-panel.png", "side-panel");
    delete side;

    QWidget area;
    area.resize(700, 300);
    OverlayMessage::init(&area, area.rect());
    OverlayMessage::pushKeyMap(
      { { CaptureWidget::tr("Mouse"),
          CaptureWidget::tr("Select screenshot area") },
        { CaptureWidget::tr("Mouse Wheel"),
          CaptureWidget::tr("Change tool size") },
        { CaptureWidget::tr("Right Click"),
          CaptureWidget::tr("Show color picker") },
        { QStringLiteral("Space"), CaptureWidget::tr("Open side panel") },
        { CaptureWidget::tr("Esc"), CaptureWidget::tr("Exit") } });
    showHidden(&area);
    picture(&area, dir + "/help.png", "help");
}

static void capture(const QString& dir)
{
    Flameshot::instance();
    auto* help =
      new CaptureWidget(CaptureRequest(CaptureRequest::GRAPHICAL_MODE));
    showHidden(help);
    picture(help, dir + "/capture-help.png", "capture-help");
    help->close();
    delete help;
    pump();

    CaptureRequest req(CaptureRequest::GRAPHICAL_MODE);
    req.setInitialSelection(QRect(700, 300, 700, 420));
    auto* w = new CaptureWidget(req);
    showHidden(w);
    if (auto* panel = w->findChild<UtilityPanel*>()) {
        panel->show();
        pump(600);
    }
    picture(w, dir + "/capture-panel.png", "capture-panel");
    w->close();
    delete w;
}

int main(int argc, char* argv[])
{
    QApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("zshot"));
    app.setOrganizationName(QStringLiteral("zshot"));
    app.setApplicationVersion(QStringLiteral("test"));
    QApplication::setStyle("Fusion");
    if (argc < 5) {
        out << "usage: ui-language settings|capture <qm dir> <lang> <out>\n";
        return 2;
    }
    const QString language = argv[3];
    const QString dir = QString::fromLocal8Bit(argv[4]) + "/" + language;
    QDir().mkpath(dir);
    QTranslator translator;
    if (!translator.load("Internationalization_" + language,
                         QString::fromLocal8Bit(argv[2]))) {
        out << "no translation " << language << "\n";
        return 2;
    }
    app.installTranslator(&translator);
    out << language << "\n";
    if (qstrcmp(argv[1], "settings") == 0) {
        settings(dir);
    } else if (QGuiApplication::platformName() == "offscreen") {
        capture(dir);
    } else {
        out << "capture needs QT_QPA_PLATFORM=offscreen\n";
        return 2;
    }
    out.flush();
    return 0;
}
