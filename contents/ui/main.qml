import QtQuick 2.15
import QtQuick.Layouts 1.15
import org.kde.plasma.plasmoid 2.0
import org.kde.plasma.core 2.0 as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents3
import org.kde.plasma.extras 2.0 as PlasmaExtras
import org.kde.plasma.private.volume 0.1
import org.kde.kirigami 2.20 as Kirigami

PlasmoidItem {
    id: root

    width: 350
    height: 300

    Plasmoid.backgroundHints: PlasmaCore.Types.ShadowBackground | PlasmaCore.Types.ConfigurableBackground

    // Sorted application list - active streams first
    property var sortedAppModel: []

    function updateSortedModel() {
        var streams = []
        for (var i = 0; i < appInstantiator.count; i++) {
            var stream = appInstantiator.objectAt(i)
            if (stream) {
                streams.push(stream)
            }
        }

        // Sort: active (not corked) streams first, then corked streams
        streams.sort(function(a, b) {
            if (a.corked && !b.corked) return 1 // b comes first (active)
            if (!a.corked && b.corked) return -1 // a comes first (active)
            return 0 // maintain relative order for same state
        })

        sortedAppModel = streams
    }

    Component.onCompleted: {
        console.log("Main component completed")
        updateSortedModel()
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 4
        spacing: 4

        PlasmaComponents3.ScrollView {
            id: appVolumeScrollView
            Layout.fillWidth: true
            Layout.fillHeight: true

            contentWidth: availableWidth

            ColumnLayout {
                id: appColumn
                width: parent.width
                spacing: 2

                Repeater {
                    model: sortedAppModel

                    MouseArea {
                        required property int index
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: 40

                        acceptedButtons: Qt.NoButton

                        onWheel: function(wheel) {
                            var stream = modelData
                            if (!stream || !stream.model || stream.muted === true) return

                            var delta = wheel.angleDelta.y > 0 ? 1 : -1
                            var volumeStep = PulseAudio.NormalVolume * 0.05
                            var newVolume = Math.max(PulseAudio.MinimalVolume,
                                                     Math.min(PulseAudio.NormalVolume,
                                                              stream.volume + (delta * volumeStep)))

                            stream.model.Volume = newVolume
                        }

                        RowLayout {
                            anchors.fill: parent
                            spacing: 8

                            Kirigami.Icon {
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24
                                source: {
                                    var stream = modelData
                                    if (!stream) return "application-x-executable"

                                    var name = (stream.appName || "").toLowerCase()
                                    if (name.includes("firefox")) return "firefox"
                                    if (name.includes("chrome")) return "google-chrome"
                                    if (name.includes("vlc")) return "vlc"
                                    if (name.includes("spotify")) return "spotify"
                                    if (name.includes("discord")) return "discord"

                                    return "application-x-executable"
                                }
                                opacity: {
                                    var stream = modelData
                                    return (stream && stream.corked === true) ? 0.5 : 1.0
                                }
                            }

                            PlasmaComponents3.Label {
                                Layout.preferredWidth: 120
                                Layout.fillHeight: true
                                text: {
                                    var stream = modelData
                                    return stream ? stream.appName || "Unknown App" : "Unknown"
                                }
                                elide: Text.ElideRight
                                verticalAlignment: Text.AlignVCenter
                                opacity: {
                                    var stream = modelData
                                    return (stream && stream.corked === true) ? 0.5 : 1.0
                                }
                            }

                            PlasmaComponents3.Slider {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 24

                                from: PulseAudio.MinimalVolume
                                to: PulseAudio.NormalVolume
                                value: {
                                    var stream = modelData
                                    return stream ? stream.volume : 0
                                }

                                enabled: {
                                    var stream = modelData
                                    return stream && (stream.muted === false)
                                }

                                opacity: {
                                    var stream = modelData
                                    return (stream && stream.corked === true) ? 0.5 : 1.0
                                }

                                onValueChanged: {
                                    var stream = modelData
                                    if (stream && stream.model && value !== stream.volume) {
                                        stream.model.Volume = value
                                    }
                                }
                            }

                            PlasmaComponents3.Label {
                                Layout.preferredWidth: 50
                                Layout.fillHeight: true
                                text: {
                                    var stream = modelData
                                    return stream ? Math.round(stream.volume / PulseAudio.NormalVolume * 100) + "%" : "0%"
                                }
                                horizontalAlignment: Text.AlignRight
                                verticalAlignment: Text.AlignVCenter
                                font.family: "monospace"
                                opacity: {
                                    var stream = modelData
                                    return (stream && stream.corked === true) ? 0.5 : 1.0
                                }
                                color: {
                                    var stream = modelData
                                    return (stream && stream.muted === true) ? PlasmaCore.Theme.disabledTextColor : PlasmaCore.Theme.textColor
                                }
                            }
                        }
                    }
                }

                PlasmaComponents3.Label {
                    Layout.fillWidth: true
                    text: "No audio applications found"
                    horizontalAlignment: Text.AlignHCenter
                    opacity: 0.6
                    visible: appInstantiator.count === 0
                }
            }
        }

        // Application stream model
        Instantiator {
            id: appInstantiator
            model: PulseObjectFilterModel {
                filters: [ { role: "VirtualStream", value: false } ]
                sourceModel: SinkInputModel {}
            }

            delegate: QtObject {
                required property var model

                readonly property int pid: model.Client?.properties["application.process.id"] ?? 0
                readonly property string appName: model.Client?.properties["application.name"] ?? ""
                readonly property string portalAppId: model.Client?.properties["pipewire.access.portal.app_id"] ?? ""
                readonly property bool muted: model.Muted
                readonly property bool corked: model.Corked
                readonly property int volume: model.Volume
                readonly property var client: model.Client

                // Update sorting when corked state changes
                onCorkedChanged: updateSortedModel()
            }

            onObjectAdded: function(index, object) {
                console.log("Audio stream added:", object.appName || "Unknown App")
                updateSortedModel()
            }

            onObjectRemoved: function(index, object) {
                console.log("Audio stream removed")
                updateSortedModel()
            }

            onCountChanged: {
                updateSortedModel()
            }
        }

        // DebugPanel {
        // id: debugPanel
        //
        // Component.onCompleted: {
        // console.log("DebugPanel completed")
        // debugPanel.updateDebugText()
        // }
        // }
    }
}
