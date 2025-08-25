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
        
        if (sinkModel.preferredSink) {
            const volume = Math.round(sinkModel.preferredSink.volume / PulseAudio.NormalVolume * 100)
            const mutedText = sinkModel.preferredSink.muted ? " (Muted)" : ""
            root.volumeText = "Volume: " + volume + "%" + mutedText
            root.muted = sinkModel.preferredSink.muted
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
        for (var i = 0; i < sinkModel.rowCount(); i++) {
            var sink = sinkModel.get(i)
            if (sink) {
                debug.push("Sink " + i + ": " + (sink.description || "unnamed"))
            }
        }
        
        debug.push("=== PulseAudio ===")
        debug.push("Available: " + (typeof PulseAudio !== "undefined" ? "YES" : "NO"))
        if (typeof PulseAudio !== "undefined") {
            debug.push("MinVol: " + PulseAudio.MinimalVolume)
            debug.push("NormVol: " + PulseAudio.NormalVolume)
            debug.push("MaxVol: " + PulseAudio.MaximalVolume)
        }
        
        root.debugText = debug.join("\n")
    }
    
    SinkModel {
        id: sinkModel
        
        onDataChanged: {
            root.updateVolumeText()
        }
        
        onRowsInserted: {
            root.updateVolumeText()
        }
        
        onRowsRemoved: {
            root.updateVolumeText()
        }
    }
    
    Component.onCompleted: {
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
                
                PlasmaComponents3.Label {
                    text: root.debugText
                    color: PlasmaCore.Theme.textColor
                    font.pixelSize: 10
                    font.family: "monospace"
                    wrapMode: Text.Wrap
                    verticalAlignment: Text.AlignTop
                }
            }
        }
    }
}