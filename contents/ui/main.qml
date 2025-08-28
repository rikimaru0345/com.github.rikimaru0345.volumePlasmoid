import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.plasma.private.volume 0.1
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    width: 350
    height: 300

    Plasmoid.backgroundHints: PlasmaCore.Types.ShadowBackground | PlasmaCore.Types.ConfigurableBackground

    // Sorted application list - active streams first
    property var sortedAppModel: []

    // Function to check if an app name matches any banned entry
    function isAppBanned(appName) {
        if (!appName || !plasmoid.configuration.bannedEntries) {
            console.log('banlist: appname empty or bannedList empty')
            return false
        }

        var rawBannedList = plasmoid.configuration.bannedEntries

        var bannedList = []

        // Handle different types of banned list data
        if (Array.isArray(rawBannedList)) {
            bannedList = rawBannedList
        } else if (rawBannedList && rawBannedList.length !== undefined) {
            // Handle QML list object - convert to regular array
            console.log('Converting QML list object to array, length:', rawBannedList.length)
            for (var i = 0; i < rawBannedList.length; i++) {
                bannedList.push(rawBannedList[i])
            }
        } else if (typeof rawBannedList === 'string') {
            // Handle string input (split by newlines)
            bannedList = rawBannedList.split('\n').filter(function(entry) {
                return entry.trim().length > 0
            })
        } else {
            console.log('banlist is not a recognized format')
            return false
        }

        console.log('Final bannedList array:', JSON.stringify(bannedList))

        for (var i = 0; i < bannedList.length; i++) {
            var entry = bannedList[i].trim()
            if (entry.length === 0) continue

            // Check if it's a regex pattern (wrapped with forward slashes)
            if (entry.startsWith('/') && entry.lastIndexOf('/') > 0) {
                try {
                    var lastSlash = entry.lastIndexOf('/')
                    var pattern = entry.substring(1, lastSlash)
                    var flags = entry.substring(lastSlash + 1)
                    if(flags.length === 0)
                        flags = "i";

                    console.log('will test regex pattern: ' + pattern);

                    var regex = new RegExp(pattern, flags)
                    if (regex.test(appName)) {
                        return true
                    }
                } catch (e) {
                    console.warn("Invalid regex pattern:", entry, e.message)
                    // Fall back to exact match if regex is invalid
                    if (appName === entry) {
                        return true
                    }
                }
            } else {
                // Plain text - exact match
                if (appName === entry) {
                    return true
                }
            }
        }

        return false
    }

    function updateSortedModel() {
        var streams = []
        for (var i = 0; i < appInstantiator.count; i++) {
            var stream = appInstantiator.objectAt(i)
            if (stream && !isAppBanned(stream.appName)) {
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

    // Update model when banned entries configuration changes
    Connections {
        target: plasmoid.configuration
        function onBannedEntriesChanged() {
            updateSortedModel()
        }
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
            contentHeight: availableHeight

            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
            ScrollBar.vertical.policy: ScrollBar.AlwaysOff

            ColumnLayout {
                id: appColumn
                width: parent.width
                height: parent.height
                spacing: 2

                // Top spacer for bottom alignment
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: plasmoid.configuration.itemAlignment === 1 // Bottom alignment
                    visible: plasmoid.configuration.itemAlignment === 1
                }

                Repeater {
                    model: sortedAppModel

                    CustomVolumeSlider {
                        required property int index
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: plasmoid.configuration.itemHeight

                        stream: modelData
                        visible: plasmoid.configuration.showInactive || !modelData.corked
                    }
                }

                PlasmaComponents3.Label {
                    Layout.fillWidth: true
                    text: "Waiting for audio streams..."
                    horizontalAlignment: Text.AlignHCenter
                    opacity: 0.6
                    visible: {
                        if (appInstantiator.count === 0) return true
                        if (plasmoid.configuration.showInactive) return false

                        // Check if any streams are visible (not corked)
                        var hasVisible = false
                        for (var i = 0; i < sortedAppModel.length; i++) {
                            if (!sortedAppModel[i].corked) {
                                hasVisible = true
                                break
                            }
                        }
                        return !hasVisible
                    }
                }

                // Bottom spacer for top alignment
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: plasmoid.configuration.itemAlignment === 0 // Top alignment
                    visible: plasmoid.configuration.itemAlignment === 0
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
                readonly property string windowTitle: model.Name || ""
                readonly property string iconSource: {
                    var iconName = model.IconName || ""
                    var appName = model.Client?.properties["application.name"] || ""

                    // Use IconName if available
                    if (iconName !== "") {
                        return iconName
                    }

                    // Debug: Check for any other icon-related properties
                    // console.log("No IconName for", appName, "- checking other properties...")
                    var clientProps = model.Client?.properties || {}
                    // console.log("window.x11.display:", clientProps["window.x11.display"])
                    // console.log("application.icon_name:", clientProps["application.icon_name"])
                    // console.log("application.icon:", clientProps["application.icon"])

                    // Try other possible icon properties
                    var altIcon = clientProps["application.icon_name"] || clientProps["application.icon"]
                    if (altIcon) {
                        // console.log("Found alternative icon:", altIcon)
                        return altIcon
                    }

                    // Fallback: try to derive icon from application binary name
                    var binaryName = clientProps["application.process.binary"] || ""
                    if (binaryName !== "") {
                        var execName = binaryName.split('/').pop().toLowerCase()
                        // console.log("Trying binary-based icon for", appName, "->", execName)
                        return execName
                    }

                    // Final fallback
                    return "application-x-executable"
                }
                readonly property string portalAppId: model.Client?.properties["pipewire.access.portal.app_id"] ?? ""
                readonly property bool muted: model.Muted
                readonly property bool corked: model.Corked
                readonly property int volume: model.Volume
                readonly property var client: model.Client

                // Update sorting when corked state changes
                onCorkedChanged: updateSortedModel()
            }

            onObjectAdded: function(index, object) {
                // console.log("Audio stream added:", object.appName || "Unknown App")
                updateSortedModel()
            }

            onObjectRemoved: function(index, object) {
                // console.log("Audio stream removed")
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
