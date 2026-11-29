/*
    SPDX-FileCopyrightText: 2021-2025 Matin Lotfaliei <matinlotfali@gmail.com>
    SPDX-FileCopyrightText: 2026 Windows Modern contributors
    SPDX-License-Identifier: GPL-3.0-or-later

    Adapted from KDE-Rounded-Corners (https://github.com/matinlotfali/KDE-Rounded-Corners)
    for Windows 11 26H2 Build 26300.9974 compositor window rounded corners, 1px surface/accent
    border strokes, DirectComposition Mica / AcrylicLuminosity / Smoke materials, and zero-seam
    elevation shadows on KWin 6.8+.
*/
#include "cornerseffect.h"

#include <core/output.h>
#include <core/pixelgrid.h>
#include <core/rendertarget.h>
#include <core/renderviewport.h>
#include <effect/effecthandler.h>
#include <effect/effectwindow.h>
#include <opengl/glframebuffer.h>
#include <opengl/gltexture.h>
#include <wayland/surface.h>
#include <window.h>

#include <KConfigGroup>
#include <KSharedConfig>

#include <QDir>
#include <QFileInfo>
#include <QImage>
#include <QImageReader>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QPainter>
#include <QStandardPaths>
#include <QUrl>

#include <epoxy/gl.h>
#include <algorithm>
#include <cmath>
#include <cstdint>

using namespace Qt::StringLiterals;

