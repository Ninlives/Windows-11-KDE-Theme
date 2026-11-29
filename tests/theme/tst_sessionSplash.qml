// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtTest

Item {
    id: fixture
    width: 640
    height: 400
    TestCase {
        name: "WindowsSessionSplash"
        when: windowShown
        function test_ringCenteredAndAnimated() {
            // Both modes use the same session startup component.
            const path = "../../plasma/look-and-feel/org.kde.windowsmodern.dark/contents/splash/Splash.qml";
            const component = Qt.createComponent(path);
            tryVerify(() => component.status !== Component.Loading);
            verify(component.status === Component.Ready, component.errorString());
            const splash = component.createObject(fixture, {width: fixture.width, height: fixture.height});
            verify(splash !== null);
            const logo = findChild(splash, "wmSessionBootLogo");
            verify(logo !== null);
            compare(logo.x + logo.width / 2, splash.width / 2);
            const ring = findChild(splash, "wmSessionLoadingRing");
            verify(ring !== null);
            tryCompare(ring, "width", 42);
            compare(ring.x + ring.width / 2, splash.width / 2);
            verify(ring.y > logo.y + logo.height);
            compare(ring.arcMode, true);
            verify(findChild(ring, "wmLoadingArc") !== null);
            tryVerify(() => ring.phase > 0);
            splash.stage = 5;
            compare(splash.stage, 5);
            splash.destroy();
        }
    }
}
