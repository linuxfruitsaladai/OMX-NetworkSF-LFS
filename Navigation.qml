import QtQuick
import qs.Commons
import qs.Commons as Commons

Item {
    id: back
    required property int current
    signal navigate(int page)
    width: parent.width
    height: Style.space(34)
    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: qsTr("‹  Network overview")
        color: Commons.Color.accent
        font.family: Style.font.family
        font.pixelSize: Style.space(14)
        font.underline: pointer.containsMouse
    }
    MouseArea {
        id: pointer
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: back.navigate(0)
    }
    Shortcut { sequence: "Alt+1"; enabled: back.visible; onActivated: back.navigate(0) }
}
