// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtTest

Item {
    id: fixture
    width: 640
    height: 480
    TestCase {
        name: "WindowsSessionSplash"
        when: windowShown
        function test_signInWelcomeTransitionCenteredAndAnimated() {
            // KSplash runs after login password entry; verify it renders the
            // Windows 11 Sign-In Welcome transition instead of a black cold-boot screen.
            const path = "../../plasma/look-and-feel/org.kde.windowsmodern.dark/contents/splash/Splash.qml";
            const component = Qt.createComponent(path);
            tryVerify(() => component.status !== Component.Loading);
            verify(component.status === Component.Ready, component.errorString());
            const splash = component.createObject(fixture, {width: fixture.width, height: fixture.height});
            verify(splash !== null);
            verify(splash.color !== Qt.color("#000000"));
            compare(findChild(splash, "wmSessionBootLogo"), null);

            const form = findChild(splash, "wmWelcomeForm");
            const avatar = findChild(splash, "wmWelcomeAvatar");
            const name = findChild(splash, "wmWelcomeName");
            const ring = findChild(splash, "wmSessionLoadingRing");
            const welcomeText = findChild(splash, "wmWelcomeText");
            verify(form !== null && avatar !== null && name !== null && ring !== null && welcomeText !== null);
            tryVerify(() => form.height > 0 && form.height <= splash.height);
            compare(Math.round(form.x + form.width / 2), Math.round(splash.width / 2));
            verify(name.text.length > 0);
            verify(welcomeText.text === "Welcome" || welcomeText.text === "欢迎");
            tryCompare(ring, "width", 36);
            compare(ring.arcMode, true);
            verify(findChild(ring, "wmLoadingArc") !== null);
            tryVerify(() => ring.phase > 0);
            splash.stage = 5;
            compare(splash.stage, 5);
            splash.destroy();
        }
    }
}
