pragma Singleton
pragma ComponentBehavior: Bound

import qs.core
import qs.services
import QtQuick
import Quickshell
import Quickshell.Io

/**
 * Battery of a wireless mouse, read with `mouse-battery --json` (scripts/.local/bin in the dotfiles).
 * Sends a notification when it runs low and feeds the bar icon (modules/bar/MouseBatteryIndicator.qml).
 * While the mouse sleeps it doesn't answer, so the last reading is kept.
 */
Singleton {
    id: root
    readonly property var options: Config.options.integrations.mouseBattery
    readonly property bool scriptFound: Deps.fileExists(options.command)
    readonly property bool active: scriptFound && (options.showInBar || options.notify)

    property bool found: false // a supported mouse or its dongle is plugged in
    property bool connected: false // the mouse answered the last check
    property bool hasReading: false // the values below hold a real reading
    property string name: ""
    property int level: 0
    property bool charging: false
    property string mode: "" // "wired" | "wireless"
    property int voltage: 0
    property date updated
    property string error: ""

    readonly property bool shownInBar: options.showInBar && scriptFound && found && hasReading
    readonly property bool isLow: hasReading && !charging && level <= options.low
    readonly property bool isCritical: hasReading && !charging && level <= options.critical

    // Notify once per discharge; re-armed by charging or the level clearly recovering
    property bool lowNotified: false
    property bool criticalNotified: false

    function refresh() {
        if (root.active && !checkProc.running)
            checkProc.running = true;
    }

    function apply(result) {
        root.found = result.found === true;
        root.error = result.error ?? "";
        root.connected = result.connected === true;
        if (!root.found)
            root.hasReading = false;
        if (result.name)
            root.name = result.name;
        if (!root.connected)
            return;
        root.level = result.level;
        root.charging = result.charging;
        root.mode = result.mode;
        root.voltage = result.voltage_mv;
        root.updated = new Date();
        root.hasReading = true;
        root.checkLevel();
    }

    function checkLevel() {
        if (root.charging || root.level > root.options.low + 5)
            root.lowNotified = false;
        if (root.charging || root.level > root.options.critical + 3)
            root.criticalNotified = false;
        if (!root.options.notify)
            return;

        if (root.isCritical && !root.criticalNotified) {
            root.criticalNotified = root.lowNotified = true;
            root.notify(qsTr("Mouse battery critically low"), qsTr("%1 is at %2%. Charge it now").arg(root.name).arg(root.level), "critical", "suspend-error");
        } else if (root.isLow && !root.lowNotified) {
            root.lowNotified = true;
            root.notify(qsTr("Mouse battery low"), qsTr("%1 is at %2%. Consider charging it").arg(root.name).arg(root.level), "normal", "dialog-warning");
        }
    }

    function notify(summary, body, urgency, sound) {
        Quickshell.execDetached(["notify-send", summary, body, "-u", urgency, "-a", "Shell", "-i", "input-mouse", "--hint=int:transient:1"]);
        if (Config.options.sounds.battery)
            Audio.playSystemSound(sound);
    }

    Timer {
        interval: Math.max(10, root.options.interval) * 1000
        running: root.active
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }

    Process {
        id: checkProc
        command: [Deps.expand(root.options.command), "--json"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.apply(JSON.parse(this.text));
                } catch (e) {
                    root.error = this.text.trim() || String(e);
                }
            }
        }
    }

    IpcHandler {
        target: "mouseBattery"
        function refresh(): void {
            root.refresh();
        }
        function status(): string {
            return JSON.stringify({
                found: root.found,
                connected: root.connected,
                name: root.name,
                level: root.level,
                charging: root.charging,
                mode: root.mode,
                error: root.error
            });
        }
    }
}
