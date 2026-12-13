// Offscreen harness for issue #16: with a preset selection (--region) the
// help box must not cover the buttons next to the selection; without one it
// still shows; clearing the selection brings it back.
// Linked against the objects of the zshot target (minus main.cpp.obj).
// Build and run: tests/harness/README.md
#include "core/capturerequest.h"
#include "core/flameshot.h"
#include "widgets/capture/capturetoolbutton.h"
#include "widgets/capture/capturewidget.h"
#include "widgets/capture/overlaymessage.h"
#include "widgets/capture/selectionwidget.h"
#include <QApplication>
#include <QDir>
#include <QTextStream>
#include <QTimer>

static QTextStream out(stdout);

static void pump(int ms = 300)
{
    QEventLoop loop;
    QTimer::singleShot(ms, &loop, &QEventLoop::quit);
    loop.exec();
}

struct Result
{
    bool helpVisible = false;
    QRect help;
    int buttons = 0;
    int covered = 0;
};

static Result inspect(CaptureWidget* w, const QString& shot)
{
    Result r;
    auto* om = OverlayMessage::instance();
    r.helpVisible = om && om->isVisible();
    if (r.helpVisible) {
        r.help = QRect(om->mapTo(w, QPoint(0, 0)), om->size());
    }
    for (auto* b : w->findChildren<CaptureToolButton*>()) {
        if (!b->isVisible()) {
            continue;
        }
        r.buttons++;
        QRect g(b->mapTo(w, QPoint(0, 0)), b->size());
        if (r.helpVisible && r.help.intersects(g)) {
            r.covered++;
        }
    }
    w->grab().save(shot);
    return r;
}

static bool runCase(const QString& name,
                    const QRect& region,
                    bool clearAfter,
                    const QString& dir)
{
    CaptureRequest req(CaptureRequest::GRAPHICAL_MODE);
    if (!region.isNull()) {
        req.setInitialSelection(region);
    }
    auto* w = new CaptureWidget(req);
    w->show();
    pump();
    Result r = inspect(w, dir + "/" + name + ".png");
    bool ok;
    if (region.isNull()) {
        ok = r.helpVisible;
    } else {
        ok = r.buttons > 0 && r.covered == 0 && !r.helpVisible;
    }
    out << (ok ? "ok   " : "FAIL ") << name << ": help "
        << (r.helpVisible ? "shown" : "hidden") << ", " << r.buttons
        << " buttons, " << r.covered << " covered by help\n";
    if (clearAfter) {
        auto* sel = w->findChild<SelectionWidget*>();
        sel->hide(); // what clearing the selection does
        pump();
        Result c = inspect(w, dir + "/" + name + "-cleared.png");
        bool ok2 = c.helpVisible;
        out << (ok2 ? "ok   " : "FAIL ") << name
            << " then selection cleared: help "
            << (c.helpVisible ? "shown" : "hidden") << "\n";
        ok = ok && ok2;
    }
    out.flush();
    w->close();
    delete w;
    pump(100);
    return ok;
}

int main(int argc, char* argv[])
{
    QApplication app(argc, argv);
    app.setApplicationName(QStringLiteral("zshot"));
    app.setOrganizationName(QStringLiteral("zshot"));
    const QString dir = argc > 1 ? argv[1] : QStringLiteral(".");
    QDir().mkpath(dir);
    Flameshot::instance();
    bool ok = true;
    ok &= runCase("no-region", QRect(), false, dir);
    ok &=
      runCase("region-600x400+400+300", QRect(400, 300, 600, 400), true, dir);
    ok &=
      runCase("region-center-1200x700", QRect(360, 190, 1200, 700), false, dir);
    out << (ok ? "PASS\n" : "FAILED\n");
    out.flush();
    return ok ? 0 : 1;
}
