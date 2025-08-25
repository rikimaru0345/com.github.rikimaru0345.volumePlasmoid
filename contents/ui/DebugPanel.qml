import QtQuick 2.15
import QtQuick.Layouts 1.15
import org.kde.plasma.core 2.0 as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents3
import org.kde.plasma.private.volume 0.1

Rectangle {
    id: debugPanel
    
    property alias sinkModel: sinkModel
    property alias sinkInstantiator: sinkInstantiator
    property string debugText: "Initializing..."
    
    Layout.fillWidth: true
    Layout.fillHeight: true
    color: PlasmaCore.Theme.backgroundColor
    border.color: PlasmaCore.Theme.highlightColor
    border.width: 1
    radius: 4
    
    function updateDebugText() {
        var debug = []
        debug.push("=== SinkModel Debug ===")
        debug.push("rowCount: " + sinkModel.rowCount())
        debug.push("preferredSink: " + (sinkModel.preferredSink ? "YES" : "NO"))
        
        if (sinkModel.preferredSink) {
            debug.push("sink.name: " + (sinkModel.preferredSink.name || "null"))
            debug.push("sink.description: " + (sinkModel.preferredSink.description || "null"))
            debug.push("sink.volume: " + sinkModel.preferredSink.volume)
            debug.push("sink.muted: " + sinkModel.preferredSink.muted)
            debug.push("normalVol: " + PulseAudio.NormalVolume)
        }
        
        debug.push("=== Models ===")
        debug.push("Instantiator count: " + sinkInstantiator.count)
        if (sinkInstantiator.count === 0) {
            debug.push("No sink objects found!")
        } else {
            for (var i = 0; i < sinkInstantiator.count; i++) {
                var sink = sinkInstantiator.objectAt(i)
                if (sink) {
                    debug.push("Sink " + i + ": " + sink.sinkDescription)
                    debug.push("  Default: " + sink.sinkDefault + ", Vol: " + sink.sinkVolume + ", Muted: " + sink.sinkMuted)
                    debug.push("  Name: " + sink.sinkName)
                } else {
                    debug.push("Sink " + i + ": null object")
                }
            }
        }
        
        debug.push("=== Old Model Debug ===")
        if (sinkModel.rowCount() === 0) {
            debug.push("No sinks in model!")
        } else {
            for (var j = 0; j < sinkModel.rowCount(); j++) {
                var index = sinkModel.index(j, 0)
                var description = sinkModel.data(index, sinkModel.DescriptionRole)
                var name = sinkModel.data(index, sinkModel.NameRole)
                debug.push("Model " + j + ": " + (description || name || "unnamed"))
            }
        }
        
        debug.push("=== PulseAudio ===")
        debug.push("Available: " + (typeof PulseAudio !== "undefined" ? "YES" : "NO"))
        if (typeof PulseAudio !== "undefined") {
            debug.push("MinVol: " + PulseAudio.MinimalVolume)
            debug.push("NormVol: " + PulseAudio.NormalVolume)
            debug.push("MaxVol: " + PulseAudio.MaximalVolume)
        }
        
        debug.push("=== System Tests ===")
        try {
            debug.push("SinkModel type: " + sinkModel.toString())
            debug.push("SinkModel valid: " + (sinkModel ? "YES" : "NO"))
        } catch(e) {
            debug.push("SinkModel error: " + e.toString())
        }
        
        debug.push("=== Component States ===")
        debug.push("Component completed: " + Component.status)
        debug.push("Last update: " + new Date().toLocaleTimeString())
        
        debugText = debug.join("\n")
    }
    
    PlasmaComponents3.ScrollView {
        anchors.fill: parent
        anchors.margins: 4
        
        PlasmaComponents3.TextArea {
            text: debugPanel.debugText
            color: PlasmaCore.Theme.textColor
            font.pixelSize: 10
            font.family: "monospace"
            wrapMode: TextEdit.Wrap
            selectByMouse: true
            readOnly: true
            background: null
            leftPadding: 0
            rightPadding: 0
            topPadding: 0
            bottomPadding: 0
        }
    }
    
    // Hidden models - only accessible through the exposed properties
    SinkModel {
        id: sinkModel
    }
    
    Instantiator {
        id: sinkInstantiator
        model: sinkModel
        delegate: QtObject {
            required property var model
            
            readonly property string sinkName: model.Name || ""
            readonly property string sinkDescription: model.Description || ""
            readonly property bool sinkDefault: model.Default || false
            readonly property int sinkVolume: model.Volume || 0
            readonly property bool sinkMuted: model.Muted || false
        }
    }
}