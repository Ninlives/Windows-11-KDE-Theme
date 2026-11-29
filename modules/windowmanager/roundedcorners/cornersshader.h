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
class GLTexture;
class Region;
}

namespace WindowsModern
{

struct WindowCornerUniforms {
    QVector2D frameSizePx;        // (frameW, frameH) in scaled render space (position0 origin = frame top-left)
    QVector4D contentsRectPx;     // (clientOffX, clientOffY, clientW, clientH) relative to frame top-left
    QVector4D cornerRadiusPx;     // (topLeft, topRight, bottomLeft, bottomRight) for KWin sdfRoundedBox
    QColor borderColor;           // straight sRGB + alpha
    float borderThicknessPx = 0.0f;
    float shadowSpreadPx = 0.0f;
    float shadowPeakAlpha = 0.0f;
    float shadowMode = 0.0f;      // 0 = none in FBO, 1 = SSD Aurorae reshape, 2 = CSD preserve exterior
    float smokeAlpha = 0.0f;      // 0..0.302 (#4D000000) modal parent dim

    bool micaEnabled = false;
    float micaTintOpacity = 0.80f;
    float micaActiveWeight = 0.0f;
    QColor micaTintColor;         // #202020 (dark) / #F3F3F3 (light) or titlebar accent
    QColor baseFrameColor;        // current Aurorae static titlebar background color
    QVector4D screenUvRect;       // (u0, v0, duPerPx, dvPerPx) mapping position0 -> output wallpaper UV
    KWin::GLTexture *micaTexture = nullptr;
};

struct FramelessShadowUniforms {
    QMatrix4x4 mvp;
    QVector4D frameCenterAndHalfExtentsPx; // (cx, cy, halfW, halfH) in scaled render space
    QVector4D cornerRadiusPx;              // (topLeft, topRight, bottomLeft, bottomRight)
    QVector3D shadowParams;                // (spreadPx, peakAlpha, offsetYPx)
    float windowOpacity = 1.0f;
};

struct AcrylicPassUniforms {
    QMatrix4x4 mvp;
    QVector4D boxCenterAndHalfExtentsPx;   // (cx, cy, halfW, halfH) in render space
    QVector4D cornerRadiusPx;              // (topLeft, topRight, bottomLeft, bottomRight)
    QVector4D uvClampBounds;               // (uMin, vMin, uMax, vMax) clamping GL_LINEAR inside blitted rect
    QColor tintColor;                      // 26H2 straight sRGB TintColor
    float tintOpacity = 0.35f;             // 26H2 linear-light TintOpacity [0..1]
    float luminosityOpacity = 0.96f;       // 26H2 TintLuminosityOpacity
    float noiseStrength = 0.018f;          // 26H2 monochrome Acrylic noise grain
    QColor baseVeilColor;                  // Optional SVG base layer color (Dock panel-background.svg)
    float baseVeilOpacity = 0.0f;          // Optional SVG base layer alpha to algebraically un-blend
    bool backdropIsSrgb = false;           // true when sampling sRGB wallpaper fallback texture
    float opacity = 1.0f;
    KWin::GLTexture *backdropTexture = nullptr;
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
    void drawAcrylicRect(const QRectF &quadRenderSpace,
                         const QVector4D &uvTopLeftBottomRight,
                         const AcrylicPassUniforms &u,
                         const std::shared_ptr<KWin::ColorDescription> &targetColorspace,
                         const KWin::Region &scissorRegion,
                         bool hardwareClip) const;

private:
    std::unique_ptr<KWin::GLShader> m_windowShader;
    std::unique_ptr<KWin::GLShader> m_shadowShader;
    std::unique_ptr<KWin::GLShader> m_acrylicShader;

    int m_locFrameSize = -1;
    int m_locContentsRect = -1;
    int m_locRadius = -1;
    int m_locBorderColor = -1;
    int m_locBorderThickness = -1;
    int m_locShadowParams = -1;
    int m_locSmokeAlpha = -1;
    int m_locMicaSampler = -1;
    int m_locMicaParams = -1;
    int m_locMicaTint = -1;
    int m_locBaseFrameColor = -1;
    int m_locScreenUvRect = -1;

    int m_shadowLocFrameBox = -1;
    int m_shadowLocRadius = -1;
    int m_shadowLocParams = -1;

    int m_acrylicLocBox = -1;
    int m_acrylicLocRadius = -1;
    int m_acrylicLocUvClamp = -1;
    int m_acrylicLocTint = -1;
    int m_acrylicLocParams = -1;
    int m_acrylicLocBaseVeil = -1;
};

} // namespace WindowsModern
