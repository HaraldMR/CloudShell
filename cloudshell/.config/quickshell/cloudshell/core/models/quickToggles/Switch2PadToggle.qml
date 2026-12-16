import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.services
import qs.core
import qs.core.functions
import qs.widgets

QuickToggleModel {
    id: root
    readonly property string command: Deps.expand(Config.options.integrations.switch2Pad.command)
    name: qsTr("Switch 2 Pro Controller")
    statusText: toggleProc.running ? qsTr("Switching...") : (toggled ? qsTr("On") : qsTr("Off"))
    toggled: false
    available: Deps.fileExists(Config.options.integrations.switch2Pad.command)
    icon: "stadia_controller"

    mainAction: () => {
        if (toggleProc.running)
            return;
        root.toggled = !root.toggled;
        toggleProc.command = [root.command, root.toggled ? "on" : "off"];
        toggleProc.running = true;
    }

    altAction: () => {
        Quickshell.execDetached(["kitty", "--title", "Pair Switch 2 Pro Controller", "-e", "bash", "-c", `${root.command} pair; echo; read -rp "Press Enter to close"`]);
        pairStateTimer.restart();
    }

    Process {
        id: toggleProc
        onExited: (exitCode, exitStatus) => {
            if (exitCode !== 0) {
                Quickshell.execDetached(["notify-send", qsTr("Switch 2 Pro Controller"), qsTr("Failed to toggle. Check <tt>switch2-pad status</tt>"), "-a", "Shell"]);
            }
            fetchActiveState.running = true;
        }
    }

    Process {
        id: fetchActiveState
        running: root.available
        command: [root.command, "status"]
        stdout: StdioCollector {
            id: statusCollector
            onStreamFinished: root.toggled = statusCollector.text.includes("ON")
        }
    }

    // Pairing restarts the bridge, so refresh the state while the pairing window is open
    Timer {
        id: pairStateTimer
        interval: 3000
        repeat: true
        property int ticks: 0
        onTriggered: {
            fetchActiveState.running = true;
            if (++ticks >= 15) {
                ticks = 0;
                stop();
            }
        }
    }

    tooltipText: qsTr("Connect the Switch 2 Pro Controller over Bluetooth. Right-click to pair")
}
