import QtQuick
import "wired" as Cable
import "share" as Access
import "traffic" as Monitor

Item {
    id: routes
    required property var home
    anchors.fill: parent

    property int page: 0
    readonly property bool anyOpen: home.opened || !!(secondary.item && secondary.item.opened)
    function dismiss() {
        if (secondary.item && secondary.item.opened) secondary.item.close()
        if (home.opened) home.close()
    }
    function toggleHome() {
        if (anyOpen) dismiss()
        else navigate(0)
    }
    function navigate(index) {
        const current = secondary.item
        if (index === page && (index === 0 ? home.opened : current && current.opened)) return
        if (home.opened) home.close()
        if (current && current.opened) current.close()
        page = index
        const next = index === 0 ? home : secondary.item
        if (!next) return
        next.open()
        if (index === 1) next.openWired()
        if (index === 2 && next.hasHotspotSupport) next.selectTab("hotspot", false)
    }

    Loader {
        id: secondary
        anchors.fill: parent
        visible: false
        sourceComponent: [null, wired, sharing, traffic][routes.page]
    }
    Component { id: wired; Cable.Panel { bar: routes.home.bar; router: routes } }
    Component { id: sharing; Access.Panel { bar: routes.home.bar; router: routes } }
    Component { id: traffic; Monitor.BarWidget { bar: routes.home.bar; router: routes } }
}
