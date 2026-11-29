// SPDX-License-Identifier: GPL-2.0-or-later
#pragma once

#include <QFileSystemWatcher>
#include <QHash>
#include <QList>
#include <QObject>
#include <QPointer>
#include <QVariantList>
#include <KConfigWatcher>

class QQuickItem;
class QQuickWindow;

// Native KWin effects and settings observation, independent of popup
// focus policy and the tray's child-applet model.
class Q_DECL_HIDDEN PopupEffects final : public QObject
{
    Q_OBJECT

public:
    void startMonitoring();
    void setNotificationPopupSlide(QQuickItem *content);
    bool setSplitPopupBlur(QQuickItem *content, QQuickItem *first, QQuickItem *second,
                           qreal radius, bool enabled);
    bool setPopupCardsBlur(QQuickItem *content, const QVariantList &cards,
                           qreal radius, bool enabled);
    static bool transparencyEffectsEnabled();

Q_SIGNALS:
    void preferencesChanged();

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

private:
    struct TrackedBlur {
        QPointer<QQuickItem> content;
        QList<QPointer<QQuickItem>> cards;
        qreal radius = 0;
        bool enabled = false;
        bool reassertQueued = false;
    };

    void refreshTransparencyWatch();
    bool applyTrackedBlur(QQuickWindow *window);
    void scheduleReassert(QQuickWindow *window);

    KConfigWatcher::Ptr m_blurConfigWatcher;
    QFileSystemWatcher m_transparencyWatcher;
    QHash<QQuickWindow *, TrackedBlur> m_trackedWindows;
};
