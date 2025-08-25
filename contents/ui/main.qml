import QtQuick 2.15
import QtQuick.Layouts 1.15
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core 2.0 as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents3
import org.kde.plasma.extras 2.0 as PlasmaExtras
import org.kde.plasma.private.volume 0.1

PlasmoidItem {
    id: root
    
    property string volumeText: "Volume: 0%"
    property bool muted: false
    property string debugText: "Initializing..."
    
    width: 200
    height: 160
    
    Plasmoid.backgroundHints: PlasmaCore.Types.DefaultBackground | PlasmaCore.Types.ConfigurableBackground
    
    function updateVolumeText() {
        updateDebugText()
        
        var activeSink = null
        
        // Try preferredSink first
        if (sinkModel.preferredSink) {
            activeSink = sinkModel.preferredSink
        } else if (sinkInstantiator.count > 0) {
            // Use Instantiator objects to find default sink
            for (var i = 0; i < sinkInstantiator.count; i++) {
                var sink = sinkInstantiator.objectAt(i)
                if (sink && sink.sinkDefault) {
                    activeSink = {
                        volume: sink.sinkVolume,
                        muted: sink.sinkMuted,
                        name: sink.sinkName,
                        description: sink.sinkDescription
                    }
                    break
                }
            }
            
            // If no default found, use first sink
            if (!activeSink && sinkInstantiator.count > 0) {
                var firstSink = sinkInstantiator.objectAt(0)
                if (firstSink) {
                    activeSink = {
                        volume: firstSink.sinkVolume,
                        muted: firstSink.sinkMuted,
                        name: firstSink.sinkName,
                        description: firstSink.sinkDescription
                    }
                }
            }
        }
        
        if (activeSink && typeof activeSink.volume !== "undefined" && activeSink.volume !== 0) {
            const volume = Math.round(activeSink.volume / PulseAudio.NormalVolume * 100)
            const mutedText = activeSink.muted ? " (Muted)" : ""
            root.volumeText = "Volume: " + volume + "%" + mutedText
            root.muted = activeSink.muted
        } else {
            root.volumeText = "Volume: N/A"
            root.muted = false
        }
    }
    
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
        debug.push("Component completed: " + root.Component.status)
        debug.push("Last update: " + new Date().toLocaleTimeString())
        
        root.debugText = debug.join("\n")
    }
    
    SinkModel {
        id: sinkModel
        
        onDataChanged: {
            console.log("SinkModel: data changed")
            root.updateVolumeText()
        }
        
        onRowsInserted: {
            console.log("SinkModel: rows inserted")
            root.updateVolumeText()
        }
        
        onRowsRemoved: {
            console.log("SinkModel: rows removed") 
            root.updateVolumeText()
        }
        
        Component.onCompleted: {
            console.log("SinkModel completed, rowCount:", rowCount())
            root.updateVolumeText()
        }
    }
    
    // Use Instantiator to access actual sink objects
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
        
        onObjectAdded: function(index, object) {
            console.log("Sink added:", object.sinkDescription)
            root.updateVolumeText()
        }
        
        onObjectRemoved: function(index, object) {
            console.log("Sink removed")
            root.updateVolumeText()
        }
    }
    
    Timer {
        id: retryTimer
        interval: 1000
        running: sinkModel.rowCount() === 0
        repeat: true
        
        onTriggered: {
            console.log("Retry timer: checking for sinks...")
            root.updateVolumeText()
            
            if (sinkModel.rowCount() > 0) {
                console.log("Found sinks, stopping retry timer")
                running = false
            }
        }
    }
    
    Component.onCompleted: {
        console.log("Main component completed")
        root.updateVolumeText()
    }
    
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 4
        spacing: 4
        
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 50
            color: root.muted ? PlasmaCore.Theme.negativeTextColor : PlasmaCore.Theme.backgroundColor
            border.color: root.muted ? PlasmaCore.Theme.negativeTextColor : PlasmaCore.Theme.textColor
            border.width: 1
            radius: 6
            opacity: root.muted ? 0.7 : 1.0
            
            PlasmaComponents3.Label {
                anchors.centerIn: parent
                text: root.volumeText
                color: root.muted ? PlasmaCore.Theme.backgroundColor : PlasmaCore.Theme.textColor
                font.pixelSize: 14
                font.strikeout: root.muted
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }
        
        Rectangle {
            Layout.fillWidth: true
            Layout.fillHeight: true
            color: PlasmaCore.Theme.backgroundColor
            border.color: PlasmaCore.Theme.highlightColor
            border.width: 1
            radius: 4
            
            PlasmaComponents3.ScrollView {
                anchors.fill: parent
                anchors.margins: 4
                
                PlasmaComponents3.TextArea {
                    text: root.debugText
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
        }
    }
}