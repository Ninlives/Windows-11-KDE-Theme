// SPDX-FileCopyrightText: 2015 Marco Martin <mart@kde.org>
// SPDX-License-Identifier: GPL-2.0-or-later
#include "popupeffects.h"

#include <cmath>

#include <QDir>
#include <QEvent>
#include <QFileInfo>
#include <QPainterPath>
#include <QQuickItem>
#include <QQuickWindow>
#include <QRegion>
#include <QSet>
#include <QStandardPaths>
#include <QTimer>

#include <KConfig>
#include <KConfigGroup>
#include <KSharedConfig>
#include <KWindowEffects>

using namespace Qt::StringLiterals;

bool PopupEffects::transparencyEffectsEnabled()
{
    const QString dataDir = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    for (const QString &candidate : {
        dataDir.isEmpty() ? QString() : dataDir + u"/windows-modern/transparency-off"_s,
        QDir::homePath() + u"/.local/share/windows-modern/transparency-off"_s,
    }) {
        if (candidate.isEmpty())
            continue;
        const QFileInfo info(candidate);
        if (info.exists() || info.isSymLink())
            return false;
    }
    return true;
}

void PopupEffects::refreshTransparencyWatch()
{
    QSet<QString> wanted;
    const QString dataDir = QStandardPaths::writableLocation(QStandardPaths::GenericDataLocation);
    for (const QString &base : {dataDir, QDir::homePath() + u"/.local/share"_s}) {
        if (base.isEmpty())
            continue;
        const QString wmDir = base + u"/windows-modern"_s;
        const QString marker = wmDir + u"/transparency-off"_s;
        if (QFileInfo(marker).isFile())
            wanted.insert(marker);
        if (QFileInfo(wmDir).isDir())
            wanted.insert(wmDir);
        else if (QFileInfo(base).isDir())
            wanted.insert(base);
    }
    const auto current = m_transparencyWatcher.files() + m_transparencyWatcher.directories();
    for (const auto &path : current) {
        if (!wanted.remove(path))
            m_transparencyWatcher.removePath(path);
    }
    if (!wanted.isEmpty())
        m_transparencyWatcher.addPaths(wanted.values());
}

void PopupEffects::startMonitoring()
{
    if (m_blurConfigWatcher)
        return;
    // KConfig notifications are event driven; do not alter KWin's settings.
    m_blurConfigWatcher = KConfigWatcher::create(
        KSharedConfig::openConfig(QStringLiteral("kwinrc"), KConfig::NoGlobals));
    connect(m_blurConfigWatcher.data(), &KConfigWatcher::configChanged, this,
            [this](const KConfigGroup &group, const QByteArrayList &names) {
        if (group.name() == u"Plugins" && names.contains(QByteArrayLiteral("blurEnabled"))) {
            Q_EMIT preferencesChanged();
        }
    });
    auto onTransparencyChanged = [this](const QString &) {
        refreshTransparencyWatch();
        Q_EMIT preferencesChanged();
    };
    connect(&m_transparencyWatcher, &QFileSystemWatcher::fileChanged, this, onTransparencyChanged);
    connect(&m_transparencyWatcher, &QFileSystemWatcher::directoryChanged, this, onTransparencyChanged);
    refreshTransparencyWatch();
}

void PopupEffects::setNotificationPopupSlide(QQuickItem *content)
{
    // Keep the native shell positioning and let KWin animate the actual
    // window. Only the notification flyout uses this independent edge.
    if (auto *window = content ? content->window() : nullptr) {
        KWindowEffects::slideWindow(window, KWindowEffects::RightEdge, -1);
    }
}

bool PopupEffects::applyTrackedBlur(QQuickWindow *window)
{
    if (!window || !window->isVisible()) {
        return false;
    }
    const auto it = m_trackedWindows.constFind(window);
    if (it == m_trackedWindows.constEnd() || !it->enabled) {
        KWindowEffects::enableBlurBehind(window, false);
        return false;
    }
    const auto &cards = it->cards;
    const qreal radius = it->radius;

    // Honor both the Windows Modern transparency-off marker and the actual
    // compositor/user blur setting. Never advertise Acrylic when disabled.
    KConfig config(QStringLiteral("kwinrc"), KConfig::NoGlobals);
    bool enabled = transparencyEffectsEnabled()
        && KConfigGroup(&config, QStringLiteral("Plugins")).readEntry("blurEnabled", true)
        && KWindowEffects::isEffectAvailable(KWindowEffects::BlurBehind);
    const QRect windowRect(QPoint(0, 0), window->size());
    const QRectF windowBounds(windowRect);
    enabled = enabled && !windowRect.isEmpty() && !cards.isEmpty() && std::isfinite(radius) && radius >= 0;
    QRegion mask;
    if (enabled) {
        QPainterPath clip;
        clip.addRect(windowBounds);
        QSet<QQuickItem *> seen;
        for (const auto &ptr : cards) {
            QQuickItem *item = ptr.data();
            if (!item || item->window() != window || !item->isVisible()) {
                enabled = false;
                break;
            }
            if (seen.contains(item)) {
                continue;
            }
            seen.insert(item);
            const QRectF bounds = item->mapRectToScene(item->boundingRect());
            if (!bounds.isValid() || !std::isfinite(bounds.left()) || !std::isfinite(bounds.top())
                || !std::isfinite(bounds.right()) || !std::isfinite(bounds.bottom())
                || !bounds.intersects(windowBounds)) {
                enabled = false;
                break;
            }
            // Use window-local logical pixels, including fractional scales.
            // Inset by 1.0px before integer polygonization (qRound) so KWin's
            // discrete QRegion stays tucked behind the 1px antialiased border.
            const QRectF inset = bounds.width() > 2.0 && bounds.height() > 2.0
                ? bounds.adjusted(1.0, 1.0, -1.0, -1.0)
                : bounds;
            const qreal corner = qMin(qMax(qreal(0), radius - 1.0),
                                      qMin(inset.width(), inset.height()) / 2);
            QPainterPath path;
            path.addRoundedRect(inset, corner, corner);
            if (!windowBounds.contains(inset)) {
                path = path.intersected(clip);
            }
            const QRegion card = QRegion(path.toFillPolygon().toPolygon(), Qt::WindingFill)
                .intersected(windowRect);
            if (card.isEmpty()) {
                enabled = false;
                break;
            }
            mask |= card;
        }
    }
    // An empty QRegion means whole-window blur in KWindowEffects.
    // Explicitly disable in that case so the desktop gap stays clear.
    enabled = enabled && !mask.isEmpty();
    KWindowEffects::enableBlurBehind(window, enabled, enabled ? mask : QRegion());
    return enabled;
}

