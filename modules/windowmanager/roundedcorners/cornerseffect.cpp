/*
    SPDX-FileCopyrightText: 2021-2025 Matin Lotfaliei <matinlotfali@gmail.com>
    SPDX-FileCopyrightText: 2026 Windows Modern contributors
    SPDX-License-Identifier: GPL-3.0-or-later

    Adapted from KDE-Rounded-Corners (https://github.com/matinlotfali/KDE-Rounded-Corners)
    for Windows 11 26H2 Build 26300.9974 compositor window rounded corners, 1px surface/accent
    border strokes, and non-duplicating elevation shadows on KWin 6.8+.
*/
#include "cornerseffect.h"

#include <core/output.h>
#include <core/pixelgrid.h>
#include <core/rendertarget.h>
#include <core/renderviewport.h>
#include <effect/effecthandler.h>
#include <effect/effectwindow.h>
#include <window.h>

#include <KConfigGroup>
#include <KSharedConfig>

#include <QJsonDocument>
#include <QJsonObject>

#include <epoxy/gl.h>
#include <algorithm>
#include <cmath>

using namespace Qt::StringLiterals;

namespace WindowsModern
{

namespace
{

// Windows 11 26H2 Build 26300.9974 CommonStyles.xbf & DWM geometry constants:
// OverlayCornerRadius = 8 DIP (normal/dialog/CSD/frameless), ControlCornerRadius = 4 DIP (utility).
constexpr float kNormalCornerRadiusDip = 8.0f;
constexpr float kUtilityCornerRadiusDip = 4.0f;
constexpr float kBorderThicknessDip = 1.0f;
constexpr float kShadowSpreadDip = 12.0f;
constexpr float kFramelessShadowOffsetYDip = 2.0f;
constexpr float kActiveShadowPeakAlpha = 0.28f;
constexpr float kInactiveShadowPeakAlpha = 0.16f;
constexpr double kTransitionDurationMs = 120.0;
constexpr double kSnapEdgeToleranceDip = 2.0;

bool radiiAllZero(const QVector4D &r)
{
    return r.x() <= 0.05f && r.y() <= 0.05f && r.z() <= 0.05f && r.w() <= 0.05f;
}

bool radiiNearlyEqual(const QVector4D &a, const QVector4D &b)
{
    return std::abs(a.x() - b.x()) < 0.05f
        && std::abs(a.y() - b.y()) < 0.05f
        && std::abs(a.z() - b.z()) < 0.05f
        && std::abs(a.w() - b.w()) < 0.05f;
}

QColor lerpColor(const QColor &a, const QColor &b, float t)
{
    const float clamped = std::clamp(t, 0.0f, 1.0f);
    return QColor::fromRgbF(
        float(a.redF() + (b.redF() - a.redF()) * clamped),
        float(a.greenF() + (b.greenF() - a.greenF()) * clamped),
        float(a.blueF() + (b.blueF() - a.blueF()) * clamped),
        float(a.alphaF() + (b.alphaF() - a.alphaF()) * clamped));
}

QColor parseConfigColor(const QString &raw)
{
    const QString trimmed = raw.trimmed();
    if (trimmed.isEmpty()) {
        return {};
    }
    if (trimmed.startsWith(u'#')) {
        const QColor c(trimmed);
        return c.isValid() ? c : QColor();
    }
    const QStringList parts = trimmed.split(u',');
    if (parts.size() >= 3) {
        bool okR = false;
        bool okG = false;
        bool okB = false;
        const int r = parts[0].trimmed().toInt(&okR);
        const int g = parts[1].trimmed().toInt(&okG);
        const int b = parts[2].trimmed().toInt(&okB);
        int a = 255;
        if (parts.size() >= 4) {
            bool okA = false;
            const int parsedA = parts[3].trimmed().toInt(&okA);
            if (okA) {
                a = parsedA;
            }
        }
        if (okR && okG && okB) {
            return QColor(std::clamp(r, 0, 255),
                          std::clamp(g, 0, 255),
                          std::clamp(b, 0, 255),
                          std::clamp(a, 0, 255));
        }
    }
    return {};
}

} // namespace

bool WindowsModernCornersEffect::supported()
{
    return KWin::effects
        && KWin::effects->isOpenGLCompositing()
        && KWin::OffscreenEffect::supported();
}

WindowsModernCornersEffect::WindowsModernCornersEffect()
{
    m_shaders = std::make_unique<CornersShaderManager>();
    reloadAppearanceTokens();

    auto globals = KSharedConfig::openConfig(QStringLiteral("kdeglobals"), KConfig::NoGlobals);
    m_globalsWatcher = KConfigWatcher::create(globals);
    connect(m_globalsWatcher.data(),
            &KConfigWatcher::configChanged,
            this,
            [this](const KConfigGroup &group, const QByteArrayList &) {
                const QString name = group.name();
                if (name == u"General"_s
                    || name == u"WM"_s
                    || name == u"WindowsModernAccent"_s
                    || name.startsWith(u"Colors:"_s)) {
                    reloadAppearanceTokens();
                    if (KWin::effects) {
                        KWin::effects->addRepaintFull();
                    }
                }
            });

    if (!KWin::effects || !m_shaders->isValid()) {
        return;
    }

    connect(KWin::effects, &KWin::EffectsHandler::windowAdded,
            this, &WindowsModernCornersEffect::handleWindowAdded);
    connect(KWin::effects, &KWin::EffectsHandler::windowClosed,
            this, &WindowsModernCornersEffect::handleWindowClosed);
    connect(KWin::effects, &KWin::EffectsHandler::windowDeleted,
            this, &WindowsModernCornersEffect::handleWindowDeleted);
    connect(KWin::effects, &KWin::EffectsHandler::windowActivated,
            this, &WindowsModernCornersEffect::handleWindowActivated);

    const auto existing = KWin::effects->stackingOrder();
    for (KWin::EffectWindow *w : existing) {
        handleWindowAdded(w);
    }
}

WindowsModernCornersEffect::~WindowsModernCornersEffect()
{
    const auto keys = m_windows.keys();
    for (KWin::EffectWindow *w : keys) {
        releaseWindowState(w);
    }
    m_windows.clear();
}

void WindowsModernCornersEffect::reconfigure(ReconfigureFlags flags)
{
    KWin::OffscreenEffect::reconfigure(flags);
    reloadAppearanceTokens();
    const auto keys = m_windows.keys();
    for (KWin::EffectWindow *w : keys) {
        syncWindowState(w, false);
    }
    if (KWin::effects) {
        KWin::effects->addRepaintFull();
    }
}

bool WindowsModernCornersEffect::isActive() const
{
    return m_shaders && m_shaders->isValid()
        && KWin::effects
        && !KWin::effects->isScreenLocked();
}

bool WindowsModernCornersEffect::blocksDirectScanout() const
{
    // Fullscreen windows are immediately unredirected so KWin's DRM/KMS backend
    // can engage zero-copy direct scanout on NVIDIA / AMD / Intel Wayland.
    return false;
}

int WindowsModernCornersEffect::requestedEffectChainPosition() const
{
    // Run after Blur (20) & Contrast (25) and before screen-wide zoom/overview transforms.
    return 75;
}

void WindowsModernCornersEffect::reloadAppearanceTokens()
{
    auto globals = KSharedConfig::openConfig(QStringLiteral("kdeglobals"), KConfig::CascadeConfig);
    const KConfigGroup general(globals, QStringLiteral("General"));
    const QString scheme = general.readEntry(QStringLiteral("ColorScheme"), QString());

    if (scheme.contains(u"Light"_s, Qt::CaseInsensitive)) {
        m_darkMode = false;
    } else if (scheme.contains(u"Dark"_s, Qt::CaseInsensitive)) {
        m_darkMode = true;
    } else {
        const KConfigGroup winColors(globals, QStringLiteral("Colors:Window"));
        const QColor bg = parseConfigColor(winColors.readEntry(QStringLiteral("BackgroundNormal"), QString()));
        m_darkMode = !bg.isValid() || bg.lightness() < 128;
    }

    // Exact Windows 11 26H2 neutral window frame strokes (shared with core/materials/window-frames.py).
    const QColor neutralActive = m_darkMode ? QColor(0x3F, 0x3F, 0x3F, 0xFF)
                                            : QColor(0xE5, 0xE5, 0xE5, 0xFF);
    m_inactiveBorderColor = m_darkMode ? QColor(0x2A, 0x2A, 0x2A, 0xFF)
                                       : QColor(0xD5, 0xD5, 0xD5, 0xFF);

    const KConfigGroup wmAccent(globals, QStringLiteral("WindowsModernAccent"));
    m_borderUsesAccent = wmAccent.readEntry(QStringLiteral("ShowAccentOnTitleBarsAndBorders"), false)
        || wmAccent.readEntry(QStringLiteral("BorderAccent"), false);

    QColor accentColor;
    if (m_borderUsesAccent) {
        const QJsonObject paletteObj = QJsonDocument::fromJson(
            wmAccent.readEntry(QStringLiteral("Palette"), QString()).toUtf8()).object();
        accentColor = parseConfigColor(paletteObj.value(u"accent"_s).toString());
        if (!accentColor.isValid()) {
            accentColor = parseConfigColor(general.readEntry(QStringLiteral("AccentColor"), QString()));
        }
        if (!accentColor.isValid()) {
            const KConfigGroup selColors(globals, QStringLiteral("Colors:Selection"));
            accentColor = parseConfigColor(selColors.readEntry(QStringLiteral("BackgroundNormal"), QString()));
        }
    }

    m_activeBorderColor = (m_borderUsesAccent && accentColor.isValid()) ? accentColor : neutralActive;
}

bool WindowsModernCornersEffect::shouldManageWindow(const KWin::EffectWindow *w) const
{
    if (!w || !w->isManaged()) {
        return false;
    }

    // Requirement 7: Strictly exclude taskbar/docks, desktop, lock screen, splash,
    // OSD, notifications, applet popups (Start, Search, Quick Settings, Notification Center),
    // context/dropdown/popup menus, tooltips, comboboxes, DND icons, input methods, and outlines.
    if (w->isDesktop()
        || w->isDock()
        || w->isSplash()
        || w->isLockScreen()
        || w->isOutline()
        || w->isOnScreenDisplay()
        || w->isNotification()
        || w->isCriticalNotification()
        || w->isAppletPopup()
        || w->isPopupWindow()
        || w->isPopupMenu()
        || w->isDropdownMenu()
        || w->isMenu()
        || w->isTooltip()
        || w->isComboBox()
        || w->isDNDIcon()
        || w->isInputMethod()) {
        return false;
    }

    const QString cls = w->windowClass().toLower();
    if (cls.contains(u"kscreenlocker"_s)
        || cls.contains(u"ksplash"_s)
        || cls.contains(u"xwaylandvideobridge"_s)) {
        return false;
    }

    // Exclude frameless plasmashell/kwin shell overlays (Start, Win+V, Win+R, Alt+Tab, Task View,
    // Snap Assist/SnapBar) while keeping decorated normal/dialog windows such as Desktop Settings.
    if ((cls.contains(u"plasmashell"_s) || cls.contains(u"org.kde.kwin"_s)) && !w->hasDecoration()) {
        return false;
    }

    if (!w->isNormalWindow() && !w->isDialog() && !w->isUtility() && !w->isToolbar()) {
        return false;
    }

    const KWin::RectF fg = w->frameGeometry();
    if (fg.width() < 32.0 || fg.height() < 32.0) {
        return false;
    }

    return true;
}

QVector4D WindowsModernCornersEffect::computeTargetRadiiDip(const KWin::EffectWindow *w) const
{
    if (!w || w->isFullScreen()) {
        return QVector4D(0.0f, 0.0f, 0.0f, 0.0f);
    }

    const KWin::Window *kw = w->window();
    if (kw) {
        if (kw->maximizeMode() == KWin::MaximizeFull) {
            return QVector4D(0.0f, 0.0f, 0.0f, 0.0f);
        }
        // Native Aero Snap / QuickTile or KWin custom tile: flatten corners to 0 DIP.
        if (kw->quickTileMode() != KWin::QuickTileMode(KWin::QuickTileFlag::None)
            || kw->tile() != nullptr) {
            return QVector4D(0.0f, 0.0f, 0.0f, 0.0f);
        }
    }

    const float baseRadius = (w->isUtility() || w->isToolbar())
        ? kUtilityCornerRadiusDip
        : kNormalCornerRadiusDip;

    float tl = baseRadius;
    float tr = baseRadius;
    float bl = baseRadius;
    float br = baseRadius;

    if (kw) {
        if (kw->maximizeMode() & KWin::MaximizeVertical) {
            tl = tr = bl = br = 0.0f;
            return QVector4D(0.0f, 0.0f, 0.0f, 0.0f);
        }
        if (kw->maximizeMode() & KWin::MaximizeHorizontal) {
            tl = tr = bl = br = 0.0f;
            return QVector4D(0.0f, 0.0f, 0.0f, 0.0f);
        }
    }

    // Snap Layouts places tiled zones via explicit frameGeometry without a KWin::Tile.
    // When not actively being dragged by the user, if a window's frame sits flush against
    // at least two edges of its screen work-area (e.g. 2-col, 3-col middle zone, or quadrant),
    // treat it as snapped and flatten its corners just like Windows 11 26H2 Snap Groups.
    if (!w->isUserMove() && KWin::effects) {
        const KWin::RectF fg = w->frameGeometry();
        const KWin::RectF work = KWin::effects->clientArea(KWin::MaximizeArea, w);
        if (work.width() > 0.0 && work.height() > 0.0) {
            const bool flushLeft = std::abs(fg.left() - work.left()) <= kSnapEdgeToleranceDip;
            const bool flushRight = std::abs(fg.right() - work.right()) <= kSnapEdgeToleranceDip;
            const bool flushTop = std::abs(fg.top() - work.top()) <= kSnapEdgeToleranceDip;
            const bool flushBottom = std::abs(fg.bottom() - work.bottom()) <= kSnapEdgeToleranceDip;
            const int flushCount = int(flushLeft) + int(flushRight) + int(flushTop) + int(flushBottom);
            if (flushCount >= 2) {
                return QVector4D(0.0f, 0.0f, 0.0f, 0.0f);
            }
        }
    }

    return QVector4D(tl, tr, bl, br);
}

bool WindowsModernCornersEffect::needsFramelessAnalyticalShadow(const KWin::EffectWindow *w) const
{
    if (!w || w->hasDecoration() || w->isFullScreen()) {
        return false;
    }
    if (const KWin::Window *kw = w->window()) {
        if (kw->shadow() != nullptr) {
            return false;
        }
    }
    const KWin::RectF fg = w->frameGeometry();
    const KWin::RectF eg = w->expandedGeometry();
    const bool hasExteriorMargin =
        (fg.left() - eg.left()) > 1.5
        || (eg.right() - fg.right()) > 1.5
        || (fg.top() - eg.top()) > 1.5
        || (eg.bottom() - fg.bottom()) > 1.5;
    return !hasExteriorMargin;
}

KWin::RectF WindowsModernCornersEffect::framelessShadowLogicalRect(const KWin::EffectWindow *w) const
{
    const KWin::RectF fg = w->frameGeometry();
    const double pad = double(kShadowSpreadDip) + 2.0;
    const double offY = double(kFramelessShadowOffsetYDip);
    return fg.adjusted(-pad, -(pad - offY), pad, pad + offY);
}

void WindowsModernCornersEffect::syncWindowState(KWin::EffectWindow *w, bool immediate)
{
    if (!w || w->isDeleted()) {
        return;
    }
    if (!shouldManageWindow(w)) {
        if (m_windows.contains(w)) {
            releaseWindowState(w);
            m_windows.remove(w);
        }
        return;
    }

    TrackedWindowState &state = m_windows[w];
    const QVector4D desiredRadii = computeTargetRadiiDip(w);
    const float desiredActive = (KWin::effects && KWin::effects->activeWindow() == w) ? 1.0f : 0.0f;
    const bool animDisabled = !KWin::effects
        || !KWin::effects->animationsSupported()
        || KWin::effects->animationTimeFactor() <= 0.0;

    state.targetRadiiDip = desiredRadii;
    state.targetActiveWeight = desiredActive;
    if (!state.initialized || immediate || animDisabled) {
        state.currentRadiiDip = desiredRadii;
        state.currentActiveWeight = desiredActive;
        state.initialized = true;
    }

    const bool wantRedirect = !w->isFullScreen()
        && (!radiiAllZero(state.targetRadiiDip) || !radiiAllZero(state.currentRadiiDip));

    KWin::Window *kw = w->window();
    if (wantRedirect) {
        if (!state.redirected) {
            redirect(w);
            setShader(w, m_shaders->windowShader());
            state.redirected = true;
        }
        if (kw) {
            if (!state.radiusOverridden) {
                state.savedBorderRadius = kw->borderRadius();
                state.radiusOverridden = true;
            }
            // Note KWin::BorderRadius parameter order is clockwise (TL, TR, BR, BL),
            // whereas currentRadiiDip stores sdfRoundedBox order (TL, TR, BL, BR).
            const KWin::BorderRadius br(state.currentRadiiDip.x(),
                                        state.currentRadiiDip.y(),
                                        state.currentRadiiDip.w(),
                                        state.currentRadiiDip.z());
            if (kw->borderRadius() != br) {
                kw->setBorderRadius(br);
            }
        }
    } else {
        if (state.redirected) {
            unredirect(w);
            state.redirected = false;
        }
        if (kw && state.radiusOverridden) {
            kw->setBorderRadius(KWin::BorderRadius());
        }
    }

    const bool wantFramelessShadow = wantRedirect && needsFramelessAnalyticalShadow(w);
    if (state.hasFramelessShadow && !wantFramelessShadow && KWin::effects && !state.lastShadowRepaintRect.isEmpty()) {
        KWin::effects->addRepaint(state.lastShadowRepaintRect);
        state.lastShadowRepaintRect = KWin::RectF();
    }
    state.hasFramelessShadow = wantFramelessShadow;
}

void WindowsModernCornersEffect::releaseWindowState(KWin::EffectWindow *w)
{
    auto it = m_windows.find(w);
    if (it == m_windows.end()) {
        return;
    }
    if (it->redirected && w) {
        unredirect(w);
        it->redirected = false;
    }
    if (it->radiusOverridden && w && !w->isDeleted()) {
        if (KWin::Window *kw = w->window()) {
            kw->setBorderRadius(it->savedBorderRadius);
        }
        it->radiusOverridden = false;
    }
    if (it->hasFramelessShadow && KWin::effects && !it->lastShadowRepaintRect.isEmpty()) {
        KWin::effects->addRepaint(it->lastShadowRepaintRect);
    }
}

void WindowsModernCornersEffect::handleWindowAdded(KWin::EffectWindow *w)
{
    if (!w) {
        return;
    }
    if (!m_connectedWindows.contains(w)) {
        m_connectedWindows.insert(w);
        connect(w, &KWin::EffectWindow::windowFullScreenChanged,
                this, &WindowsModernCornersEffect::handleWindowGeometryChanged, Qt::UniqueConnection);
        connect(w, &KWin::EffectWindow::windowMaximizedStateChanged,
                this, [this](KWin::EffectWindow *win, bool, bool) { handleWindowGeometryChanged(win); });
        connect(w, &KWin::EffectWindow::windowFrameGeometryChanged,
                this, [this](KWin::EffectWindow *win, const KWin::RectF &) { handleWindowGeometryChanged(win); });
        connect(w, &KWin::EffectWindow::windowExpandedGeometryChanged,
                this, &WindowsModernCornersEffect::handleWindowGeometryChanged, Qt::UniqueConnection);
        connect(w, &KWin::EffectWindow::windowDecorationChanged,
                this, &WindowsModernCornersEffect::handleWindowGeometryChanged, Qt::UniqueConnection);
        connect(w, &KWin::EffectWindow::windowFinishUserMovedResized,
                this, &WindowsModernCornersEffect::handleWindowGeometryChanged, Qt::UniqueConnection);
        connect(w, &KWin::EffectWindow::windowStartUserMovedResized,
                this, &WindowsModernCornersEffect::handleWindowGeometryChanged, Qt::UniqueConnection);

        if (KWin::Window *kw = w->window()) {
            connect(kw, &KWin::Window::quickTileModeChanged,
                    this, [this, w]() { handleWindowGeometryChanged(w); });
        }
    }

    syncWindowState(w, true);
}

void WindowsModernCornersEffect::handleWindowClosed(KWin::EffectWindow *w)
{
    if (!w) {
        return;
    }
    auto it = m_windows.find(w);
    if (it != m_windows.end() && it->hasFramelessShadow && KWin::effects && !it->lastShadowRepaintRect.isEmpty()) {
        KWin::effects->addRepaint(it->lastShadowRepaintRect);
    }
}

void WindowsModernCornersEffect::handleWindowDeleted(KWin::EffectWindow *w)
{
    m_connectedWindows.remove(w);
    auto it = m_windows.find(w);
    if (it != m_windows.end()) {
        if (it->hasFramelessShadow && KWin::effects && !it->lastShadowRepaintRect.isEmpty()) {
            KWin::effects->addRepaint(it->lastShadowRepaintRect);
        }
        m_windows.erase(it);
    }
}

void WindowsModernCornersEffect::handleWindowActivated(KWin::EffectWindow *active)
{
    for (auto it = m_windows.begin(); it != m_windows.end(); ++it) {
        KWin::EffectWindow *w = it.key();
        if (!w || w->isDeleted()) {
            continue;
        }
        const float wanted = (w == active) ? 1.0f : 0.0f;
        if (std::abs(it->targetActiveWeight - wanted) > 0.01f) {
            syncWindowState(w, false);
            if (it->hasFramelessShadow && KWin::effects) {
                KWin::effects->addRepaint(framelessShadowLogicalRect(w));
            } else {
                w->addRepaintFull();
            }
        }
    }
}

void WindowsModernCornersEffect::handleWindowGeometryChanged(KWin::EffectWindow *w)
{
    if (!w || w->isDeleted()) {
        return;
    }
    const auto prevIt = m_windows.constFind(w);
    const KWin::RectF prevShadowRect = (prevIt != m_windows.constEnd() && prevIt->hasFramelessShadow)
        ? prevIt->lastShadowRepaintRect
        : KWin::RectF();
    const QVector4D prevTarget = (prevIt != m_windows.constEnd()) ? prevIt->targetRadiiDip : QVector4D();

    syncWindowState(w, false);

    const auto nextIt = m_windows.constFind(w);
    if (!prevShadowRect.isEmpty() && KWin::effects) {
        KWin::effects->addRepaint(prevShadowRect);
    }
    if (nextIt != m_windows.constEnd()) {
        if (nextIt->hasFramelessShadow && KWin::effects) {
            const KWin::RectF curShadow = framelessShadowLogicalRect(w);
            if (curShadow != prevShadowRect) {
                KWin::effects->addRepaint(curShadow);
            }
        }
        if (!radiiNearlyEqual(prevTarget, nextIt->targetRadiiDip)) {
            w->addRepaintFull();
        }
    }
}

void WindowsModernCornersEffect::prePaintScreen(KWin::ScreenPrePaintData &data)
{
    const auto now = std::chrono::steady_clock::now();
    double dtMs = 16.0;
    if (m_hasTick) {
        dtMs = std::chrono::duration<double, std::milli>(now - m_lastTick).count();
        dtMs = std::clamp(dtMs, 0.5, 100.0);
    }
    m_lastTick = now;

    const double factor = KWin::effects ? KWin::effects->animationTimeFactor() : 1.0;
    const double durationMs = kTransitionDurationMs * std::max(0.0, factor);
    bool anyAnimating = false;

    for (auto it = m_windows.begin(); it != m_windows.end(); ++it) {
        KWin::EffectWindow *w = it.key();
        if (!w || w->isDeleted() || !w->isVisible()) {
            continue;
        }

        const bool radiiDiff = !radiiNearlyEqual(it->currentRadiiDip, it->targetRadiiDip);
        const bool activeDiff = std::abs(it->currentActiveWeight - it->targetActiveWeight) > 0.01f;
        if (radiiDiff || activeDiff) {
            if (durationMs <= 1.0) {
                it->currentRadiiDip = it->targetRadiiDip;
                it->currentActiveWeight = it->targetActiveWeight;
            } else {
                const float step = float(std::min(1.0, dtMs / durationMs));
                it->currentRadiiDip += (it->targetRadiiDip - it->currentRadiiDip) * step;
                it->currentActiveWeight += (it->targetActiveWeight - it->currentActiveWeight) * step;
                if (radiiNearlyEqual(it->currentRadiiDip, it->targetRadiiDip)) {
                    it->currentRadiiDip = it->targetRadiiDip;
                }
                if (std::abs(it->currentActiveWeight - it->targetActiveWeight) <= 0.01f) {
                    it->currentActiveWeight = it->targetActiveWeight;
                }
            }

            syncWindowState(w, false);

            const bool stillAnimating = !radiiNearlyEqual(it->currentRadiiDip, it->targetRadiiDip)
                || std::abs(it->currentActiveWeight - it->targetActiveWeight) > 0.01f;
            if (stillAnimating) {
                anyAnimating = true;
                if (it->hasFramelessShadow && KWin::effects) {
                    KWin::effects->addRepaint(framelessShadowLogicalRect(w));
                } else {
                    w->addRepaintFull();
                }
            }
        }

        // Expand damaged screen region to cover exterior shadow of shadowless frameless windows
        // ONLY when the current frame damages the window's border/corner/exterior ring (never on
        // interior-only cursor blinks or text updates, and zero idle repaints).
        if (it->redirected && it->hasFramelessShadow && !radiiAllZero(it->currentRadiiDip)) {
            const KWin::RectF shadowRect = framelessShadowLogicalRect(w);
            it->lastShadowRepaintRect = shadowRect;
            const KWin::Rect aligned = shadowRect.toAlignedRect();
            if (!data.paint.isEmpty() && data.paint.intersects(aligned)) {
                const double maxR = double(std::max({it->currentRadiiDip.x(),
                                                     it->currentRadiiDip.y(),
                                                     it->currentRadiiDip.z(),
                                                     it->currentRadiiDip.w()}));
                const double inset = maxR + 2.0;
                const KWin::RectF fg = w->frameGeometry();
                const KWin::Rect interiorSafe = (fg.width() > 2.0 * inset && fg.height() > 2.0 * inset)
                    ? fg.adjusted(inset, inset, -inset, -inset).toRect()
                    : KWin::Rect();
                const KWin::Region ringRegion = interiorSafe.isEmpty()
                    ? KWin::Region(aligned)
                    : (KWin::Region(aligned) - interiorSafe);
                if (data.paint.intersects(ringRegion)) {
                    data.paint += ringRegion;
                }
            }
        }
    }

    m_hasTick = anyAnimating;
    KWin::OffscreenEffect::prePaintScreen(data);
    m_currentScreenPaint = data.paint;
}

void WindowsModernCornersEffect::postPaintScreen()
{
    m_currentScreenPaint = KWin::Region();
    KWin::OffscreenEffect::postPaintScreen();
}

void WindowsModernCornersEffect::prePaintWindow(KWin::RenderView *view,
                                                KWin::EffectWindow *w,
                                                KWin::WindowPrePaintData &data)
{
    auto it = m_windows.constFind(w);
    if (it != m_windows.constEnd() && it->redirected && !radiiAllZero(it->currentRadiiDip)) {
        // Ensure KWin enables premultiplied alpha blending and paints background behind the
        // rounded corners. Maximized and fullscreen windows are unredirected above, keeping
        // full-screen opaque occlusion culling and direct scanout intact.
        data.setTranslucent();
    }
    KWin::effects->prePaintWindow(view, w, data);
}

bool WindowsModernCornersEffect::drawWindow(const KWin::RenderTarget &renderTarget,
                                            const KWin::RenderViewport &viewport,
                                            KWin::EffectWindow *w,
                                            int mask,
                                            const KWin::Region &deviceRegion,
                                            KWin::WindowPaintData &data)
{
    auto it = m_windows.find(w);
    if (it == m_windows.end() || !it->redirected || !m_shaders || !m_shaders->isValid()) {
        return KWin::OffscreenEffect::drawWindow(renderTarget, viewport, w, mask, deviceRegion, data);
    }

    const double scale = viewport.scale();
    const KWin::RectF snappedFrame = KWin::snapToPixels(w->frameGeometry(), scale);
    const KWin::RectF snappedExpanded = KWin::snapToPixels(w->expandedGeometry(), scale);

    const float frameW = float(std::max(1.0, snappedFrame.width() * scale));
    const float frameH = float(std::max(1.0, snappedFrame.height() * scale));
    const float expW = float(std::max(1.0, snappedExpanded.width() * scale));
    const float expH = float(std::max(1.0, snappedExpanded.height() * scale));
    const float offsetX = float((snappedFrame.x() - snappedExpanded.x()) * scale);
    const float offsetY = float((snappedFrame.y() - snappedExpanded.y()) * scale);

    const float maxRadiusPx = 0.5f * std::min(frameW, frameH);
    const QVector4D radiusPx(
        std::min(float(it->currentRadiiDip.x() * scale), maxRadiusPx),
        std::min(float(it->currentRadiiDip.y() * scale), maxRadiusPx),
        std::min(float(it->currentRadiiDip.z() * scale), maxRadiusPx),
        std::min(float(it->currentRadiiDip.w() * scale), maxRadiusPx));

    const float activeT = std::clamp(it->currentActiveWeight, 0.0f, 1.0f);
    const float shadowPeak = kInactiveShadowPeakAlpha
        + (kActiveShadowPeakAlpha - kInactiveShadowPeakAlpha) * activeT;
    const float shadowSpreadPx = float(kShadowSpreadDip * scale);

    // 1. For completely shadowless frameless windows, render the analytical Windows 11 26H2
    //    rounded elevation shadow behind the window before OffscreenEffect draws the window texture.
    //    Uses the exact same window-local MVP transform and hardware scissor clipping as KWin's
    //    OffscreenData::paint so partial screen repaints and window animations stay 1:1 aligned.
    if (it->hasFramelessShadow && !radiiAllZero(radiusPx)) {
        const double padPx = (double(kShadowSpreadDip) + 2.0) * scale;
        const double offYPx = double(kFramelessShadowOffsetYDip) * scale;
        const QRectF quadLocalScaled(-padPx,
                                     -(padPx - offYPx),
                                     double(frameW) + 2.0 * padPx,
                                     double(frameH) + 2.0 * padPx);

        QMatrix4x4 mvp = viewport.projectionMatrix();
        mvp.translate(float(std::round(w->x() * scale)), float(std::round(w->y() * scale)));
        mvp *= data.toMatrix(scale);

        FramelessShadowUniforms su;
        su.mvp = mvp;
        su.frameCenterAndHalfExtentsPx = QVector4D(
            0.5f * frameW,
            0.5f * frameH,
            0.5f * frameW,
            0.5f * frameH);
        su.cornerRadiusPx = radiusPx;
        su.shadowParams = QVector3D(shadowSpreadPx, shadowPeak, float(offYPx));
        su.windowOpacity = float(w->opacity() * data.opacity());

        const bool clip = (deviceRegion != KWin::Region::infinite()) && !m_currentScreenPaint.isEmpty();
        const KWin::Region scissorRegion = clip
            ? viewport.transform().map(viewport.mapToDeviceCoordinatesAligned(m_currentScreenPaint),
                                       renderTarget.transformedSize())
            : KWin::Region();

        m_shaders->drawFramelessShadow(quadLocalScaled, su, renderTarget.colorDescription(), scissorRegion, clip);
    }

    // 2. Configure per-window uniforms for OffscreenEffect's textured rounded-corner + 1px border pass.
    WindowCornerUniforms wu;
    wu.expandedSizePx = QVector2D(expW, expH);
    wu.frameRectPx = QVector4D(offsetX, offsetY, frameW, frameH);
    wu.cornerRadiusPx = radiusPx;
    wu.borderColor = lerpColor(m_inactiveBorderColor, m_activeBorderColor, activeT);
    wu.borderThicknessPx = radiiAllZero(radiusPx) ? 0.0f : float(std::max(1.0, std::round(kBorderThicknessDip * scale)));
    wu.shadowSpreadPx = shadowSpreadPx;
    wu.shadowPeakAlpha = shadowPeak;
    if (w->hasDecoration()) {
        wu.shadowMode = 1.0f;
    } else if (!it->hasFramelessShadow) {
        wu.shadowMode = 2.0f;
    } else {
        wu.shadowMode = 0.0f;
    }

    m_shaders->applyWindowUniforms(wu);

    const GLboolean blendWasEnabled = glIsEnabled(GL_BLEND);
    if (!blendWasEnabled) {
        glEnable(GL_BLEND);
        glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA);
    }

    const bool ok = KWin::OffscreenEffect::drawWindow(renderTarget, viewport, w, mask, deviceRegion, data);

    if (!blendWasEnabled) {
        glDisable(GL_BLEND);
    }
    return ok;
}

} // namespace WindowsModern