namespace WindowsModern
{

namespace
{

// Windows 11 26H2 Build 26300.9974 CommonStyles.xbf, 21h1_themeresources.xbf & DWM constants:
// OverlayCornerRadius = 8 DIP (normal/dialog/CSD/frameless/menus/flyouts), ControlCornerRadius = 4 DIP (utility).
constexpr float kNormalCornerRadiusDip = 8.0f;
constexpr float kUtilityCornerRadiusDip = 4.0f;
constexpr float kKvantumTooltipRadiusDip = 6.0f;
constexpr float kPlasmaTooltipRadiusDip = 4.0f;
constexpr float kBorderThicknessDip = 1.0f;
constexpr float kShadowSpreadDip = 12.0f;
constexpr float kFramelessShadowOffsetYDip = 2.0f;
constexpr float kActiveShadowPeakAlpha = 0.28f;
constexpr float kInactiveShadowPeakAlpha = 0.16f;
constexpr float kPopupShadowPeakAlpha = 0.22f;
constexpr float kSmokeDimPeakAlpha = float(0x4D) / 255.0f; // 26H2 SmokeFillColorDefault #4D000000
constexpr double kTransitionDurationMs = 120.0;
constexpr double kSnapEdgeToleranceDip = 2.0;
constexpr int kMicaTextureWidth = 256;
constexpr int kMicaTextureHeight = 160;
constexpr int kMicaBlurRadius = 28;
constexpr int kTaskbarTextureWidth = 320;
constexpr int kTaskbarTextureHeight = 200;
constexpr int kTaskbarBlurRadius = 8;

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

bool transparencyMarkerDisabled()
{
    const QString dataHome = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    if (!dataHome.isEmpty() && QFileInfo::exists(dataHome + u"/windows-modern/transparency-off"_s)) {
        return true;
    }
    const QString home = QDir::homePath();
    return !home.isEmpty() && QFileInfo::exists(home + u"/.local/share/windows-modern/transparency-off"_s);
}

bool isSupportedImageFile(const QString &path)
{
    const QFileInfo info(path);
    if (!info.isFile()) {
        return false;
    }
    const QString ext = info.suffix().toLower();
    return ext == u"jpg"_s || ext == u"jpeg"_s || ext == u"png"_s
        || ext == u"webp"_s || ext == u"bmp"_s;
}

QString resolveWallpaperFromCandidate(const QString &raw, bool darkMode)
{
    QString cleaned = raw.trimmed();
    if (cleaned.isEmpty()) {
        return {};
    }
    if (cleaned.startsWith(u"file:"_s)) {
        const QUrl url(cleaned);
        if (!url.isLocalFile()) {
            return {};
        }
        cleaned = url.toLocalFile();
    }
    const QFileInfo info(cleaned);
    if (!info.exists()) {
        return {};
    }
    if (info.isFile()) {
        return isSupportedImageFile(cleaned) ? info.absoluteFilePath() : QString();
    }
    if (info.isDir()) {
        const QStringList subdirs = darkMode
            ? QStringList{u"contents/images_dark"_s, u"contents/images"_s}
            : QStringList{u"contents/images"_s};
        for (const QString &sub : subdirs) {
            const QDir dir(info.filePath() + u'/' + sub);
            if (!dir.exists()) {
                continue;
            }
            const QFileInfoList entries = dir.entryInfoList(
                QStringList{u"*.jpg"_s, u"*.jpeg"_s, u"*.png"_s, u"*.webp"_s, u"*.bmp"_s},
                QDir::Files,
                QDir::Name);
            if (!entries.isEmpty()) {
                return entries.constLast().absoluteFilePath();
            }
        }
    }
    return {};
}

struct DiscoveredWallpaper {
    QString path;
    int fillMode = 2; // Plasma org.kde.image: 0=Stretch, 1=PreserveAspectFit, 2=PreserveAspectCrop
};

DiscoveredWallpaper discoverDesktopWallpaper(bool darkMode)
{
    DiscoveredWallpaper result;
    auto applets = KSharedConfig::openConfig(
        QStringLiteral("plasma-org.kde.plasma.desktop-appletsrc"), KConfig::NoGlobals);
    const KConfigGroup containments(applets, QStringLiteral("Containments"));
    QString fallbackPath;
    int fallbackFillMode = 2;
    const QStringList ids = containments.groupList();
    for (const QString &id : ids) {
        const KConfigGroup c(&containments, id);
        const QString plugin = c.readEntry(QStringLiteral("plugin"), QString());
        if (plugin != u"org.kde.plasma.desktop"_s && plugin != u"org.kde.plasma.folder"_s) {
            continue;
        }
        if (c.readEntry(QStringLiteral("wallpaperplugin"), QString()) != u"org.kde.image"_s) {
            continue;
        }
        const KConfigGroup wpGen = c.group(QStringLiteral("Wallpaper"))
                                     .group(QStringLiteral("org.kde.image"))
                                     .group(QStringLiteral("General"));
        const int fillMode = wpGen.readEntry(QStringLiteral("FillMode"), 2);
        const QString resolved = resolveWallpaperFromCandidate(
            wpGen.readEntry(QStringLiteral("Image"), QString()), darkMode);
        if (resolved.isEmpty()) {
            continue;
        }
        if (c.readEntry(QStringLiteral("lastScreen"), -1) == 0) {
            result.path = resolved;
            result.fillMode = fillMode;
            return result;
        }
        if (fallbackPath.isEmpty()) {
            fallbackPath = resolved;
            fallbackFillMode = fillMode;
        }
    }

    auto globals = KSharedConfig::openConfig(QStringLiteral("kdeglobals"), KConfig::CascadeConfig);
    for (const QString &groupName : {QStringLiteral("WindowsModernMaterial"), QStringLiteral("WindowsModernAccent")}) {
        const KConfigGroup grp(globals, groupName);
        const QString key = (groupName == u"WindowsModernMaterial"_s) ? QStringLiteral("Sample")
                                                                       : QStringLiteral("Palette");
        const QJsonObject obj = QJsonDocument::fromJson(grp.readEntry(key, QString()).toUtf8()).object();
        const QJsonArray walls = obj.value(u"wallpapers"_s).toArray();
        if (!walls.isEmpty()) {
            const QString candidate = walls.first().toObject().value(u"path"_s).toString();
            const QString resolved = resolveWallpaperFromCandidate(candidate, darkMode);
            if (!resolved.isEmpty()) {
                result.path = resolved;
                result.fillMode = fallbackPath.isEmpty() ? 2 : fallbackFillMode;
                return result;
            }
        }
    }

    if (!fallbackPath.isEmpty()) {
        result.path = fallbackPath;
        result.fillMode = fallbackFillMode;
        return result;
    }

    const QStringList pkgDirs = QStandardPaths::locateAll(
        QStandardPaths::GenericDataLocation,
        QStringLiteral("wallpapers/Windows-modern"),
        QStandardPaths::LocateDirectory);
    for (const QString &pkg : pkgDirs) {
        const QString resolved = resolveWallpaperFromCandidate(pkg, darkMode);
        if (!resolved.isEmpty()) {
            result.path = resolved;
            result.fillMode = 1;
            return result;
        }
    }
    return result;
}

QImage renderWallpaperForTarget(const QImage &src, const QSize &targetSize, int fillMode)
{
    if (src.isNull() || targetSize.isEmpty()) {
        return {};
    }
    if (fillMode == 0) {
        return src.scaled(targetSize, Qt::IgnoreAspectRatio, Qt::SmoothTransformation)
                  .convertToFormat(QImage::Format_RGBA8888);
    }
    QImage canvas(targetSize, QImage::Format_RGBA8888);
    canvas.fill(QColor(0, 0, 0, 255));
    const Qt::AspectRatioMode aspectMode = (fillMode == 1)
        ? Qt::KeepAspectRatio
        : Qt::KeepAspectRatioByExpanding;
    const QImage scaled = src.scaled(targetSize, aspectMode, Qt::SmoothTransformation);
    QPainter p(&canvas);
    const int x = (targetSize.width() - scaled.width()) / 2;
    const int y = (targetSize.height() - scaled.height()) / 2;
    p.drawImage(x, y, scaled);
    p.end();
    return canvas;
}

// Fast O(W*H) 3-pass separable sliding-window box blur approximating DWM's large-sigma
// Gaussian desktop blur on the 256x160 Mica texture (< 0.3ms total on wallpaper change).
void blurMicaImageInPlace(QImage &img, int radius)
{
    const int w = img.width();
    const int h = img.height();
    if (w <= 2 || h <= 2 || radius <= 0) {
        return;
    }
    const int r = std::min(radius, std::min(w - 1, h - 1));
    const int kernel = 2 * r + 1;
    std::vector<uint8_t> scratch(size_t(w) * size_t(h) * 4u);
    uint8_t *src = img.bits();
    const int stride = int(img.bytesPerLine());

    for (int pass = 0; pass < 3; ++pass) {
        // Horizontal pass: src -> scratch
        for (int y = 0; y < h; ++y) {
            const uint8_t *rowIn = src + y * stride;
            uint8_t *rowOut = scratch.data() + size_t(y) * size_t(w) * 4u;
            int sumR = 0;
            int sumG = 0;
            int sumB = 0;
            for (int k = -r; k <= r; ++k) {
                const int cx = std::clamp(k, 0, w - 1) * 4;
                sumR += rowIn[cx + 0];
                sumG += rowIn[cx + 1];
                sumB += rowIn[cx + 2];
            }
            for (int x = 0; x < w; ++x) {
                rowOut[x * 4 + 0] = uint8_t((sumR + kernel / 2) / kernel);
                rowOut[x * 4 + 1] = uint8_t((sumG + kernel / 2) / kernel);
                rowOut[x * 4 + 2] = uint8_t((sumB + kernel / 2) / kernel);
                rowOut[x * 4 + 3] = 255u;

                const int outIdx = std::clamp(x - r, 0, w - 1) * 4;
                const int inIdx = std::clamp(x + r + 1, 0, w - 1) * 4;
                sumR += int(rowIn[inIdx + 0]) - int(rowIn[outIdx + 0]);
                sumG += int(rowIn[inIdx + 1]) - int(rowIn[outIdx + 1]);
                sumB += int(rowIn[inIdx + 2]) - int(rowIn[outIdx + 2]);
            }
        }
        // Vertical pass: scratch -> src
        for (int x = 0; x < w; ++x) {
            int sumR = 0;
            int sumG = 0;
            int sumB = 0;
            for (int k = -r; k <= r; ++k) {
                const int cy = std::clamp(k, 0, h - 1);
                const uint8_t *px = scratch.data() + (size_t(cy) * size_t(w) + size_t(x)) * 4u;
                sumR += px[0];
                sumG += px[1];
                sumB += px[2];
            }
            for (int y = 0; y < h; ++y) {
                uint8_t *dstPx = src + y * stride + x * 4;
                dstPx[0] = uint8_t((sumR + kernel / 2) / kernel);
                dstPx[1] = uint8_t((sumG + kernel / 2) / kernel);
                dstPx[2] = uint8_t((sumB + kernel / 2) / kernel);
                dstPx[3] = 255u;

                const int outY = std::clamp(y - r, 0, h - 1);
                const int inY = std::clamp(y + r + 1, 0, h - 1);
                const uint8_t *pOut = scratch.data() + (size_t(outY) * size_t(w) + size_t(x)) * 4u;
                const uint8_t *pIn = scratch.data() + (size_t(inY) * size_t(w) + size_t(x)) * 4u;
                sumR += int(pIn[0]) - int(pOut[0]);
                sumG += int(pIn[1]) - int(pOut[1]);
                sumB += int(pIn[2]) - int(pOut[2]);
            }
        }
    }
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
                    || name == u"KDE"_s
                    || name == u"WindowsModernAccent"_s
                    || name == u"WindowsModernMaterial"_s
                    || name.startsWith(u"Colors:"_s)) {
                    reloadAppearanceTokens();
                    m_wallpaperDirty = true;
                    if (KWin::effects) {
                        KWin::effects->addRepaintFull();
                    }
                }
            });

    auto kwinCfg = KSharedConfig::openConfig(QStringLiteral("kwinrc"), KConfig::NoGlobals);
    m_kwinWatcher = KConfigWatcher::create(kwinCfg);
    connect(m_kwinWatcher.data(),
            &KConfigWatcher::configChanged,
            this,
            [this](const KConfigGroup &group, const QByteArrayList &) {
                if (group.name() == u"Plugins"_s) {
                    reloadAppearanceTokens();
                    refreshModalSmokeStates();
                    if (KWin::effects) {
                        KWin::effects->addRepaintFull();
                    }
                }
            });

    auto appletsCfg = KSharedConfig::openConfig(
        QStringLiteral("plasma-org.kde.plasma.desktop-appletsrc"), KConfig::NoGlobals);
    m_appletsWatcher = KConfigWatcher::create(appletsCfg);
    connect(m_appletsWatcher.data(),
            &KConfigWatcher::configChanged,
            this,
            [this](const KConfigGroup &, const QByteArrayList &) {
                m_wallpaperDirty = true;
                if (KWin::effects) {
                    KWin::effects->addRepaintFull();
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
    refreshModalSmokeStates();
}

WindowsModernCornersEffect::~WindowsModernCornersEffect()
{
    const auto winKeys = m_windows.keys();
    for (KWin::EffectWindow *w : winKeys) {
        releaseWindowState(w);
    }
    m_windows.clear();

    const auto popupKeys = m_popups.keys();
    for (KWin::EffectWindow *w : popupKeys) {
        releasePopupState(w);
    }
    m_popups.clear();

    if (KWin::effects) {
        KWin::effects->makeOpenGLContextCurrent();
    }
    m_backdropFbo.reset();
    m_backdropTex.reset();
    m_taskbarWallpaperTex.reset();
    m_micaWallpaperTex.reset();
    m_shaders.reset();
}

void WindowsModernCornersEffect::reconfigure(ReconfigureFlags flags)
{
    KWin::OffscreenEffect::reconfigure(flags);
    reloadAppearanceTokens();
    m_wallpaperDirty = true;

    const auto winKeys = m_windows.keys();
    for (KWin::EffectWindow *w : winKeys) {
        syncWindowState(w, false);
    }
    const auto popupKeys = m_popups.keys();
    for (KWin::EffectWindow *w : popupKeys) {
        syncPopupState(w);
    }
    if (KWin::effects) {
        for (KWin::EffectWindow *w : KWin::effects->stackingOrder()) {
            applyPopupForceBlurRole(w);
        }
    }
    refreshModalSmokeStates();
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
    // Run after Blur (20) so KWin's Kawase-blurred backdrop is already in renderTarget
    // for our DirectComposition LuminosityBlend pass, and before screen-wide zoom/overview.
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

    auto kwinCfg = KSharedConfig::openConfig(QStringLiteral("kwinrc"), KConfig::CascadeConfig);
    const KConfigGroup plugins(kwinCfg, QStringLiteral("Plugins"));
    m_blurEnabled = plugins.readEntry(QStringLiteral("blurEnabled"), true);
    // KWin 6.8 ships the scripted "dialogparent" effect enabled by default; only engage our
    // compositor Smoke fallback when KWin's built-in dialogparent effect is disabled.
    m_smokeFallbackEnabled = !plugins.readEntry(QStringLiteral("dialogparentEnabled"), true);
    m_transparencyEnabled = !transparencyMarkerDisabled();

    // Exact Windows 11 26H2 neutral window frame strokes (shared with core/materials/window-frames.py).
    const QColor neutralActive = m_darkMode ? QColor(0x3F, 0x3F, 0x3F, 0xFF)
                                            : QColor(0xE5, 0xE5, 0xE5, 0xFF);
    m_inactiveBorderColor = m_darkMode ? QColor(0x2A, 0x2A, 0x2A, 0xFF)
                                       : QColor(0xD5, 0xD5, 0xD5, 0xFF);

    // Current static Aurorae active frame color (so GPU Mica replaces the exact titlebar base
    // without touching white/dark caption glyphs or red close hover).
    QColor baseFrame = m_darkMode ? QColor(0x20, 0x20, 0x20, 0xFF)
                                  : QColor(0xF9, 0xF9, 0xF9, 0xFF);
    const KConfigGroup wmMaterial(globals, QStringLiteral("WindowsModernMaterial"));
    const QJsonObject matObj = QJsonDocument::fromJson(
        wmMaterial.readEntry(QStringLiteral("Sample"), QString()).toUtf8()).object();
    const QJsonObject matColors = matObj.value(u"colors"_s).toObject();
    const QColor sampledFrame = parseConfigColor(
        matColors.value(m_darkMode ? u"dark"_s : u"light"_s).toString());
    if (sampledFrame.isValid()) {
        baseFrame = sampledFrame;
    }
    m_activeFrameBaseColor = baseFrame;

    const KConfigGroup wmAccent(globals, QStringLiteral("WindowsModernAccent"));
    m_borderUsesAccent = wmAccent.readEntry(QStringLiteral("ShowAccentOnTitleBarsAndBorders"), false)
        || wmAccent.readEntry(QStringLiteral("BorderAccent"), false);
    m_taskbarUsesAccent = wmAccent.readEntry(QStringLiteral("ShowAccentOnStartAndTaskbar"), false)
        || wmAccent.readEntry(QStringLiteral("TaskbarAccent"), false);

    const QJsonObject accentRoot = QJsonDocument::fromJson(
        wmAccent.readEntry(QStringLiteral("Palette"), QString()).toUtf8()).object();
    const QJsonObject paletteShades = accentRoot.contains(u"palette"_s)
        ? accentRoot.value(u"palette"_s).toObject()
        : accentRoot;

    QColor accentColor = parseConfigColor(paletteShades.value(u"Accent"_s).toString());
    if (!accentColor.isValid()) {
        accentColor = parseConfigColor(paletteShades.value(u"accent"_s).toString());
    }
    if (!accentColor.isValid()) {
        accentColor = parseConfigColor(general.readEntry(QStringLiteral("AccentColor"), QString()));
    }
    if (!accentColor.isValid()) {
        const KConfigGroup selColors(globals, QStringLiteral("Colors:Selection"));
        accentColor = parseConfigColor(selColors.readEntry(QStringLiteral("BackgroundNormal"), QString()));
    }
    m_activeBorderColor = (m_borderUsesAccent && accentColor.isValid()) ? accentColor : neutralActive;

    // 26H2 TaskbarResources.xbf AccentAcrylicInAppFillColorBaseBrush:
    // Dark -> SystemAccentColorDark1, Light -> SystemAccentColorLight3 (TintOpacity=0.8, LumOpacity=0.8).
    const QString taskbarRole = m_darkMode ? u"AccentDark1"_s : u"AccentLight3"_s;
    QColor tbAccent = parseConfigColor(paletteShades.value(taskbarRole).toString());
    if (!tbAccent.isValid()) {
        tbAccent = accentColor;
    }
    m_taskbarAccentColor = tbAccent;
}

void WindowsModernCornersEffect::ensureWallpaperTexture()
{
    if (!m_wallpaperDirty) {
        return;
    }
    m_wallpaperDirty = false;

    if (!m_transparencyEnabled) {
        return;
    }

    const DiscoveredWallpaper wp = discoverDesktopWallpaper(m_darkMode);
    if (wp.path.isEmpty()) {
        m_micaWallpaperTex.reset();
        m_taskbarWallpaperTex.reset();
        m_cachedWallpaperKey.clear();
        return;
    }

    double aspect = 16.0 / 10.0;
    if (KWin::effects && KWin::effects->activeScreen()) {
        const KWin::Rect outGeo = KWin::effects->activeScreen()->geometry();
        if (outGeo.width() > 0 && outGeo.height() > 0) {
            aspect = double(outGeo.width()) / double(outGeo.height());
        }
    }
    const int taskbarW = kTaskbarTextureWidth;
    const int taskbarH = std::clamp(int(std::round(double(taskbarW) / aspect)), 120, 360);
    const int micaW = kMicaTextureWidth;
    const int micaH = std::clamp(int(std::round(double(micaW) / aspect)), 96, 288);

    const QFileInfo info(wp.path);
    const QString key = u"%1|%2|%3|%4|%5|%6x%7"_s
                            .arg(info.absoluteFilePath())
                            .arg(info.size())
                            .arg(info.lastModified().toMSecsSinceEpoch())
                            .arg(m_darkMode ? 1 : 0)
                            .arg(wp.fillMode)
                            .arg(taskbarW)
                            .arg(taskbarH);
    if (key == m_cachedWallpaperKey
        && m_micaWallpaperTex && !m_micaWallpaperTex->isNull()
        && m_taskbarWallpaperTex && !m_taskbarWallpaperTex->isNull()) {
        return;
    }

    QImageReader reader(wp.path);
    reader.setAutoTransform(true);
    const QSize origSize = reader.size();
    if (origSize.isValid() && (origSize.width() > 960 || origSize.height() > 640)) {
        reader.setScaledSize(origSize.scaled(QSize(960, 640), Qt::KeepAspectRatio));
    }
    const QImage decoded = reader.read();
    if (decoded.isNull()) {
        return;
    }

    QImage micaRgba = renderWallpaperForTarget(decoded, QSize(micaW, micaH), wp.fillMode);
    blurMicaImageInPlace(micaRgba, kMicaBlurRadius);

    QImage taskbarRgba = renderWallpaperForTarget(decoded, QSize(taskbarW, taskbarH), wp.fillMode);
    blurMicaImageInPlace(taskbarRgba, kTaskbarBlurRadius);

    auto uploadedMica = KWin::GLTexture::upload(micaRgba);
    auto uploadedTaskbar = KWin::GLTexture::upload(taskbarRgba);
    if (uploadedMica && !uploadedMica->isNull() && uploadedTaskbar && !uploadedTaskbar->isNull()) {
        uploadedMica->setFilter(GL_LINEAR);
        uploadedMica->setWrapMode(GL_CLAMP_TO_EDGE);
        uploadedTaskbar->setFilter(GL_LINEAR);
        uploadedTaskbar->setWrapMode(GL_CLAMP_TO_EDGE);
        m_micaWallpaperTex = std::move(uploadedMica);
        m_taskbarWallpaperTex = std::move(uploadedTaskbar);
        m_cachedWallpaperKey = key;
    }
}

bool WindowsModernCornersEffect::ensureBackdropScratch(int widthPx, int heightPx)
{
    const int reqW = std::clamp(widthPx, 1, 8192);
    const int reqH = std::clamp(heightPx, 1, 8192);

    if (m_backdropTex && !m_backdropTex->isNull() && m_backdropFbo && m_backdropFbo->valid()
        && m_backdropTex->width() >= reqW && m_backdropTex->height() >= reqH) {
        return true;
    }

    // Grow in 128px quanta so popup animations never reallocate GPU storage frame-to-frame.
    const int curW = (m_backdropTex && !m_backdropTex->isNull()) ? m_backdropTex->width() : 0;
    const int curH = (m_backdropTex && !m_backdropTex->isNull()) ? m_backdropTex->height() : 0;
    const int allocW = std::min(8192, std::max(curW, ((reqW + 127) / 128) * 128));
    const int allocH = std::min(8192, std::max(curH, ((reqH + 127) / 128) * 128));

    m_backdropFbo.reset();
    m_backdropTex.reset();

    // Allocate floating-point GL_RGBA16F first so KWin 6.8 Wayland linear-nit renderTargets
    // (0..203+ nits) are never clamped at 1.0 during glBlitFramebuffer; fall back to GL_RGBA8.
    auto tex = KWin::GLTexture::allocate(GL_RGBA16F, QSize(allocW, allocH), 1);
    if (!tex || tex->isNull()) {
        tex = KWin::GLTexture::allocate(GL_RGBA8, QSize(allocW, allocH), 1);
    }
    if (!tex || tex->isNull()) {
        return false;
    }
    tex->setFilter(GL_LINEAR);
    tex->setWrapMode(GL_CLAMP_TO_EDGE);

    auto fbo = std::make_unique<KWin::GLFramebuffer>(tex.get());
    if (!fbo->valid()) {
        return false;
    }

    // Explicitly zero the newly allocated FBO once so recycled NVIDIA VRAM pages
    // can never leak into unwritten sub-regions.
    const GLboolean scissorWasEnabled = glIsEnabled(GL_SCISSOR_TEST);
    if (scissorWasEnabled) {
        glDisable(GL_SCISSOR_TEST);
    }
    KWin::GLFramebuffer::pushFramebuffer(fbo.get());
    glClearColor(0.0f, 0.0f, 0.0f, 1.0f);
    glClear(GL_COLOR_BUFFER_BIT);
    KWin::GLFramebuffer::popFramebuffer();
    if (scissorWasEnabled) {
        glEnable(GL_SCISSOR_TEST);
    }

    m_backdropTex = std::move(tex);
    m_backdropFbo = std::move(fbo);
    return true;
}

void WindowsModernCornersEffect::refreshModalSmokeStates()
{
    if (!KWin::effects) {
        return;
    }

    QSet<KWin::EffectWindow *> dimmedParents;
    if (m_smokeFallbackEnabled) {
        const auto all = KWin::effects->stackingOrder();
        for (KWin::EffectWindow *w : all) {
            if (!w || w->isDeleted() || w->isMinimized() || !w->isVisible() || !w->isModal()) {
                continue;
            }
            const auto parents = w->mainWindows();
            for (KWin::EffectWindow *parent : parents) {
                if (parent && !parent->isDeleted() && parent != w) {
                    dimmedParents.insert(parent);
                }
            }
        }
    }

    for (auto it = m_windows.begin(); it != m_windows.end(); ++it) {
        KWin::EffectWindow *w = it.key();
        if (!w || w->isDeleted()) {
            continue;
        }
        const float wanted = dimmedParents.contains(w) ? 1.0f : 0.0f;
        if (std::abs(it->targetSmokeWeight - wanted) > 0.01f) {
            it->targetSmokeWeight = wanted;
            syncWindowState(w, false);
            w->addRepaintFull();
        }
    }
}

bool WindowsModernCornersEffect::shouldManageWindow(const KWin::EffectWindow *w) const
{
    if (!w || !w->isManaged()) {
        return false;
    }

    // Strictly exclude taskbar/docks, desktop, lock screen, splash, OSD, notifications,
    // applet popups (Start, Search, Quick Settings, Notification Center), context/dropdown/popup
    // menus, tooltips, comboboxes, DND icons, input methods, and outlines from OffscreenEffect.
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

bool WindowsModernCornersEffect::shouldManageShadowlessPopup(const KWin::EffectWindow *w) const
{
    if (!w || w->isDeleted() || w->hasDecoration() || w->isFullScreen()) {
        return false;
    }
    if (w->isDesktop() || w->isDock() || w->isAppletPopup()
        || w->isNotification() || w->isCriticalNotification() || w->isOnScreenDisplay()) {
        return false;
    }
    if (!w->isPopupMenu() && !w->isDropdownMenu() && !w->isMenu()
        && !w->isComboBox() && !w->isTooltip()) {
        return false;
    }
    const KWin::RectF fg = w->frameGeometry();
    if (fg.width() < 16.0 || fg.height() < 16.0) {
        return false;
    }
    return needsFramelessAnalyticalShadow(w);
}

bool WindowsModernCornersEffect::shouldApplyAcrylicPass(const KWin::EffectWindow *w) const
{
    if (!w || !m_transparencyEnabled || !m_blurEnabled) {
        return false;
    }
    if (m_windows.contains(const_cast<KWin::EffectWindow *>(w))) {
        return false;
    }
    if (w->isDesktop() || w->isSplash() || w->isLockScreen()
        || w->isOutline() || w->isDNDIcon() || w->isOnScreenDisplay()) {
        return false;
    }
    if (w->isDock()
        || w->isAppletPopup()
        || w->isNotification()
        || w->isCriticalNotification()
        || w->isPopupWindow()
        || w->isPopupMenu()
        || w->isDropdownMenu()
        || w->isMenu()
        || w->isComboBox()
        || w->isTooltip()) {
        return true;
    }
    const QString cls = w->windowClass().toLower();
    return cls.contains(u"plasmashell"_s) && !w->hasDecoration();
}

bool WindowsModernCornersEffect::hasVisibleWindowOverlappingDock(const KWin::EffectWindow *dock) const
{
    if (!dock || !KWin::effects) {
        return false;
    }
    const KWin::RectF dockRect = dock->frameGeometry().adjusted(2.0, 2.0, -2.0, -2.0);
    if (dockRect.isEmpty()) {
        return false;
    }
    const auto stacking = KWin::effects->stackingOrder();
    for (const KWin::EffectWindow *ow : stacking) {
        if (!ow || ow == dock || ow->isDeleted() || ow->isMinimized() || !ow->isVisible()) {
            continue;
        }
        if (ow->isDesktop() || ow->isDock() || ow->isSplash() || ow->isLockScreen()
            || ow->isOutline() || ow->isOnScreenDisplay() || ow->isNotification()
            || ow->isCriticalNotification() || ow->isAppletPopup() || ow->isPopupWindow()
            || ow->isPopupMenu() || ow->isDropdownMenu() || ow->isMenu()
            || ow->isTooltip() || ow->isComboBox() || ow->isDNDIcon() || ow->isInputMethod()) {
            continue;
        }
        if (!ow->isOnCurrentDesktop() || !ow->isOnCurrentActivity()) {
            continue;
        }
        if (ow->frameGeometry().intersects(dockRect)) {
            return true;
        }
    }
    return false;
}

void WindowsModernCornersEffect::applyPopupForceBlurRole(KWin::EffectWindow *w) const
{
    if (!w || w->isDeleted()) {
        return;
    }
    if (w->isAppletPopup()
        || w->isNotification()
        || w->isCriticalNotification()
        || w->isPopupWindow()
        || w->isPopupMenu()
        || w->isDropdownMenu()
        || w->isMenu()
        || w->isComboBox()
        || w->isTooltip()) {
        const bool force = m_transparencyEnabled && m_blurEnabled;
        w->setData(KWin::WindowForceBlurRole, force ? QVariant(true) : QVariant());
    }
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

    if (kw) {
        if ((kw->maximizeMode() & KWin::MaximizeVertical)
            || (kw->maximizeMode() & KWin::MaximizeHorizontal)) {
            return QVector4D(0.0f, 0.0f, 0.0f, 0.0f);
        }
    }

    // Snap Layouts places tiled zones via explicit frameGeometry without a KWin::Tile.
    // When not actively being dragged by the user, if a window's frame sits flush against
    // at least two edges of its screen work-area, flatten corners like 26H2 Snap Groups.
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

    return QVector4D(baseRadius, baseRadius, baseRadius, baseRadius);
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
        state.currentSmokeWeight = state.targetSmokeWeight;
        state.initialized = true;
    }

    const bool hasCorners = !radiiAllZero(state.targetRadiiDip) || !radiiAllZero(state.currentRadiiDip);
    const bool hasSmoke = state.targetSmokeWeight > 0.01f || state.currentSmokeWeight > 0.01f;
    const bool wantRedirect = !w->isFullScreen() && (hasCorners || hasSmoke);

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

    const bool wantFramelessShadow = wantRedirect && hasCorners && needsFramelessAnalyticalShadow(w);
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

void WindowsModernCornersEffect::syncPopupState(KWin::EffectWindow *w)
{
    if (!w || w->isDeleted()) {
        return;
    }
    if (!shouldManageShadowlessPopup(w)) {
        if (m_popups.contains(w)) {
            releasePopupState(w);
            m_popups.remove(w);
        }
        return;
    }

    TrackedPopupState &state = m_popups[w];
    state.radiusDip = w->isTooltip() ? kKvantumTooltipRadiusDip : kNormalCornerRadiusDip;
    state.hasAnalyticalShadow = true;

    if (KWin::Window *kw = w->window()) {
        if (!state.radiusOverridden) {
            state.savedBorderRadius = kw->borderRadius();
            state.radiusOverridden = true;
        }
        const KWin::BorderRadius br(state.radiusDip, state.radiusDip, state.radiusDip, state.radiusDip);
        if (kw->borderRadius() != br) {
            kw->setBorderRadius(br);
        }
    }
}

void WindowsModernCornersEffect::releasePopupState(KWin::EffectWindow *w)
{
    auto it = m_popups.find(w);
    if (it == m_popups.end()) {
        return;
    }
    if (it->radiusOverridden && w && !w->isDeleted()) {
        if (KWin::Window *kw = w->window()) {
            kw->setBorderRadius(it->savedBorderRadius);
        }
        it->radiusOverridden = false;
    }
    if (it->hasAnalyticalShadow && KWin::effects && !it->lastShadowRepaintRect.isEmpty()) {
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
        connect(w, &KWin::EffectWindow::windowModalityChanged,
                this, [this](KWin::EffectWindow *) { refreshModalSmokeStates(); });
        connect(w, &KWin::EffectWindow::minimizedChanged,
                this, [this](KWin::EffectWindow *) { refreshModalSmokeStates(); });

        if (KWin::Window *kw = w->window()) {
            connect(kw, &KWin::Window::quickTileModeChanged,
                    this, [this, w]() { handleWindowGeometryChanged(w); });
            connect(kw, &KWin::Window::shadowChanged,
                    this, [this, w]() { handleWindowGeometryChanged(w); });
        }
    }

    syncWindowState(w, true);
    syncPopupState(w);
    applyPopupForceBlurRole(w);
    if (w->isModal()) {
        refreshModalSmokeStates();
    }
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
    auto pit = m_popups.find(w);
    if (pit != m_popups.end() && pit->hasAnalyticalShadow && KWin::effects && !pit->lastShadowRepaintRect.isEmpty()) {
        KWin::effects->addRepaint(pit->lastShadowRepaintRect);
    }
    refreshModalSmokeStates();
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
    auto pit = m_popups.find(w);
    if (pit != m_popups.end()) {
        if (pit->hasAnalyticalShadow && KWin::effects && !pit->lastShadowRepaintRect.isEmpty()) {
            KWin::effects->addRepaint(pit->lastShadowRepaintRect);
        }
        m_popups.erase(pit);
    }
    refreshModalSmokeStates();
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
    const auto prevPop = m_popups.constFind(w);
    KWin::RectF prevShadowRect;
    if (prevIt != m_windows.constEnd() && prevIt->hasFramelessShadow) {
        prevShadowRect = prevIt->lastShadowRepaintRect;
    } else if (prevPop != m_popups.constEnd() && prevPop->hasAnalyticalShadow) {
        prevShadowRect = prevPop->lastShadowRepaintRect;
    }
    const QVector4D prevTarget = (prevIt != m_windows.constEnd()) ? prevIt->targetRadiiDip : QVector4D();

    syncWindowState(w, false);
    syncPopupState(w);

    if (!prevShadowRect.isEmpty() && KWin::effects) {
        KWin::effects->addRepaint(prevShadowRect);
    }

    const auto nextIt = m_windows.constFind(w);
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
    const auto nextPop = m_popups.constFind(w);
    if (nextPop != m_popups.constEnd() && nextPop->hasAnalyticalShadow && KWin::effects) {
        const KWin::RectF curShadow = framelessShadowLogicalRect(w);
        if (curShadow != prevShadowRect) {
            KWin::effects->addRepaint(curShadow);
        }
    }
}

void WindowsModernCornersEffect::prePaintScreen(KWin::ScreenPrePaintData &data)
{
    ensureWallpaperTexture();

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

    auto expandShadowRingDamage = [&data](const KWin::RectF &fg, const KWin::RectF &shadowRect, double maxR) {
        const KWin::Rect aligned = shadowRect.toAlignedRect();
        if (!data.paint.isEmpty() && data.paint.intersects(aligned)) {
            const double inset = maxR + 2.0;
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
    };

    for (auto it = m_windows.begin(); it != m_windows.end(); ++it) {
        KWin::EffectWindow *w = it.key();
        if (!w || w->isDeleted() || !w->isVisible()) {
            continue;
        }

        const bool radiiDiff = !radiiNearlyEqual(it->currentRadiiDip, it->targetRadiiDip);
        const bool activeDiff = std::abs(it->currentActiveWeight - it->targetActiveWeight) > 0.01f;
        const bool smokeDiff = std::abs(it->currentSmokeWeight - it->targetSmokeWeight) > 0.01f;
        if (radiiDiff || activeDiff || smokeDiff) {
            if (durationMs <= 1.0) {
                it->currentRadiiDip = it->targetRadiiDip;
                it->currentActiveWeight = it->targetActiveWeight;
                it->currentSmokeWeight = it->targetSmokeWeight;
            } else {
                const float step = float(std::min(1.0, dtMs / durationMs));
                it->currentRadiiDip += (it->targetRadiiDip - it->currentRadiiDip) * step;
                it->currentActiveWeight += (it->targetActiveWeight - it->currentActiveWeight) * step;
                it->currentSmokeWeight += (it->targetSmokeWeight - it->currentSmokeWeight) * step;
                if (radiiNearlyEqual(it->currentRadiiDip, it->targetRadiiDip)) {
                    it->currentRadiiDip = it->targetRadiiDip;
                }
                if (std::abs(it->currentActiveWeight - it->targetActiveWeight) <= 0.01f) {
                    it->currentActiveWeight = it->targetActiveWeight;
                }
                if (std::abs(it->currentSmokeWeight - it->targetSmokeWeight) <= 0.01f) {
                    it->currentSmokeWeight = it->targetSmokeWeight;
                }
            }

            syncWindowState(w, false);

            const bool stillAnimating = !radiiNearlyEqual(it->currentRadiiDip, it->targetRadiiDip)
                || std::abs(it->currentActiveWeight - it->targetActiveWeight) > 0.01f
                || std::abs(it->currentSmokeWeight - it->targetSmokeWeight) > 0.01f;
            if (stillAnimating) {
                anyAnimating = true;
                if (it->hasFramelessShadow && KWin::effects) {
                    KWin::effects->addRepaint(framelessShadowLogicalRect(w));
                } else {
                    w->addRepaintFull();
                }
            }
        }

        if (it->redirected && it->hasFramelessShadow && !radiiAllZero(it->currentRadiiDip)) {
            const KWin::RectF shadowRect = framelessShadowLogicalRect(w);
            it->lastShadowRepaintRect = shadowRect;
            const double maxR = double(std::max({it->currentRadiiDip.x(),
                                                 it->currentRadiiDip.y(),
                                                 it->currentRadiiDip.z(),
                                                 it->currentRadiiDip.w()}));
            expandShadowRingDamage(w->frameGeometry(), shadowRect, maxR);
        }
    }

    for (auto pit = m_popups.begin(); pit != m_popups.end(); ++pit) {
        KWin::EffectWindow *w = pit.key();
        if (!w || w->isDeleted() || !w->isVisible() || !pit->hasAnalyticalShadow) {
            continue;
        }
        const KWin::RectF shadowRect = framelessShadowLogicalRect(w);
        pit->lastShadowRepaintRect = shadowRect;
        expandShadowRingDamage(w->frameGeometry(), shadowRect, double(pit->radiusDip));
    }

    m_hasTick = anyAnimating;
    KWin::OffscreenEffect::prePaintScreen(data);
}

void WindowsModernCornersEffect::postPaintScreen()
{
    KWin::OffscreenEffect::postPaintScreen();
}

void WindowsModernCornersEffect::prePaintWindow(KWin::RenderView *view,
                                                KWin::EffectWindow *w,
                                                KWin::WindowPrePaintData &data)
{
    auto it = m_windows.constFind(w);
    if (it != m_windows.constEnd() && it->redirected && !radiiAllZero(it->currentRadiiDip)) {
        data.setTranslucent();
    } else if (m_popups.contains(w)) {
        data.setTranslucent();
    }
    KWin::effects->prePaintWindow(view, w, data);
}

std::vector<KWin::RectF> WindowsModernCornersEffect::extractAcrylicCardsLocal(
    const KWin::EffectWindow *w,
    int mask) const
{
    std::vector<KWin::RectF> cards;
    if (!w) {
        return cards;
    }

    const KWin::RectF fg = w->frameGeometry();
    const KWin::RectF localBounds(0.0, 0.0, fg.width(), fg.height());
    if (localBounds.isEmpty()) {
        return cards;
    }

    if (const KWin::SurfaceInterface *surf = w->surface()) {
        const KWin::RegionF blurReg = surf->blurRegion();
        if (!blurReg.isEmpty()) {
            const QPointF surfOffset = w->bufferGeometry().topLeft() - fg.topLeft();
            const auto bands = blurReg.rects();

            // Connected-component merge over scanline bands (tolerating <= 1.5 DIP raster steps
            // while keeping >= 8 DIP gaps between Quick Settings / Notification / Toast cards separate).
            for (const KWin::RectF &rawBand : bands) {
                if (rawBand.isEmpty()) {
                    continue;
                }
                KWin::RectF rect = rawBand.translated(surfOffset);
                bool merged = false;
                for (KWin::RectF &cluster : cards) {
                    if (cluster.adjusted(-1.5, -1.5, 1.5, 1.5).intersects(rect)) {
                        cluster |= rect;
                        merged = true;
                        break;
                    }
                }
                if (!merged) {
                    cards.push_back(rect);
                }
            }
            // Second pass in case an intermediate band bridged two earlier clusters.
            for (size_t i = 0; i < cards.size(); ++i) {
                for (size_t j = i + 1; j < cards.size();) {
                    if (cards[i].adjusted(-1.5, -1.5, 1.5, 1.5).intersects(cards[j])) {
                        cards[i] |= cards[j];
                        cards.erase(cards.begin() + ptrdiff_t(j));
                    } else {
                        ++j;
                    }
                }
            }

            if (!w->isDock()) {
                const KWin::RectF borderSafeBounds =
                    (localBounds.width() > 2.0 && localBounds.height() > 2.0)
                    ? localBounds.adjusted(0.5, 0.5, -0.5, -0.5)
                    : localBounds;
                for (KWin::RectF &card : cards) {
                    // Meet the midline of the 1px outer border (0.5 DIP inset) so the SDF
                    // rounded AcrylicLuminosity box leaves zero inner gap and zero outer fringe.
                    card = card.adjusted(-0.5, -0.5, 0.5, 0.5).intersected(borderSafeBounds);
                }
            } else {
                for (KWin::RectF &card : cards) {
                    card = card.intersected(localBounds);
                }
            }
            return cards;
        }
    }

    // Fallback for translucent menus/tooltips before their first Wayland blur-region commit
    // or on XWayland where the blur hint lives on X11 atoms.
    if ((w->isX11Client() || (mask & PAINT_WINDOW_TRANSLUCENT))
        && (w->isPopupMenu() || w->isDropdownMenu() || w->isMenu()
            || w->isComboBox() || w->isTooltip())) {
        const KWin::RectF insetBounds =
            (localBounds.width() > 2.0 && localBounds.height() > 2.0)
            ? localBounds.adjusted(0.5, 0.5, -0.5, -0.5)
            : localBounds;
        cards.push_back(insetBounds);
    }

    return cards;
}

void WindowsModernCornersEffect::renderAcrylicBackdrop(
    const KWin::RenderTarget &renderTarget,
    const KWin::RenderViewport &viewport,
    KWin::EffectWindow *w,
    int mask,
    const KWin::Region &deviceRegion,
    const KWin::WindowPaintData &data)
{
    if (!shouldApplyAcrylicPass(w)) {
        return;
    }

    const float winOpacity = float(w->opacity() * data.opacity());
    if (winOpacity <= 0.02f) {
        return;
    }

    const std::vector<KWin::RectF> cardsLocal = extractAcrylicCardsLocal(w, mask);
    if (cardsLocal.empty()) {
        return;
    }

    const double scale = viewport.scale();
    const KWin::RectF fg = w->frameGeometry();
    const QPointF animOffset(data.xTranslation(), data.yTranslation());

    KWin::RectF unionGlobal;
    for (const KWin::RectF &c : cardsLocal) {
        const KWin::RectF cg = c.translated(fg.topLeft() + animOffset);
        unionGlobal = unionGlobal.isEmpty() ? cg : (unionGlobal | cg);
    }

    const KWin::Rect blitLogical = unionGlobal.toAlignedRect().intersected(viewport.renderRect().toAlignedRect());
    if (blitLogical.isEmpty()) {
        return;
    }

    // Clip strictly to the per-window deviceRegion passed by KWin's ItemRendererOpenGL / SlidingPopupsEffect
    // (already in unrotated device coordinates, matching KWin::OffscreenData::paint). Never clip to the
    // whole-screen damage region, which would overpaint unrepainted QMenu rows or protrude below sliding popups.
    const bool clip = (deviceRegion != KWin::Region::infinite());
    if (clip) {
        const KWin::Region blitDevice = viewport.mapToDeviceCoordinatesAligned(blitLogical);
        if (!deviceRegion.intersects(blitDevice)) {
            return;
        }
    }
    const KWin::Region scissorRegion = clip
        ? viewport.transform().map(deviceRegion, renderTarget.transformedSize())
        : KWin::Region();
    if (clip && scissorRegion.isEmpty()) {
        return;
    }

    // On the Dock taskbar:
    // 1. When no floating window extends behind the taskbar (normal desktop, maximized/tiled windows
    //    ending at MaximizeArea.bottom, or during Win+Tab Overview when BlurEffect suspends), sample
    //    m_taskbarWallpaperTex (sigma ~ 40 DIP Gaussian-equivalent blur of the desktop wallpaper) so
    //    dark/white windows sitting above the taskbar never bleed into the bar and petal transitions
    //    match Native Windows 11 26H2 1:1.
    // 2. When a floating window extends behind the taskbar, seamlessly sample live blurred renderTarget.
    const bool screenTransformed = (mask & (PAINT_SCREEN_TRANSFORMED | PAINT_SCREEN_WITH_TRANSFORMED_WINDOWS)) != 0;
    const bool useTaskbarWallpaper = w->isDock()
        && m_taskbarWallpaperTex && !m_taskbarWallpaperTex->isNull()
        && (screenTransformed || !hasVisibleWindowOverlappingDock(w));

    KWin::GLTexture *sourceTex = nullptr;
    int dstW = 1;
    int dstH = 1;

    if (useTaskbarWallpaper) {
        sourceTex = m_taskbarWallpaperTex.get();
    } else {
        dstW = std::max(1, int(std::round(double(blitLogical.width()) * scale)));
        dstH = std::max(1, int(std::round(double(blitLogical.height()) * scale)));
        if (!ensureBackdropScratch(dstW, dstH)) {
            return;
        }
        // KWin::GLFramebuffer::blitFromFramebuffer invokes glBlitFramebuffer without disabling
        // GL_SCISSOR_TEST; on partial-damage repaints KWin's screen-space glScissor would clip
        // destination Rect(0, 0, dstW, dstH) in m_backdropFbo and leave stale pixels behind.
        const GLboolean scissorBeforeBlit = glIsEnabled(GL_SCISSOR_TEST);
        if (scissorBeforeBlit) {
            glDisable(GL_SCISSOR_TEST);
        }
        const bool blitOk = m_backdropFbo->blitFromRenderTarget(
            renderTarget, viewport, blitLogical, KWin::Rect(0, 0, dstW, dstH));
        if (scissorBeforeBlit) {
            glEnable(GL_SCISSOR_TEST);
        }
        if (!blitOk) {
            return;
        }
        sourceTex = m_backdropTex.get();
    }

    // Exact Windows 11 26H2 Build 26300.9974 Direct2D perceptual-sRGB LuminosityBlend + scRGB Tint + Grain:
    // - Taskbar: TaskbarResources.xbf AcrylicBackgroundFillColorBaseBrush / AccentAcrylicInAppFillColorBaseBrush
    // - Menus / Tooltips: 21h1_themeresources.xbf #2C2C2C / #FCFCFC
    // - Flyouts / Toasts: #202020 / #F3F3F3
    AcrylicPassUniforms au;
    au.backdropTexture = sourceTex;
    au.backdropIsSrgb = useTaskbarWallpaper;
    au.opacity = winOpacity;

    QMatrix4x4 mvp = viewport.projectionMatrix();
    mvp.translate(float(std::round(w->x() * scale)), float(std::round(w->y() * scale)));
    mvp *= data.toMatrix(scale);
    au.mvp = mvp;

    float radiusDip = kNormalCornerRadiusDip;
    if (w->isDock()) {
        const KWin::Rect screenGeo = w->screen() ? w->screen()->geometry() : viewport.renderRect().toAlignedRect();
        const bool floatingDock = (fg.width() < double(screenGeo.width()) - 4.0)
            && (fg.height() < double(screenGeo.height()) - 4.0);
        radiusDip = floatingDock ? kNormalCornerRadiusDip : 0.0f;

        if (m_taskbarUsesAccent && m_taskbarAccentColor.isValid()) {
            au.tintColor = m_taskbarAccentColor;
            au.tintOpacity = 0.80f;
            au.luminosityOpacity = 0.80f;
            au.noiseStrength = 0.012f;
        } else if (m_darkMode) {
            au.tintColor = QColor(0x18, 0x18, 0x18);
            au.tintOpacity = 0.70f;
            au.luminosityOpacity = 0.90f;
            au.noiseStrength = 0.012f;
        } else {
            au.tintColor = QColor(0xF3, 0xF3, 0xF3);
            au.tintOpacity = 0.35f;
            au.luminosityOpacity = 0.90f;
            au.noiseStrength = 0.010f;
        }
    } else {
        const bool isMenuOrTip = w->isPopupMenu() || w->isDropdownMenu() || w->isMenu()
            || w->isComboBox() || w->isTooltip();
        if (w->isTooltip()) {
            radiusDip = m_popups.contains(w) ? kKvantumTooltipRadiusDip : kPlasmaTooltipRadiusDip;
        } else {
            radiusDip = kNormalCornerRadiusDip;
        }
        if (m_darkMode) {
            au.tintColor = isMenuOrTip ? QColor(0x2C, 0x2C, 0x2C) : QColor(0x20, 0x20, 0x20);
            au.tintOpacity = 0.45f;
            au.luminosityOpacity = 0.96f;
            au.noiseStrength = 0.012f;
        } else {
            au.tintColor = isMenuOrTip ? QColor(0xFC, 0xFC, 0xFC) : QColor(0xF3, 0xF3, 0xF3);
            au.tintOpacity = 0.25f;
            au.luminosityOpacity = 0.88f;
            au.noiseStrength = 0.010f;
        }
    }

    const KWin::Rect screenGeo = w->screen() ? w->screen()->geometry() : viewport.renderRect().toAlignedRect();
    const double texW = std::max(1, sourceTex->width());
    const double texH = std::max(1, sourceTex->height());

    if (useTaskbarWallpaper) {
        au.uvClampBounds = QVector4D(0.0f, 0.0f, 1.0f, 1.0f);
    } else {
        // KWin::GLFramebuffer::blitFromFramebuffer places logical destination Rect(0, 0, dstW, dstH)
        // at OpenGL columns [0 .. dstW] and OpenGL rows [texH - dstH .. texH] (top at V_gl = 1.0,
        // bottom at V_gl = (texH - dstH) / texH). Clamp by 0.5 texel so GL_LINEAR never samples outside.
        const float uMin = float(std::min(0.5, 0.5 * double(dstW)) / texW);
        const float uMax = float(std::max(0.5, double(dstW) - 0.5) / texW);
        const float vMin = float((texH - double(dstH) + std::min(0.5, 0.5 * double(dstH))) / texH);
        const float vMax = float((texH - std::min(0.5, 0.5 * double(dstH))) / texH);
        au.uvClampBounds = QVector4D(std::min(uMin, uMax),
                                     std::min(vMin, vMax),
                                     std::max(uMin, uMax),
                                     std::max(vMin, vMax));
    }

    for (const KWin::RectF &cardLocal : cardsLocal) {
        const QRectF quadScaled(cardLocal.left() * scale,
                                cardLocal.top() * scale,
                                cardLocal.width() * scale,
                                cardLocal.height() * scale);
        if (quadScaled.width() < 2.0 || quadScaled.height() < 2.0) {
            continue;
        }

        const float halfW = float(0.5 * quadScaled.width());
        const float halfH = float(0.5 * quadScaled.height());
        const float rPx = std::min(float(radiusDip * scale), std::min(halfW, halfH));
        au.boxCenterAndHalfExtentsPx = QVector4D(
            float(quadScaled.left()) + halfW,
            float(quadScaled.top()) + halfH,
            halfW,
            halfH);
        au.cornerRadiusPx = QVector4D(rPx, rPx, rPx, rPx);

        QVector4D uvTopLeftBottomRight(0.0f, 0.0f, 1.0f, 1.0f);
        const KWin::RectF cardGlobal = cardLocal.translated(fg.topLeft() + animOffset);
        if (useTaskbarWallpaper && screenGeo.width() > 0 && screenGeo.height() > 0) {
            // QImage uploaded via GLTexture::upload has top row at V_gl = 0.0, bottom row at V_gl = 1.0.
            uvTopLeftBottomRight = QVector4D(
                float((cardGlobal.left() - double(screenGeo.left())) / double(screenGeo.width())),
                float((cardGlobal.top() - double(screenGeo.top())) / double(screenGeo.height())),
                float((cardGlobal.right() - double(screenGeo.left())) / double(screenGeo.width())),
                float((cardGlobal.bottom() - double(screenGeo.top())) / double(screenGeo.height())));
        } else {
            const double pxLeft = (cardGlobal.left() - double(blitLogical.left())) * scale;
            const double pxRight = (cardGlobal.right() - double(blitLogical.left())) * scale;
            const double pxTop = (cardGlobal.top() - double(blitLogical.top())) * scale;
            const double pxBot = (cardGlobal.bottom() - double(blitLogical.top())) * scale;
            uvTopLeftBottomRight = QVector4D(
                float(pxLeft / texW),
                float((texH - pxTop) / texH),
                float(pxRight / texW),
                float((texH - pxBot) / texH));
        }

        m_shaders->drawAcrylicRect(
            quadScaled, uvTopLeftBottomRight, au, renderTarget.colorDescription(), scissorRegion, clip);
    }
}

bool WindowsModernCornersEffect::drawWindow(const KWin::RenderTarget &renderTarget,
                                            const KWin::RenderViewport &viewport,
                                            KWin::EffectWindow *w,
                                            int mask,
                                            const KWin::Region &deviceRegion,
                                            KWin::WindowPaintData &data)
{
    if (!m_shaders || !m_shaders->isValid() || !w) {
        return KWin::OffscreenEffect::drawWindow(renderTarget, viewport, w, mask, deviceRegion, data);
    }

    const double scale = viewport.scale();
    const bool clip = (deviceRegion != KWin::Region::infinite());
    const KWin::Region scissorRegion = clip
        ? viewport.transform().map(deviceRegion, renderTarget.transformedSize())
        : KWin::Region();

    // Path A: Transient popups, menus, tooltips, notifications, and Dock taskbar (not redirected):
    // 1. Render analytical SDF ThemeShadow behind shadowless QMenu / DesktopMenu / QToolTip.
    // 2. Render Direct2D linear-light AcrylicLuminosity + Grain behind blurred surfaces/cards.
    auto it = m_windows.find(w);
    if (it == m_windows.end() || !it->redirected) {
        auto pit = m_popups.constFind(w);
        if (pit != m_popups.constEnd() && pit->hasAnalyticalShadow) {
            const KWin::RectF snappedFrame = KWin::snapToPixels(w->frameGeometry(), scale);
            const float frameW = float(std::max(1.0, snappedFrame.width() * scale));
            const float frameH = float(std::max(1.0, snappedFrame.height() * scale));
            const float rPx = std::min(float(pit->radiusDip * scale), 0.5f * std::min(frameW, frameH));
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
            su.frameCenterAndHalfExtentsPx = QVector4D(0.5f * frameW, 0.5f * frameH, 0.5f * frameW, 0.5f * frameH);
            su.cornerRadiusPx = QVector4D(rPx, rPx, rPx, rPx);
            su.shadowParams = QVector3D(float(kShadowSpreadDip * scale), kPopupShadowPeakAlpha, float(offYPx));
            su.windowOpacity = float(w->opacity() * data.opacity());

            m_shaders->drawFramelessShadow(quadLocalScaled, su, renderTarget.colorDescription(), scissorRegion, clip);
        }

        renderAcrylicBackdrop(renderTarget, viewport, w, mask, deviceRegion, data);
        return KWin::OffscreenEffect::drawWindow(renderTarget, viewport, w, mask, deviceRegion, data);
    }

    // Path B: Managed normal/dialog/CSD/frameless windows (OffscreenEffect):
    // In KWin 6.8 OffscreenEffect, position0 == (0, 0) at snappedFrame.topLeft() and
    // position0 == (frameW, frameH) at snappedFrame.bottomRight().
    const KWin::RectF snappedFrame = KWin::snapToPixels(w->frameGeometry(), scale);
    const KWin::RectF snappedClient = KWin::snapToPixels(w->clientGeometry(), scale);

    const float frameW = float(std::max(1.0, snappedFrame.width() * scale));
    const float frameH = float(std::max(1.0, snappedFrame.height() * scale));

    const float clientOffX = float((snappedClient.x() - snappedFrame.x()) * scale);
    const float clientOffY = float((snappedClient.y() - snappedFrame.y()) * scale);
    const float clientW = float(std::max(0.0, snappedClient.width() * scale));
    const float clientH = float(std::max(0.0, snappedClient.height() * scale));

    const float maxRadiusPx = 0.5f * std::min(frameW, frameH);
    const QVector4D radiusPx(
        std::min(float(it->currentRadiiDip.x() * scale), maxRadiusPx),
        std::min(float(it->currentRadiiDip.y() * scale), maxRadiusPx),
        std::min(float(it->currentRadiiDip.z() * scale), maxRadiusPx),
        std::min(float(it->currentRadiiDip.w() * scale), maxRadiusPx));

    const float activeT = std::clamp(it->currentActiveWeight, 0.0f, 1.0f);
    const float smokeT = std::clamp(it->currentSmokeWeight, 0.0f, 1.0f);
    const float shadowPeak = kInactiveShadowPeakAlpha
        + (kActiveShadowPeakAlpha - kInactiveShadowPeakAlpha) * activeT;
    const float shadowSpreadPx = float(kShadowSpreadDip * scale);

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

        m_shaders->drawFramelessShadow(quadLocalScaled, su, renderTarget.colorDescription(), scissorRegion, clip);
    }

    WindowCornerUniforms wu;
    wu.frameSizePx = QVector2D(frameW, frameH);
    wu.contentsRectPx = QVector4D(clientOffX, clientOffY, clientW, clientH);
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
    wu.smokeAlpha = smokeT * kSmokeDimPeakAlpha;

    // Spatially-sampled GPU Mica exclusively on decorated SSD Aurorae titlebar band (GL_TEXTURE4):
    const KWin::Rect screenGeo = w->screen() ? w->screen()->geometry() : viewport.renderRect().toAlignedRect();
    const bool canMica = m_transparencyEnabled
        && w->hasDecoration()
        && clientOffY > 1.0f
        && m_micaWallpaperTex && !m_micaWallpaperTex->isNull()
        && activeT > 0.01f
        && screenGeo.width() > 0 && screenGeo.height() > 0;
    wu.micaEnabled = canMica;
    wu.micaTexture = canMica ? m_micaWallpaperTex.get() : nullptr;
    wu.micaTintColor = m_darkMode ? QColor(0x20, 0x20, 0x20) : QColor(0xF3, 0xF3, 0xF3);
    wu.micaTintOpacity = m_darkMode ? 0.80f : 0.50f;
    wu.micaActiveWeight = activeT;
    wu.baseFrameColor = m_activeFrameBaseColor;
    if (canMica) {
        // QImage uploaded via GLTexture::upload has top row at V_gl = 0.0, bottom row at V_gl = 1.0.
        wu.screenUvRect = QVector4D(
            float((snappedFrame.left() - double(screenGeo.left())) / double(screenGeo.width())),
            float((snappedFrame.top() - double(screenGeo.top())) / double(screenGeo.height())),
            float(1.0 / (double(screenGeo.width()) * scale)),
            float(1.0 / (double(screenGeo.height()) * scale)));
    }

    m_shaders->applyWindowUniforms(wu);

    if (canMica) {
        glActiveTexture(GL_TEXTURE4);
        glBindTexture(GL_TEXTURE_2D, m_micaWallpaperTex->texture());
        glActiveTexture(GL_TEXTURE0);
    }

    const GLboolean blendWasEnabled = glIsEnabled(GL_BLEND);
    if (!blendWasEnabled) {
        glEnable(GL_BLEND);
        glBlendFunc(GL_ONE, GL_ONE_MINUS_SRC_ALPHA);
    }

    const bool ok = KWin::OffscreenEffect::drawWindow(renderTarget, viewport, w, mask, deviceRegion, data);

    if (canMica) {
        glActiveTexture(GL_TEXTURE4);
        glBindTexture(GL_TEXTURE_2D, 0);
        glActiveTexture(GL_TEXTURE0);
    }

    if (!blendWasEnabled) {
        glDisable(GL_BLEND);
    }
    return ok;
}

} // namespace WindowsModern
