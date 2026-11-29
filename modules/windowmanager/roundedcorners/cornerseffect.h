/*
    SPDX-FileCopyrightText: 2021-2025 Matin Lotfaliei <matinlotfali@gmail.com>
    SPDX-FileCopyrightText: 2026 Windows Modern contributors
    SPDX-License-Identifier: GPL-3.0-or-later

    Adapted from KDE-Rounded-Corners (https://github.com/matinlotfali/KDE-Rounded-Corners)
    for Windows 11 26H2 Build 26300.9974 compositor window rounded corners, 1px surface/accent
    border strokes, DirectComposition Mica / AcrylicLuminosity / Smoke materials, and zero-seam
    elevation shadows on KWin 6.8+.
*/
#pragma once

#include "cornersshader.h"

#include <effect/offscreeneffect.h>
#include <scene/borderradius.h>

#include <KConfigWatcher>
#include <QColor>
#include <QHash>
#include <QSet>
#include <QString>
#include <QVector4D>

#include <chrono>
#include <memory>
#include <vector>

namespace KWin
{
class GLFramebuffer;
class GLTexture;
}

namespace WindowsModern
{

struct TrackedWindowState {
    QVector4D targetRadiiDip{8.0f, 8.0f, 8.0f, 8.0f};   // (TL, TR, BL, BR) in logical DIPs
    QVector4D currentRadiiDip{8.0f, 8.0f, 8.0f, 8.0f};  // smoothly animated on tile/maximize transitions
    float targetActiveWeight = 0.0f;                    // 1.0 = active, 0.0 = inactive
    float currentActiveWeight = 0.0f;
    float targetSmokeWeight = 0.0f;                     // 1.0 = dimmed by active modal child (#4D000000)
    float currentSmokeWeight = 0.0f;
    bool redirected = false;
    bool radiusOverridden = false;
    bool hasFramelessShadow = false;
    bool initialized = false;
    KWin::BorderRadius savedBorderRadius;
    KWin::RectF lastShadowRepaintRect;
};

struct TrackedPopupState {
    float radiusDip = 8.0f;
    bool radiusOverridden = false;
    bool hasAnalyticalShadow = false;
    KWin::BorderRadius savedBorderRadius;
    KWin::RectF lastShadowRepaintRect;
};

class WindowsModernCornersEffect : public KWin::OffscreenEffect
{
    Q_OBJECT

public:
    explicit WindowsModernCornersEffect();
    ~WindowsModernCornersEffect() override;

    static bool supported();

    void reconfigure(ReconfigureFlags flags) override;
    bool isActive() const override;
    bool blocksDirectScanout() const override;
    int requestedEffectChainPosition() const override;

    void prePaintScreen(KWin::ScreenPrePaintData &data) override;
    void postPaintScreen() override;
    void prePaintWindow(KWin::RenderView *view, KWin::EffectWindow *w, KWin::WindowPrePaintData &data) override;
    bool drawWindow(const KWin::RenderTarget &renderTarget,
                    const KWin::RenderViewport &viewport,
                    KWin::EffectWindow *w,
                    int mask,
                    const KWin::Region &deviceRegion,
                    KWin::WindowPaintData &data) override;

private Q_SLOTS:
    void handleWindowAdded(KWin::EffectWindow *w);
    void handleWindowClosed(KWin::EffectWindow *w);
    void handleWindowDeleted(KWin::EffectWindow *w);
    void handleWindowActivated(KWin::EffectWindow *w);
    void handleWindowGeometryChanged(KWin::EffectWindow *w);

private:
    void reloadAppearanceTokens();
    void ensureWallpaperTexture();
    bool ensureBackdropScratch(int widthPx, int heightPx);
    void refreshModalSmokeStates();

    bool shouldManageWindow(const KWin::EffectWindow *w) const;
    bool shouldManageShadowlessPopup(const KWin::EffectWindow *w) const;
    bool shouldApplyAcrylicPass(const KWin::EffectWindow *w) const;
    bool hasVisibleWindowOverlappingDock(const KWin::EffectWindow *dock) const;
    void applyPopupForceBlurRole(KWin::EffectWindow *w) const;

    QVector4D computeTargetRadiiDip(const KWin::EffectWindow *w) const;
    bool needsFramelessAnalyticalShadow(const KWin::EffectWindow *w) const;
    KWin::RectF framelessShadowLogicalRect(const KWin::EffectWindow *w) const;

    void syncWindowState(KWin::EffectWindow *w, bool immediate = false);
    void releaseWindowState(KWin::EffectWindow *w);
    void syncPopupState(KWin::EffectWindow *w);
    void releasePopupState(KWin::EffectWindow *w);

    std::vector<KWin::RectF> extractAcrylicCardsLocal(const KWin::EffectWindow *w, int mask) const;
    void renderAcrylicBackdrop(const KWin::RenderTarget &renderTarget,
                               const KWin::RenderViewport &viewport,
                               KWin::EffectWindow *w,
                               int mask,
                               const KWin::Region &deviceRegion,
                               const KWin::WindowPaintData &data);

    std::unique_ptr<CornersShaderManager> m_shaders;
    std::unique_ptr<KWin::GLTexture> m_micaWallpaperTex;
    std::unique_ptr<KWin::GLTexture> m_taskbarWallpaperTex;
    std::unique_ptr<KWin::GLTexture> m_backdropTex;
    std::unique_ptr<KWin::GLFramebuffer> m_backdropFbo;

    KConfigWatcher::Ptr m_globalsWatcher;
    KConfigWatcher::Ptr m_kwinWatcher;
    KConfigWatcher::Ptr m_appletsWatcher;

    QHash<KWin::EffectWindow *, TrackedWindowState> m_windows;
    QHash<KWin::EffectWindow *, TrackedPopupState> m_popups;
    QSet<KWin::EffectWindow *> m_connectedWindows;

    bool m_darkMode = true;
    bool m_transparencyEnabled = true;
    bool m_blurEnabled = true;
    bool m_smokeFallbackEnabled = false;
    bool m_borderUsesAccent = false;
    bool m_taskbarUsesAccent = false;
    bool m_wallpaperDirty = true;
    QString m_cachedWallpaperKey;

    QColor m_activeBorderColor{0x3F, 0x3F, 0x3F, 0xFF};
    QColor m_inactiveBorderColor{0x2A, 0x2A, 0x2A, 0xFF};
    QColor m_activeFrameBaseColor{0x20, 0x20, 0x20, 0xFF};
    QColor m_taskbarAccentColor;

    std::chrono::steady_clock::time_point m_lastTick{};
    bool m_hasTick = false;
};

} // namespace WindowsModern
