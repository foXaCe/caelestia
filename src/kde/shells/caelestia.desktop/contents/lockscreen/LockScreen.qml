
import QtQuick
import Caelestia
import Caelestia.Services
import Qt.labs.platform as Platform
import M3Shapes

Item {
    id: root

    property bool locked: true
    property bool viewVisible: false
    property string notification

    signal clearPassword()
    signal notificationRepeated()

    // kscreenlocker runs in its own process: the shell's translator is not
    // installed here. Point the Caelestia translator at the user catalogue
    // and follow the session language.
    Component.onCompleted: {
        const base = Platform.StandardPaths.writableLocation(Platform.StandardPaths.GenericConfigLocation);
        // writableLocation() already returns a file:// URL.
        Translations.extraSearchPaths = [base + "/quickshell/caelestia/translations"];
        Translations.language = "system";
    }

    onViewVisibleChanged: {
        if (!viewVisible) {
            root.clearPassword();
            return;
        }
        if (viewVisible && lockScreenUi && lockScreenUi.ready && typeof lockScreenUi.ensureAuthenticating === "function") {
            lockScreenUi.ensureAuthenticating();
            if (lockScreenUi.activePasswordPill)
                lockScreenUi.activePasswordPill.forceActiveFocus();
        }
    }

    LayoutMirroring.enabled: Application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true
    implicitWidth: 800
    implicitHeight: 600

    LockScreenUi {
        id: lockScreenUi

        anchors.fill: parent
        viewVisible: root.viewVisible
    }
}