void PopupEffects::scheduleReassert(QQuickWindow *window)
{
    auto it = m_trackedWindows.find(window);
    if (it == m_trackedWindows.end() || !it->enabled || it->reassertQueued) {
        return;
    }
    it->reassertQueued = true;
    QPointer<QQuickWindow> guarded(window);
    QTimer::singleShot(0, this, [this, guarded]() {
        auto *win = guarded.data();
        if (!win) {
            return;
        }
        auto entry = m_trackedWindows.find(win);
        if (entry == m_trackedWindows.end()) {
            return;
        }
        entry->reassertQueued = false;
        if (entry->enabled && win->isVisible()) {
            applyTrackedBlur(win);
        }
    });
}

bool PopupEffects::eventFilter(QObject *watched, QEvent *event)
{
    auto *window = qobject_cast<QQuickWindow *>(watched);
    if (window && m_trackedWindows.contains(window)) {
        switch (event->type()) {
        case QEvent::Show:
        case QEvent::Resize:
        case QEvent::Expose:
        case QEvent::PlatformSurface: {
            // libplasma's DialogPrivate::updateTheme clears KWindowEffects blur
            // on NoBackground/StandardBackground dialogs during Show/Resize/Expose.
            // Re-apply right after the event completes and again after Wayland configure.
            scheduleReassert(window);
            if (event->type() == QEvent::Show || event->type() == QEvent::Resize) {
                QPointer<QQuickWindow> guarded(window);
                for (const int delayMs : {32, 80}) {
                    QTimer::singleShot(delayMs, this, [this, guarded]() {
                        if (auto *win = guarded.data(); win && win->isVisible() && m_trackedWindows.contains(win)) {
                            applyTrackedBlur(win);
                        }
                    });
                }
            }
            break;
        }
        default:
            break;
        }
    }
    return QObject::eventFilter(watched, event);
}

bool PopupEffects::setSplitPopupBlur(QQuickItem *content, QQuickItem *first, QQuickItem *second,
                                     qreal radius, bool enabled)
{
    QVariantList cards;
    if (first) {
        cards.append(QVariant::fromValue(first));
    }
    if (second && second != first) {
        cards.append(QVariant::fromValue(second));
    } else if (!first && second) {
        cards.append(QVariant::fromValue(second));
    }
    return setPopupCardsBlur(content, cards, radius, enabled && first != nullptr && second != nullptr);
}

bool PopupEffects::setPopupCardsBlur(QQuickItem *content, const QVariantList &rawCards,
                                     qreal radius, bool enabled)
{
    auto *window = content ? content->window() : nullptr;
    if (!window) {
        return false;
    }
    QList<QPointer<QQuickItem>> parsedCards;
    parsedCards.reserve(rawCards.size());
    for (const QVariant &v : rawCards) {
        auto *item = v.value<QQuickItem *>();
        if (!item) {
            item = qobject_cast<QQuickItem *>(v.value<QObject *>());
        }
        if (!item) {
            enabled = false;
            break;
        }
        parsedCards.append(item);
    }
    if (!enabled || parsedCards.isEmpty()) {
        if (m_trackedWindows.remove(window) > 0) {
            window->removeEventFilter(this);
        }
        if (window->isVisible()) {
            KWindowEffects::enableBlurBehind(window, false);
        }
        return false;
    }
    const bool alreadyTracked = m_trackedWindows.contains(window);
    TrackedBlur &entry = m_trackedWindows[window];
    entry.content = content;
    entry.cards = std::move(parsedCards);
    entry.radius = radius;
    entry.enabled = true;
    if (!alreadyTracked) {
        window->installEventFilter(this);
        connect(window, &QObject::destroyed, this, [this, window]() {
            m_trackedWindows.remove(window);
        });
    }
    if (!window->isVisible()) {
        scheduleReassert(window);
        return false;
    }
    const bool applied = applyTrackedBlur(window);
    scheduleReassert(window);
    return applied;
}
