/*
    SPDX-FileCopyrightText: 2021-2025 Matin Lotfaliei <matinlotfali@gmail.com>
    SPDX-FileCopyrightText: 2026 Windows Modern contributors
    SPDX-License-Identifier: GPL-3.0-or-later

    Adapted from KDE-Rounded-Corners (https://github.com/matinlotfali/KDE-Rounded-Corners)
    for Windows 11 26H2 Build 26300.9974 compositor fidelity on KWin 6.8+.
*/
#pragma once

#include <QColor>
#include <QMatrix4x4>
#include <QRectF>
#include <QSizeF>
#include <QVector2D>
#include <QVector3D>
#include <QVector4D>

#include <memory>

namespace KWin
{
class ColorDescription;
class GLShader;
class Region;
}

namespace WindowsModern
{

struct WindowCornerUniforms {
    QVector2D expandedSizePx;
    QVector4D frameRectPx;      // (offsetX, offsetY, width, height) in device pixels
    QVector4D cornerRadiusPx;   // (topLeft, topRight, bottomLeft, bottomRight) for KWin sdfRoundedBox
    QColor borderColor;         // straight sRGB + alpha
    float borderThicknessPx = 0.0f;
    float shadowSpreadPx = 0.0f;
    float shadowPeakAlpha = 0.0f;
    float shadowMode = 0.0f;    // 0 = none in FBO, 1 = SSD Aurorae bottom-corner reshape, 2 = CSD preserve exterior
};

struct FramelessShadowUniforms {
    QMatrix4x4 mvp;
    QVector4D frameCenterAndHalfExtentsPx; // (cx, cy, halfW, halfH) in scaled render space
    QVector4D cornerRadiusPx;              // (topLeft, topRight, bottomLeft, bottomRight)
    QVector3D shadowParams;                // (spreadPx, peakAlpha, offsetYPx)
    float windowOpacity = 1.0f;
};

class CornersShaderManager
{
public:
    CornersShaderManager();
    ~CornersShaderManager();

    [[nodiscard]] bool isValid() const;
    [[nodiscard]] KWin::GLShader *windowShader() const;

    void applyWindowUniforms(const WindowCornerUniforms &u) const;
    void drawFramelessShadow(const QRectF &quadLocalScaled,
                             const FramelessShadowUniforms &u,
                             const std::shared_ptr<KWin::ColorDescription> &targetColorspace,
                             const KWin::Region &scissorRegion,
                             bool hardwareClip) const;

private:
    std::unique_ptr<KWin::GLShader> m_windowShader;
    std::unique_ptr<KWin::GLShader> m_shadowShader;

    int m_locExpandedSize = -1;
    int m_locFrameRect = -1;
    int m_locRadius = -1;
    int m_locBorderColor = -1;
    int m_locBorderThickness = -1;
    int m_locShadowParams = -1;

    int m_shadowLocFrameBox = -1;
    int m_shadowLocRadius = -1;
    int m_shadowLocParams = -1;
};

} // namespace WindowsModern
