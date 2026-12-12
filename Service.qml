import QtQuick
import "traffic" as Monitor
import "qml" as Network

Monitor.Service {
    property alias tracerouteService: quality.tracerouteService
    Network.Service { id: quality }
}
