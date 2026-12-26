// SPDX-License-Identifier: GPL-3.0-or-later

#pragma once

#include "tools/abstracttwopointtool.h"

#include <QPixmap>

// A bitmap pasted from the clipboard onto the screenshot.
class ImageTool : public AbstractTwoPointTool
{
    Q_OBJECT
public:
    explicit ImageTool(QObject* parent = nullptr);

    // Place `image` with its top-left corner at `topLeft`, scaled to `size`
    // (logical pixels).
    void setImage(const QPixmap& image, const QPoint& topLeft, const QSize& size);

    QIcon icon(const QColor& background, bool inEditor) const override;
    QString name() const override;
    QString description() const override;

    CaptureTool* copy(QObject* parent = nullptr) override;
    void process(QPainter& painter, const QPixmap& pixmap) override;
    QRect boundingRect() const override;

protected:
    CaptureTool::Type type() const override;

public slots:
    void pressed(CaptureContext& context) override;

private:
    QPixmap m_image;
};
