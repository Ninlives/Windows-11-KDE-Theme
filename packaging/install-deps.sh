#!/bin/bash
# ───────────────────────────────────────────────────────────────────
#  install-deps.sh — everything the other components need, in one go
#
#  Kvantum (widget style) and the C++ build dependencies of System Tray,
#  Icon Tasks, Desktop Context Menu, and KWin Rounded Corners & Materials.
#  Only missing packages are installed; one password prompt.
# ───────────────────────────────────────────────────────────────────
# shellcheck source=scripts/install-lib.sh
source "$(dirname "$0")/install-lib.sh"

if command -v dnf &>/dev/null; then
    runtime_pkgs=(kvantum python3-pillow python3-fonttools python3-gobject)
    build_pkgs=(gcc-c++ cmake extra-cmake-modules
                qt6-qtbase-devel qt6-qtbase-private-devel qt6-qtdeclarative-devel
                kf6-kpackage-devel kf6-kconfig-devel kf6-ki18n-devel kf6-kcoreaddons-devel
                kf6-kwindowsystem-devel kf6-kio-devel kf6-kiconthemes-devel kf6-kitemmodels-devel
                kf6-kservice-devel kf6-kxmlgui-devel kf6-kglobalaccel-devel kf6-kjobwidgets-devel kf6-kcmutils-devel
                kf6-knotifications-devel
                libplasma-devel plasma-workspace-devel plasma-activities-devel plasma-activities-stats-devel
                libksysguard-devel kwin-devel libepoxy-devel)
elif command -v pacman &>/dev/null; then
    runtime_pkgs=(kvantum python-pillow python-fonttools python-gobject)
    build_pkgs=(gcc cmake extra-cmake-modules qt6-base qt6-declarative
                kpackage kconfig ki18n kcoreaddons kwindowsystem kio kiconthemes kitemmodels kservice kxmlgui kglobalaccel
                kjobwidgets kcmutils knotifications plasma-activities plasma-activities-stats
                libplasma plasma-workspace libksysguard kwin libepoxy dbusmenu-qt6)
elif command -v apt-get &>/dev/null; then
    runtime_pkgs=(qt6-style-kvantum python3-pil python3-fonttools python3-gi)
    build_pkgs=(g++ cmake extra-cmake-modules qt6-base-dev qt6-base-private-dev qt6-declarative-dev
                libkf6package-dev libkf6config-dev libkf6i18n-dev libkf6coreaddons-dev libkf6windowsystem-dev libkf6kio-dev
                libkf6iconthemes-dev libkf6itemmodels-dev libkf6service-dev libkf6xmlgui-dev libkf6globalaccel-dev
                libkf6jobwidgets-dev libkf6kcmutils-dev libkf6notifications-dev
                libplasma-dev plasma-workspace-dev libplasmaactivities-dev libplasmaactivitiesstats-dev
                libksysguard-dev kwin-dev libepoxy-dev)
elif command -v zypper &>/dev/null; then
    runtime_pkgs=(kvantum-manager libqt6-kvantum python3-Pillow python3-fonttools python3-gobject)
    build_pkgs=(gcc-c++ cmake extra-cmake-modules
                qt6-base-devel qt6-base-private-devel qt6-declarative-devel
                kf6-kpackage-devel kf6-kconfig-devel kf6-ki18n-devel kf6-kcoreaddons-devel
                kf6-kwindowsystem-devel kf6-kio-devel kf6-kiconthemes-devel kf6-kitemmodels-devel
                kf6-kservice-devel kf6-kxmlgui-devel kf6-kglobalaccel-devel kf6-kjobwidgets-devel
                kf6-kcmutils-devel kf6-knotifications-devel
                libplasma6-devel plasma6-workspace-devel plasma6-activities-devel plasma6-activities-stats-devel
                libksysguard6-devel kwin6-devel libepoxy-devel)
else
    warn "Unknown package manager: install Kvantum and the KF6/Plasma6/KWin6 C++ build headers"
    warn "listed in README.md and plasma/applets/org.kde.windowsmodern.{systemtray,icontasks}/BUILD.md."
    exit 0
fi

if prebuilt_available; then
    # This release has the C++ plugins prebuilt for this system: no compiler.
    info "Dependencies (Kvantum; prebuilt plugins, no build tools)..."
    install_packages "${runtime_pkgs[@]}" || { err "Required runtime dependencies could not be installed."; exit 1; }
else
    info "Dependencies (Kvantum and C++ plugin build headers)..."
    install_packages "${runtime_pkgs[@]}" "${build_pkgs[@]}" || { err "Required runtime or build dependencies could not be installed."; exit 1; }
fi
