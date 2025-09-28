import QtQuick 2.15
import QtQuick.Layouts 1.15
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.private.volume 0.1
import org.kde.kirigami as Kirigami

Item {
    id: customSlider

    // Properties
    property var stream: null
    property real volume: stream ? stream.volume : 0
    property real normalVolume: PulseAudio.NormalVolume
    property bool isHovered: false

    // Configuration-driven colors and sizes
    property color backgroundColor: plasmoid.configuration.backgroundColor
    property color volumeFillColor: plasmoid.configuration.volumeFillColor
    property color hoverColor: plasmoid.configuration.hoverColor
    property color textColor: plasmoid.configuration.textColor

    // Reactive property for volume exponent to trigger updates when changed
    property real volumeExponent: plasmoid.configuration.volumeExponent || 3.0

    // Volume conversion functions for non-linear scaling
    function convertVolumeToDisplay(volume) {
        const r = Math.pow(volume, volumeExponent);
        return r;
    }

    function convertDisplayToVolume(displayValue) {
        const r = Math.pow(displayValue, 1 / volumeExponent);
        return r;
    }

    // Component properties
    implicitHeight: plasmoid.configuration.itemHeight
    implicitWidth: parent ? parent.width : 300

    // Background Rectangle
    Rectangle {
        id: background
        anchors.fill: parent
        radius: plasmoid.configuration.borderRadius
        color: customSlider.backgroundColor
    }

    // Volume Fill Rectangle
    Rectangle {
        id: volumeFill
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        radius: plasmoid.configuration.borderRadius
        color: isHovered ? customSlider.hoverColor : customSlider.volumeFillColor
        width: customSlider.volume > 0 ? Math.max(0, Math.min(parent.width, (customSlider.convertVolumeToDisplay(customSlider.volume / customSlider.normalVolume)) * parent.width)) : 0
    }

    // Content Overlay
    RowLayout {
        id: contentLayout
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 8

        // Left Side - Icon and Name
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Kirigami.Icon {
                Layout.preferredWidth: plasmoid.configuration.iconSize
                Layout.preferredHeight: plasmoid.configuration.iconSize
                source: customSlider.stream ? customSlider.stream.iconSource : "application-x-executable"
                color: customSlider.textColor
                opacity: (customSlider.stream && customSlider.stream.corked === true) ? 0.5 : 1.0
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                // First line: Title and Latency
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    PlasmaComponents3.Label {
                        Layout.fillWidth: true
                        text: customSlider.stream ? customSlider.stream.appName || "Unknown App" : "Unknown"
                        color: customSlider.textColor
                        font: plasmoid.configuration.autoFontAndSize ? Qt.font({
                            family: Kirigami.Theme.defaultFont.family,
                            pointSize: Kirigami.Theme.defaultFont.pointSize,
                            weight: Font.Medium
                        }) : Qt.font({
                            family: plasmoid.configuration.fontFamily || Kirigami.Theme.defaultFont.family,
                            pointSize: plasmoid.configuration.fontSize || Kirigami.Theme.defaultFont.pointSize,
                            weight: Font.Medium
                        })
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignVCenter
                        opacity: (customSlider.stream && customSlider.stream.corked === true) ? 0.5 : 1.0
                    }

                    PlasmaComponents3.Label {
                        Layout.preferredWidth: implicitWidth
                        text: {
                            if (!customSlider.stream)
                                return "";

                            var latencyMs = customSlider.stream.latencyMs || 0;
                            return latencyMs > 0 ? latencyMs + "ms" : "--ms";
                        }
                        color: customSlider.textColor
                        font: plasmoid.configuration.autoFontAndSize ? Kirigami.Theme.smallFont : Qt.font({
                            family: plasmoid.configuration.fontFamily || Kirigami.Theme.defaultFont.family,
                            pointSize: Math.max(8, (plasmoid.configuration.fontSize || Kirigami.Theme.defaultFont.pointSize) - 2),
                            weight: Font.Normal
                        })
                        verticalAlignment: Text.AlignVCenter
                        opacity: (customSlider.stream && customSlider.stream.corked === true) ? 0.3 : 0.7
                        visible: customSlider.stream !== null
                    }
                }

                // Second line: Window title (subtitle)
                PlasmaComponents3.Label {
                    Layout.fillWidth: true
                    text: {
                        if (!customSlider.stream)
                            return "";

                        var appName = customSlider.stream.appName || "";
                        var windowTitle = customSlider.stream.windowTitle || "";

                        // Show window title if it's different from app name and not empty
                        if (windowTitle === "" || windowTitle === appName) {
                            return "";
                        }

                        return windowTitle;
                    }
                    color: customSlider.textColor
                    font: plasmoid.configuration.autoFontAndSize ? Kirigami.Theme.smallFont : Qt.font({
                        family: plasmoid.configuration.fontFamily || Kirigami.Theme.defaultFont.family,
                        pointSize: Math.max(8, (plasmoid.configuration.fontSize || Kirigami.Theme.defaultFont.pointSize) - 2)
                    })
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                    opacity: (customSlider.stream && customSlider.stream.corked === true) ? 0.3 : 0.7
                    visible: text !== ""
                }
            }
        }

        // Right Side - Volume Percentage
        PlasmaComponents3.Label {
            text: customSlider.volume > 0 ? Math.round((customSlider.convertVolumeToDisplay(customSlider.volume / customSlider.normalVolume)) * 100) + "%" : "0%"
            color: customSlider.textColor
            font: plasmoid.configuration.autoFontAndSize ? Qt.font({
                family: Kirigami.Theme.defaultFont.family,
                pointSize: Kirigami.Theme.defaultFont.pointSize,
                weight: Font.Bold
            }) : Qt.font({
                family: plasmoid.configuration.fontFamily || Kirigami.Theme.defaultFont.family,
                pointSize: plasmoid.configuration.fontSize || Kirigami.Theme.defaultFont.pointSize,
                weight: 600
            })
            verticalAlignment: Text.AlignVCenter
            opacity: (customSlider.stream && customSlider.stream.corked === true) ? 0.5 : 1.0
        }
    }

    // Mouse Interaction
    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton

        onEntered: {
            customSlider.isHovered = true;
        }

        onExited: {
            customSlider.isHovered = false;
        }

        onPressed: mouse => {
            updateVolume(mouse.x);
        }

        onPositionChanged: mouse => {
            if (pressed) {
                updateVolume(mouse.x);
            }
        }

        onWheel: wheel => {
            if (!customSlider.stream || !customSlider.stream.model || customSlider.stream.muted === true)
                return;
            var delta = wheel.angleDelta.y > 0 ? 1 : -1;
            var volumeStep = 0.05; // Step in 0-1 range
            var currentNormalizedVolume = customSlider.volume / customSlider.normalVolume;
            var currentDisplayVolume = customSlider.convertVolumeToDisplay(currentNormalizedVolume);
            var newDisplayVolume = Math.max(0, Math.min(1, currentDisplayVolume + (delta * volumeStep)));
            var newNormalizedVolume = customSlider.convertDisplayToVolume(newDisplayVolume);
            var newVolume = Math.max(PulseAudio.MinimalVolume, Math.min(customSlider.normalVolume, newNormalizedVolume * customSlider.normalVolume));

            customSlider.stream.model.Volume = newVolume;
        }

        function updateVolume(mouseX) {
            if (!customSlider.stream || !customSlider.stream.model || customSlider.stream.muted === true)
                return;
            var clickX = Math.max(0, Math.min(width, mouseX));
            var displayVolumePercentage = clickX / width; // 0-1 range
            var normalizedVolume = customSlider.convertDisplayToVolume(displayVolumePercentage);
            var newVolume = Math.max(PulseAudio.MinimalVolume, Math.min(customSlider.normalVolume, normalizedVolume * customSlider.normalVolume));

            customSlider.stream.model.Volume = newVolume;
        }
    }
}
