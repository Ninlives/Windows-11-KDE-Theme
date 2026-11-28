/*
    SPDX-FileCopyrightText: 2013 Aurélien Gâteau <agateau@kde.org>
    SPDX-FileCopyrightText: 2013-2015 Eike Hein <hein@kde.org>
    SPDX-FileCopyrightText: 2017 Ivan Cukic <ivan.cukic@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

.pragma library

// Resolve a stable favorite id for a model entry. Some entries leave
// favoriteId empty (e.g. transient runner results), so fall back to the
// url — both are accepted by the favorites model.
function resolveFavoriteId(favoriteId, url) {
    if (favoriteId !== undefined && favoriteId !== null && favoriteId !== "") {
        return favoriteId;
    }
    if (url !== undefined && url !== null && url !== "") {
        return url.toString();
    }
    return "";
}

// KRunner service matches expose the real desktop-file URL. Display names
// are localized, non-unique, and are never a valid application identity.
function findAppByUrls(entries, urls) {
    if (!urls || !urls.length) return null;
    const identities = Array.from(urls, url => String(url)).filter(Boolean);
    const matches = entries.filter(entry => {
        const identity = String(entry.url || "");
        return identity && identities.includes(identity);
    });
    return matches.length === 1 ? matches[0] : null;
}

// Build the full context-menu action list for an app: the app's own
// actions (Run in terminal, Uninstall, …) followed by a pin/unpin
// favorite action.  Used by both the All Apps list and search results so
// the right-click menu is identical for the same app in either place.
function buildAppActions(i18n, favoriteModel, favoriteId, url, actionList) {
    var acts = [];

    if (actionList && actionList.length > 0) {
        for (var i = 0; i < actionList.length; i++) {
            acts.push(actionList[i]);
        }
    }

    var favId = resolveFavoriteId(favoriteId, url);
    var favActions = createFavoriteActions(i18n, favoriteModel, favId);
    if (favActions) {
        if (acts.length > 0) acts.push({ "type": "separator" });
        acts = acts.concat(favActions);
    }

    return acts;
}

function createFavoriteActions(i18n, favoriteModel, favoriteId) {
    if (!favoriteModel || !favoriteModel.enabled || !favoriteId) {
        return null;
    }

    if (favoriteModel.activities === undefined
        || !favoriteModel.activities.hasOwnProperty("runningActivities")
        || favoriteModel.activities.runningActivities.length <= 1) {

        var action = {};

        if (favoriteModel.isFavorite(favoriteId)) {
            action.text = i18n("Remove from Favorites");
            action.icon = "window-unpin-symbolic";
            action.actionId = "_kicker_favorite_remove";
        } else if (favoriteModel.maxFavorites === -1
                   || favoriteModel.count < favoriteModel.maxFavorites) {
            action.text = i18n("Add to Favorites");
            action.icon = "window-pin-symbolic";
            action.actionId = "_kicker_favorite_add";
        } else {
            return null;
        }

        action.actionArgument = { favoriteModel: favoriteModel, favoriteId: favoriteId };

        return [action];
    }

    var actions = [];
    var linkedActivities = favoriteModel.linkedActivitiesFor(favoriteId);
    var activities = favoriteModel.activities.runningActivities;

    var linkedToAllActivities = linkedActivities.indexOf(":global") !== -1;

    actions.push({
        text: i18n("On All Activities"),
        checkable: true,
        actionId: linkedToAllActivities
            ? "_kicker_favorite_remove_from_activity"
            : "_kicker_favorite_set_to_activity",
        checked: linkedToAllActivities,
        actionArgument: {
            favoriteModel: favoriteModel,
            favoriteId: favoriteId,
            favoriteActivity: ""
        }
    });

    var addActivityItem = function (activityId, activityName) {
        var linkedToThisActivity = linkedActivities.indexOf(activityId) !== -1;

        actions.push({
            text: activityName,
            checkable: true,
            checked: linkedToThisActivity && !linkedToAllActivities,
            actionId: linkedToAllActivities
                ? "_kicker_favorite_set_to_activity"
                : linkedToThisActivity
                    ? "_kicker_favorite_remove_from_activity"
                    : "_kicker_favorite_add_to_activity",
            actionArgument: {
                favoriteModel: favoriteModel,
                favoriteId: favoriteId,
                favoriteActivity: activityId
            }
        });
    };

    addActivityItem(favoriteModel.activities.currentActivity,
                    i18n("On the Current Activity"));

    actions.push({ "type": "separator", "actionId": "_kicker_favorite_separator" });

    activities.forEach(function (activityId) {
        addActivityItem(activityId, favoriteModel.activityNameForId(activityId));
    });

    return [{
        text: i18n("Show in Favorites"),
        icon: "window-pin-symbolic",
        subActions: actions
    }];
}

// Map Kicker/Start context-menu action identities and known KCM jump-list
// icon names to imported Windows 11 Segoe Fluent native glyph roles.
function actionIconRole(action) {
    if (!action || action.type === "separator")
        return "";
    if (action.checkable)
        return action.checked ? "emblem-ok-symbolic" : "";

    const actionId = typeof action.actionId === "string" ? action.actionId : "";
    switch (actionId) {
    case "_kicker_favorite_remove":
        return "window-unpin-symbolic";
    case "_kicker_favorite_add":
    case "addToTaskManager":
        return "window-pin-symbolic";
    case "addToDesktop":
    case "addToPanel":
        return "list-add-symbolic";
    case "editApplication":
        return "document-edit-symbolic";
    case "manageApplication":
        return "edit-delete-symbolic";
    case "_kicker_forgetRecentDocuments":
    case "forget":
    case "forgetAll":
        return "list-remove-symbolic";
    case "_kicker_fileItem_openWith":
    case "_milou_open":
        return "document-open-symbolic";
    case "openNewWindow":
    case "new-window":
        return "window-new-symbolic";
    case "new-tab":
        return "tab-new-symbolic";
    case "_kicker_fileItem_properties":
        return "help-about-symbolic";
    case "hideApplication":
        return "view-hidden-symbolic";
    case "unhideSiblingApplications":
    case "unhideChildApplications":
        return "view-visible-symbolic";
    case "_kicker_recentDocument":
        return "";
    default:
        break;
    }

    const rawIcon = typeof action.icon === "string"
        ? action.icon
        : (typeof action.iconName === "string" ? action.iconName : "");
    if (!rawIcon) {
        if (actionId === "_kicker_jumpListAction")
            return "configure-symbolic";
        return "";
    }
    const clean = rawIcon.trim().replace(/\.svg$/i, "").replace(/^.*\//, "");
    if (clean === "krunner" || clean === "org.kde.krunner" || clean === "plasma-search" || clean === "baloo")
        return "plasma-search-symbolic";
    if (clean === "preferences-desktop-theme-global")
        return "preferences-desktop-theme-symbolic";
    if (clean === "preferences-system-power-management")
        return "battery-symbolic";
    if (clean === "ktip" || clean === "dialog-information")
        return "help-about-symbolic";
    if (clean === "redshift-status-on" || clean === "lighttable")
        return "wm-night-light-symbolic";
    if (clean === "fcitx")
        return "input-keyboard-symbolic";
    if (clean === "bookmark-remove")
        return "window-unpin-symbolic";
    if (clean === "bookmark-new" || clean === "favorite")
        return "window-pin-symbolic";
    return clean;
}

function triggerAction(model, index, actionId, actionArgument) {
    if (actionId.indexOf("_kicker_favorite_") === 0) {
        handleFavoriteAction(actionId, actionArgument);
        return;
    }

    if (model && typeof model.trigger === "function") {
        return model.trigger(index, actionId, actionArgument) === true;
    }

    return false;
}

function handleFavoriteAction(actionId, actionArgument) {
    if (!actionArgument) return;

    var favoriteId = actionArgument.favoriteId;
    var favoriteModel = actionArgument.favoriteModel;

    if (favoriteModel === null || favoriteId === null) {
        return;
    }

    if (actionId === "_kicker_favorite_remove") {
        favoriteModel.removeFavorite(favoriteId);
    } else if (actionId === "_kicker_favorite_add") {
        favoriteModel.addFavorite(favoriteId);
    } else if (actionId === "_kicker_favorite_remove_from_activity") {
        favoriteModel.removeFavoriteFrom(favoriteId, actionArgument.favoriteActivity);
    } else if (actionId === "_kicker_favorite_add_to_activity") {
        favoriteModel.addFavoriteTo(favoriteId, actionArgument.favoriteActivity);
    } else if (actionId === "_kicker_favorite_set_to_activity") {
        favoriteModel.setFavoriteOn(favoriteId, actionArgument.favoriteActivity);
    }
}
