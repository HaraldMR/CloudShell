import qs.core
import qs.widgets
import qs.services
import QtQuick
import QtQuick.Layouts

// Mouse battery in the bar's status pill. Toggled in Settings > Integrations > Mouse battery
MouseArea {
    id: root
    readonly property bool warn: MouseBattery.isLow
    readonly property color colText: warn ? Appearance.colors.colError : Appearance.colors.colOnLayer1

    implicitWidth: row.implicitWidth
    implicitHeight: Appearance.sizes.barHeight
    hoverEnabled: !Config.options.bar.tooltips.clickToShow
    onContainsMouseChanged: if (containsMouse) MouseBattery.refresh()

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: 2
        // Dimmed while the mouse sleeps (showing its last reading)
        opacity: MouseBattery.connected ? 1 : 0.5

        MaterialSymbol {
            Layout.alignment: Qt.AlignVCenter
            text: "mouse"
            fill: 1
            iconSize: Appearance.font.pixelSize.larger
            color: root.colText
        }
        MaterialSymbol {
            Layout.alignment: Qt.AlignVCenter
            Layout.leftMargin: -3
            visible: MouseBattery.charging
            text: "bolt"
            fill: 1
            iconSize: Appearance.font.pixelSize.smaller
            color: root.colText
        }
        StyledText {
            Layout.alignment: Qt.AlignVCenter
            text: `${MouseBattery.level}%`
            font.pixelSize: Appearance.font.pixelSize.small
            color: root.colText
        }
    }

    StyledPopup {
        hoverTarget: root

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 4

            StyledPopupHeaderRow {
                icon: "mouse"
                label: MouseBattery.name || qsTr("Mouse")
            }
            StyledPopupValueRow {
                icon: "battery_android_full"
                label: qsTr("Battery:")
                value: `${MouseBattery.level}%`
            }
            StyledPopupValueRow {
                icon: MouseBattery.charging ? "bolt" : "battery_android_alert"
                label: qsTr("Status:")
                value: !MouseBattery.connected ? qsTr("Asleep") : MouseBattery.charging ? qsTr("Charging") : qsTr("Discharging")
            }
            StyledPopupValueRow {
                icon: MouseBattery.mode === "wired" ? "cable" : "wifi"
                label: qsTr("Connection:")
                value: MouseBattery.mode === "wired" ? qsTr("Cable") : qsTr("Wireless")
            }
            StyledPopupValueRow {
                visible: !MouseBattery.connected
                icon: "schedule"
                label: qsTr("Last reading:")
                value: Qt.formatTime(MouseBattery.updated, Config.options.time.format)
            }
        }
    }
}
