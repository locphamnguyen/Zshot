// SPDX-License-Identifier: GPL-3.0-or-later

#include "imagetool.h"

#include <QPainter>
#include <algorithm>
#include <cstdlib>

ImageTool::ImageTool(QObject* parent)
  : AbstractTwoPointTool(parent)
{}

void ImageTool::setImage(const QPixmap& image,
                         const QPoint& topLeft,
                         const QSize& size)
{
    m_image = image;
    // points() is read-only for subclasses; drawStart/drawMove set both ends.
    CaptureContext ctx;
    ctx.mousePos = topLeft;
    drawStart(ctx);
    drawMove(topLeft + QPoint(size.width(), size.height()));
}

QIcon ImageTool::icon(const QColor& background, bool inEditor) const
{
    Q_UNUSED(inEditor)
    return QIcon(iconPath(background) + "image.svg");
}

QString ImageTool::name() const
{
    return tr("Image");
}

QString ImageTool::description() const
{
    return tr("Paste an image from the clipboard");
}

CaptureTool::Type ImageTool::type() const
{
    return CaptureTool::TYPE_IMAGE;
}

CaptureTool* ImageTool::copy(QObject* parent)
{
    auto* tool = new ImageTool(parent);
    copyParams(this, tool);
    tool->m_image = m_image;
    return tool;
}

QRect ImageTool::boundingRect() const
{
    if (!isValid()) {
        return {};
    }
    const QPoint a = points().first;
    const QPoint b = points().second;
    return QRect(std::min(a.x(), b.x()),
                 std::min(a.y(), b.y()),
                 std::abs(a.x() - b.x()),
                 std::abs(a.y() - b.y()));
}

void ImageTool::process(QPainter& painter, const QPixmap& pixmap)
{
    Q_UNUSED(pixmap)
    if (m_image.isNull() || !isValid()) {
        return;
    }
    painter.save();
    painter.setRenderHint(QPainter::SmoothPixmapTransform);
    painter.drawPixmap(boundingRect(), m_image);
    painter.restore();
}

void ImageTool::pressed(CaptureContext& context)
{
    Q_UNUSED(context)
}
