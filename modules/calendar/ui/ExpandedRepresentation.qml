/*
    SPDX-FileCopyrightText: 2026 Jeysef
    SPDX-FileCopyrightText: 2026 Windows Modern contributors

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "code/popupGeometry.js" as PopupGeometry
import QtQuick.Window
import QtQuick.Controls as QQC2

import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents
import org.kde.kirigami as Kirigami

import "code/dateformat.js" as DateFormat
import "code/lunarCalendar.js" as LunarCalendar
import "code/clockMetrics.js" as ClockMetrics
import "code/controlMetrics.js" as ControlMetrics

FocusScope {
    id: expandedRoot
    required property var clockApplet
    property bool calendarExpanded: true

    LayoutMirroring.enabled: Application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    readonly property var clockTimeLocale: Plasmoid.configuration.use24hFormat === 1
        ? Qt.locale("en_US") : Qt.locale()
    // Match the translated UI language without changing LC_TIME.
    readonly property var calendarLocale: Qt.locale(DateFormat.calendarLocaleName(
        i18nc("@info calendar display locale (translate to a Qt locale name)", "system"),
        Qt.locale().name))

    readonly property bool showLunarHeader: LunarCalendar.isChineseLunarActive(
        Plasmoid.configuration.alternateCalendar, calendarLocale.name)
    readonly property string lunarDateSubtitle: showLunarHeader
        ? LunarCalendar.headerSubtitle(clockApplet.currentTime, calendarLocale.name)
        : ""

    Win11Palette { id: palette }

    property var splitBlurProvider: null
    property bool allowSplitAcrylic: false
    property bool splitAcrylic: false

    function applySplitBlur() {
        expandedRoot.splitAcrylic = expandedRoot.clockApplet.flyoutOpen
            && !!expandedRoot.splitBlurProvider
            && expandedRoot.splitBlurProvider.setSplitPopupBlur(expandedRoot,
                notificationPanel, calendarPanel, notificationPanel.radius,
                expandedRoot.allowSplitAcrylic);
        if (expandedRoot.clockApplet.flyoutOpen && expandedRoot.splitBlurProvider
                && typeof expandedRoot.splitBlurProvider.setNotificationPopupSlide === "function")
            expandedRoot.splitBlurProvider.setNotificationPopupSlide(expandedRoot);
    }

    function scheduleSplitBlur() {
        if (!blurUpdate) return;
        if (clockApplet && clockApplet.flyoutOpen && splitBlurProvider) {
            applySplitBlur();
            blurUpdate.restart();
            blurSettle.restart();
        } else {
            blurUpdate.stop();
            blurSettle.stop();
            if (!allowSplitAcrylic)
                splitAcrylic = false;
        }
    }

    Timer {
        id: blurUpdate
        interval: 16
        onTriggered: expandedRoot.applySplitBlur()
    }
    Timer {
        id: blurSettle
        interval: 48
        onTriggered: expandedRoot.applySplitBlur()
    }
    onWidthChanged: scheduleSplitBlur()
    onHeightChanged: scheduleSplitBlur()
    onSplitBlurProviderChanged: {
        if (!splitBlurProvider && splitAcrylic && clockApplet && clockApplet.flyoutOpen)
            clockApplet.closeFlyout();
        scheduleSplitBlur();
    }
    onAllowSplitAcrylicChanged: {
        if (!allowSplitAcrylic) {
            blurUpdate.stop();
            splitAcrylic = false;
            if (clockApplet && clockApplet.flyoutOpen && splitBlurProvider) {
                splitBlurProvider.setSplitPopupBlur(expandedRoot,
                    notificationPanel, calendarPanel, notificationPanel.radius, false);
            }
            return;
        }
        scheduleSplitBlur();
    }
    Connections {
        target: expandedRoot.splitBlurProvider
        ignoreUnknownSignals: true
        function onPopupBlurPreferencesChanged() {
            expandedRoot.splitAcrylic = false;
            expandedRoot.scheduleSplitBlur();
        }
    }
    Connections {
        target: expandedRoot.clockApplet
        function onFlyoutOpenChanged() { expandedRoot.scheduleSplitBlur(); }
    }

    // Windows 11 26H2 ActionCenter & Calendar split-flyout work-area layout:
    // - 12 DIP gap above taskbar + 12 DIP top screen margin = 24 DIP vertical inset
    // - 12 DIP gap between Notification Center card and Calendar card
    // - Calendar reserves its collapsed or expanded height; Notification Center
    //   sizes tightly to its actual content up to the remaining screen work-area
    //   height, scrolling ONLY once total height reaches the screen work area.
    readonly property int margin: 0
    readonly property int sectionGap: 12
    readonly property int sectionInset: 12
    readonly property int calendarHeaderHeight: lunarDateSubtitle.length > 0 ? 50 : 44
    readonly property int focusFooterHeight: 44
    readonly property int bodyInset: 10
    readonly property var focusSession: clockApplet.focusSession
    readonly property var panelScreen: clockApplet.popupScreenGeometry
    readonly property real rawScreenWidth: Number(panelScreen?.width || 0)
    readonly property real rawScreenHeight: Number(panelScreen?.height || 0)
    readonly property real effectiveScreenWidth: rawScreenWidth > 0 ? rawScreenWidth : (Screen.width > 0 ? Screen.width : 1280)
    readonly property real effectiveScreenHeight: rawScreenHeight > 0 ? rawScreenHeight : (Screen.height > 0 ? Screen.height : 960)
    readonly property bool verticalPanel: clockApplet.popupVerticalPanel === true
    readonly property real panelExtent: Math.max(0, Number(clockApplet.popupPanelExtent) || 48)
    readonly property int availableScreenHeight: PopupGeometry.availableExtent(effectiveScreenHeight,
        verticalPanel ? 0 : panelExtent, 32, 900)
    readonly property int configuredWidth: Math.max(240, Number(Plasmoid.configuration.expandedWidth) || ClockMetrics.flyoutDefaultWidth)
    readonly property int popupWidth: Math.min(configuredWidth, PopupGeometry.availableExtent(effectiveScreenWidth,
        verticalPanel ? panelExtent : 0, 24, configuredWidth))
    readonly property int notificationMinimum: history.minimumSectionHeight + 2 * sectionInset
    readonly property int collapsedCalendarHeight: calendarHeaderHeight + focusFooterHeight + 1
    readonly property real expandedBodyBudget: Math.max(0, availableScreenHeight
        - 2 * margin - sectionGap - notificationMinimum - collapsedCalendarHeight - 1 - 2 * bodyInset)
    readonly property bool calendarCanExpand: expandedBodyBudget >= calendarView.chromeHeight + 6 * 24
    readonly property bool calendarBodyShown: calendarExpanded && calendarCanExpand
    readonly property int calendarFixedHeight: collapsedCalendarHeight
        + (calendarBodyShown ? 1 + 2 * bodyInset : 0)
    readonly property int targetDayRowHeight: showLunarHeader ? 38 : 36
    readonly property int calendarPanelHeight: Math.max(calendarFixedHeight, Math.min(
        Math.max(calendarFixedHeight, availableScreenHeight - sectionGap - notificationMinimum),
        Math.ceil(calendarFixedHeight + (calendarBodyShown ? calendarView.naturalHeight : 0))))
    readonly property int maxNotificationPanelHeight: Math.max(notificationMinimum,
        availableScreenHeight - sectionGap - calendarPanelHeight)
    readonly property int notificationPanelHeight: Math.max(notificationMinimum, Math.min(
        maxNotificationPanelHeight,
        history.preferredSectionHeight + 2 * sectionInset))
    readonly property int popupHeight: Math.min(availableScreenHeight,
        notificationPanelHeight + sectionGap + calendarPanelHeight + 2 * margin)

    implicitWidth: popupWidth
    implicitHeight: popupHeight
    Layout.minimumWidth: popupWidth
    Layout.preferredWidth: popupWidth
    Layout.maximumWidth: popupWidth
    Layout.minimumHeight: popupHeight
    Layout.preferredHeight: popupHeight
    Layout.maximumHeight: popupHeight
    clip: true
    focus: true
    Keys.onEscapePressed: event => {
        if (history.actionMenuOpen) {
            history.closeActionMenu();
        } else {
            clockApplet.closeFlyout();
        }
        event.accepted = true;
    }

    Connections {
        target: expandedRoot.clockApplet
        ignoreUnknownSignals: true
        function onFlyoutOpenChanged() {
            if (!expandedRoot.clockApplet.flyoutOpen)
                history.closeActionMenu();
        }
    }

    readonly property real calendarBodyBudget: expandedBodyBudget

    ColumnLayout {
        id: mainColumn
        objectName: "wmClockContent"
        anchors.fill: parent
        anchors.margins: expandedRoot.margin
        spacing: expandedRoot.sectionGap

        Rectangle {
            id: notificationPanel
            objectName: "wmNotificationPanel"
            Layout.fillWidth: true
            Layout.preferredHeight: expandedRoot.notificationPanelHeight
            Layout.minimumHeight: Layout.preferredHeight
            Layout.maximumHeight: Layout.preferredHeight
            radius: ClockMetrics.flyoutCardRadius
            color: expandedRoot.splitAcrylic ? palette.acrylicPanel : palette.detachedPanel
            onXChanged: expandedRoot.scheduleSplitBlur()
            onYChanged: expandedRoot.scheduleSplitBlur()
            onWidthChanged: expandedRoot.scheduleSplitBlur()
            onHeightChanged: expandedRoot.scheduleSplitBlur()
            onRadiusChanged: expandedRoot.scheduleSplitBlur()
            border.width: ClockMetrics.flyoutCardBorderWidth
            border.color: palette.surfaceBorder

            NotificationHistory {
                id: history
                anchors.fill: parent
                anchors.margins: expandedRoot.sectionInset
                currentTime: expandedRoot.clockApplet.currentTime
                notificationsAvailable: expandedRoot.clockApplet.notificationsAvailable
                effectiveDnd: expandedRoot.clockApplet.notificationsInhibited
                notificationModel: expandedRoot.clockApplet.notificationModel
                settings: expandedRoot.clockApplet.notificationSettings
                timeLocale: expandedRoot.clockTimeLocale
                timeFormat: expandedRoot.clockApplet.timeFormat || "h:mm AP"
                onCloseHostRequested: expandedRoot.clockApplet.closeFlyout()
                onOpenExternalWindowRequested: {
                    if (typeof expandedRoot.clockApplet.closeFlyoutForExternalWindow === "function")
                        expandedRoot.clockApplet.closeFlyoutForExternalWindow();
                    else
                        expandedRoot.clockApplet.closeFlyout();
                }
            }
        }

        Rectangle {
            id: calendarPanel
            objectName: "wmCalendarPanel"
            Layout.fillWidth: true
            Layout.preferredHeight: expandedRoot.calendarPanelHeight
            Layout.minimumHeight: Layout.preferredHeight
            Layout.maximumHeight: Layout.preferredHeight
            radius: ClockMetrics.flyoutCardRadius
            color: expandedRoot.splitAcrylic ? palette.acrylicPanel : palette.detachedPanel
            onXChanged: expandedRoot.scheduleSplitBlur()
            onYChanged: expandedRoot.scheduleSplitBlur()
            onWidthChanged: expandedRoot.scheduleSplitBlur()
            onHeightChanged: expandedRoot.scheduleSplitBlur()
            onRadiusChanged: expandedRoot.scheduleSplitBlur()
            border.width: ClockMetrics.flyoutCardBorderWidth
            border.color: palette.surfaceBorder

            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                anchors.topMargin: expandedRoot.calendarHeaderHeight
                radius: Math.max(0, calendarPanel.radius - 1)
                topLeftRadius: 0
                topRightRadius: 0
                color: palette.calendarBodyTint
            }

            ColumnLayout {
                id: calendarContent
                anchors.fill: parent
                spacing: 0

                RowLayout {
                    id: dateRow
                    Layout.fillWidth: true
                    Layout.leftMargin: expandedRoot.sectionInset
                    Layout.rightMargin: expandedRoot.sectionInset
                    Layout.preferredHeight: expandedRoot.calendarHeaderHeight
                    Layout.minimumHeight: Layout.preferredHeight
                    Layout.maximumHeight: Layout.preferredHeight
                    spacing: 8

                    MouseArea {
                        id: todayHeaderButton
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        activeFocusOnTab: true
                        Accessible.role: Accessible.Button
                        Accessible.name: dateHeader.text + (lunarHeaderLabel.visible ? " " + lunarHeaderLabel.text : "")
                        Accessible.onPressAction: calendarView.resetToToday()
                        Keys.onReturnPressed: calendarView.resetToToday()
                        Keys.onEnterPressed: calendarView.resetToToday()
                        Keys.onSpacePressed: calendarView.resetToToday()
                        onClicked: {
                            if (!expandedRoot.calendarExpanded && expandedRoot.calendarCanExpand)
                                expandedRoot.calendarExpanded = true;
                            calendarView.resetToToday();
                        }

                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            x: -6
                            width: Math.min(parent.width + 8, dateHeaderColumn.implicitWidth + 12)
                            height: parent.height - 10
                            radius: ControlMetrics.controlCornerRadius
                            color: todayHeaderButton.containsPress ? palette.pressed
                                : (todayHeaderButton.containsMouse || todayHeaderButton.activeFocus ? palette.hover : "transparent")
                        }

                        ColumnLayout {
                            id: dateHeaderColumn
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 1

                            PlasmaComponents.Label {
                                id: dateHeader
                                objectName: "wmCalendarDateHeading"
                                Layout.fillWidth: true
                                verticalAlignment: Text.AlignVCenter
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                text: DateFormat.calendarLongDate(expandedRoot.calendarLocale,
                                    expandedRoot.clockApplet.currentTime, Locale.LongFormat)
                                color: palette.text
                                font.pixelSize: 14
                            }

                            PlasmaComponents.Label {
                                id: lunarHeaderLabel
                                objectName: "wmCalendarLunarHeading"
                                visible: expandedRoot.lunarDateSubtitle.length > 0
                                Layout.fillWidth: true
                                verticalAlignment: Text.AlignVCenter
                                textFormat: Text.PlainText
                                elide: Text.ElideRight
                                text: expandedRoot.lunarDateSubtitle
                                color: palette.textSecondary
                                font.pixelSize: 11
                            }
                        }
                    }

                    FlyoutButton {
                        Layout.preferredWidth: textFallback ? Math.min(88, implicitWidth) : ClockMetrics.compactActionButtonExtent
                        Layout.preferredHeight: ClockMetrics.compactActionButtonExtent
                        missingIconText: expandedRoot.calendarBodyShown ? i18n("Hide") : i18n("Show")
                        enabled: expandedRoot.calendarCanExpand
                        text: expandedRoot.calendarBodyShown ? i18n("Collapse calendar") : i18n("Expand calendar")
                        nativeIconName: expandedRoot.calendarBodyShown ? "go-down-symbolic" : "go-up-symbolic"
                        display: PlasmaComponents.AbstractButton.IconOnly
                        onClicked: expandedRoot.calendarExpanded = !expandedRoot.calendarExpanded
                        PlasmaComponents.ToolTip { text: parent.text }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    visible: expandedRoot.calendarBodyShown
                    color: palette.panelBorder
                }

                ColumnLayout {
                    id: calendarBody
                    Layout.fillWidth: true
                    Layout.leftMargin: expandedRoot.sectionInset
                    Layout.rightMargin: expandedRoot.sectionInset
                    Layout.topMargin: visible ? expandedRoot.bodyInset : 0
                    Layout.bottomMargin: visible ? expandedRoot.bodyInset : 0
                    visible: expandedRoot.calendarBodyShown
                    spacing: 6

                    CalendarView {
                        id: calendarView
                        objectName: "wmCalendarSection"
                        calendarLocale: expandedRoot.calendarLocale
                        applet: expandedRoot.clockApplet
                        Layout.fillWidth: true
                        focus: expandedRoot.calendarBodyShown
                        dayHeightLimit: Math.max(24, Math.min(expandedRoot.targetDayRowHeight, Math.floor(
                            (expandedRoot.calendarBodyBudget - chromeHeight) / 6)))
                        Layout.preferredHeight: naturalHeight
                        Layout.minimumHeight: Layout.preferredHeight
                        Layout.maximumHeight: Layout.preferredHeight
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: 1
                    color: palette.panelBorder
                }

                RowLayout {
                    id: focusRow
                    objectName: "wmFocusFooter"
                    Layout.fillWidth: true
                    Layout.leftMargin: expandedRoot.sectionInset
                    Layout.rightMargin: expandedRoot.sectionInset
                    Layout.preferredHeight: expandedRoot.focusFooterHeight
                    Layout.minimumHeight: Layout.preferredHeight
                    Layout.maximumHeight: Layout.preferredHeight
                    spacing: 6

                    readonly property bool running: !!expandedRoot.focusSession && expandedRoot.focusSession.running

                    FlyoutButton {
                        objectName: "wmFocusDecrease"
                        visible: !focusRow.running
                        Layout.preferredWidth: 26
                        Layout.preferredHeight: 26
                        enabled: !!expandedRoot.focusSession && expandedRoot.focusSession.canStart
                            && expandedRoot.focusSession.durationMinutes > 5
                        text: i18n("Decrease focus duration")
                        nativeIconName: "list-remove"
                        missingIconText: "−"
                        display: PlasmaComponents.AbstractButton.IconOnly
                        onClicked: expandedRoot.focusSession.adjust(-5)
                        PlasmaComponents.ToolTip { text: parent.text }
                    }
                    PlasmaComponents.Label {
                        objectName: "wmFocusDuration"
                        visible: !focusRow.running
                        Layout.preferredWidth: 76
                        horizontalAlignment: Text.AlignHCenter
                        textFormat: Text.PlainText
                        text: i18n("%1 mins", expandedRoot.focusSession ? expandedRoot.focusSession.durationMinutes : 30)
                        color: palette.text
                        font.pixelSize: 13
                        font.features: { "tnum": 1 }
                    }
                    FlyoutButton {
                        objectName: "wmFocusIncrease"
                        visible: !focusRow.running
                        Layout.preferredWidth: 26
                        Layout.preferredHeight: 26
                        enabled: !!expandedRoot.focusSession && expandedRoot.focusSession.canStart
                            && expandedRoot.focusSession.durationMinutes < 240
                        text: i18n("Increase focus duration")
                        nativeIconName: "list-add"
                        missingIconText: "+"
                        display: PlasmaComponents.AbstractButton.IconOnly
                        onClicked: expandedRoot.focusSession.adjust(5)
                        PlasmaComponents.ToolTip { text: parent.text }
                    }

                    PlasmaComponents.Label {
                        objectName: "wmFocusRunningLabel"
                        visible: focusRow.running
                        Layout.fillWidth: true
                        text: i18n("Focusing")
                        color: palette.text
                        font.pixelSize: 14
                        Accessible.description: expandedRoot.focusSession ? expandedRoot.focusSession.countdown : ""
                        HoverHandler { id: focusRemainingHover }
                        PlasmaComponents.ToolTip {
                            visible: focusRemainingHover.hovered && focusRow.running
                            text: expandedRoot.focusSession ? expandedRoot.focusSession.countdown : ""
                        }
                    }

                    Item { Layout.fillWidth: !focusRow.running; visible: !focusRow.running }

                    FlyoutButton {
                        objectName: "wmFocusButton"
                        enabled: !!expandedRoot.focusSession && (focusRow.running || expandedRoot.focusSession.canStart)
                        Layout.preferredHeight: 26
                        text: focusRow.running ? i18n("End session") : i18n("Focus")
                        nativeIconName: focusRow.running ? "media-playback-stop" : "media-playback-start"
                        Accessible.description: !enabled ? i18n("Notification service not available") : text
                        onClicked: {
                            if (focusRow.running)
                                expandedRoot.focusSession.stop();
                            else
                                expandedRoot.focusSession.start();
                        }
                    }
                }
            }
        }
    }
}
