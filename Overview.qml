import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import "traffic" as Traffic

Column {
    id: overview
    required property var service
    required property var wired
    required property bool rates
    signal inspect(int page)
    function history(samples) {
        const count = Math.round(300 / (service?.interval || 2))
        const tail = samples.slice(-count)
        return Array(count - tail.length).fill(0).concat(tail)
    }
    property string sharing: qsTr("Checking…")
    spacing: Style.space(6)

    Process {
        id: probe
        command: ["iw", "dev"]
        running: overview.visible
        stdout: StdioCollector {
            onStreamFinished: overview.sharing = /type AP\b/.test(text) ? qsTr("Active")
                : text.trim() ? qsTr("Off") : qsTr("No radio")
        }
        onExited: code => { if (code) overview.sharing = qsTr("Unknown") }
    }
    Timer {
        running: overview.visible
        interval: 8000
        repeat: true
        onTriggered: probe.running = true
    }

    component Label: Text {
        textFormat: Text.PlainText
        font.family: Style.font.family
        font.pixelSize: Style.space(13)
        color: Commons.Color.foreground
        elide: Text.ElideRight
    }
    component Link: Rectangle {
        id: link
        required property int page
        required property string title
        required property string value
        implicitHeight: Style.space(34)
        color: mouse.containsMouse ? Qt.alpha(Commons.Color.accent, 0.12) : Qt.alpha(Commons.Color.foreground, 0.055)
        radius: Style.space(4)
        Accessible.role: Accessible.Button
        Accessible.name: title + " " + value
        Accessible.onPressAction: overview.inspect(page)
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Style.space(10)
            anchors.rightMargin: Style.space(10)
            Label { text: link.title; font.bold: true }
            Label { text: link.value; horizontalAlignment: Text.AlignRight; Layout.fillWidth: true; opacity: 0.8 }
            Label { text: "›"; color: Commons.Color.accent }
        }
        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: overview.inspect(link.page)
        }
        Shortcut {
            sequence: "Alt+" + (link.page + 1)
            enabled: overview.visible
            onActivated: overview.inspect(link.page)
        }
    }
    RowLayout {
        width: parent.width
        visible: overview.rates && !!overview.service
        Label { text: "↓ " + (overview.service?.rate(overview.service.rxRate) ?? "—"); color: Commons.Color.accent; font.bold: true }
        Label { text: "↑ " + (overview.service?.rate(overview.service.txRate) ?? "—"); Layout.fillWidth: true }
        Label { text: qsTr("All links · 5 min"); opacity: 0.65 }
    }
    Traffic.PixelGraph {
        width: parent.width
        height: Style.space(56)
        visible: overview.rates && !!overview.service
        rx: overview.history(overview.service?.recentRx ?? [])
        tx: overview.history(overview.service?.recentTx ?? [])
        rxColor: Commons.Color.accent
        txColor: Commons.Color.foreground
        labels: false
        cell: 3
    }
    Link {
        width: parent.width
        page: 3
        title: qsTr("Traffic")
        value: overview.service ? qsTr("%1 apps · %2 connections").arg(overview.service.apps.length).arg(overview.service.conns.length) : qsTr("Unavailable")
    }
    RowLayout {
        width: parent.width
        Link {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            page: 1
            title: qsTr("Wired")
            value: !overview.wired ? qsTr("No adapter") : overview.wired.connected ? qsTr("Connected") : qsTr("Offline")
        }
        Link {
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            page: 2
            title: qsTr("Hotspot")
            value: overview.sharing
        }
    }
}
