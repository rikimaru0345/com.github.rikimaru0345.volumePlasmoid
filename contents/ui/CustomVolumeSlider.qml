import QtQuick 2.15
import QtQuick.Layouts 1.15
import org.kde.plasma.core 2.0 as PlasmaCore
import org.kde.plasma.components 3.0 as PlasmaComponents3
import org.kde.plasma.private.volume 0.1
import org.kde.kirigami 2.20 as Kirigami

Item {
    id: customSlider

    // Properties
    property var stream: null
    property real volume: stream ? stream.volume : 0
    property real normalVolume: PulseAudio.NormalVolume
    property bool isHovered: false

    // Color constants - centralized for easy modification
    property color backgroundColor: "#4a5568"
    property color volumeFillColor: "#667eea"
    property color hoverColor: "#5a6fd8"
    property color textColor: "#ffffff"

    // Component properties
    implicitHeight: 64
    implicitWidth: parent ? parent.width : 300

    // Background Rectangle
    Rectangle {
        id: background
        anchors.fill: parent
        radius: 8
        color: customSlider.backgroundColor
    }

    // Volume Fill Rectangle
    Rectangle {
        id: volumeFill
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        radius: 8
        color: isHovered ? customSlider.hoverColor : customSlider.volumeFillColor
        width: customSlider.volume > 0 ?
                   Math.max(0, Math.min(parent.width, (customSlider.volume / customSlider.normalVolume) * parent.width)) : 0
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
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                source: {
                    if (!customSlider.stream) return "application-x-executable"

                    var name = (customSlider.stream.appName || "").toLowerCase()
                    if (name.includes("firefox")) return "firefox"
                    if (name.includes("chrome")) return "google-chrome"
                    if (name.includes("vlc")) return "vlc"
                    if (name.includes("spotify")) return "spotify"
                    if (name.includes("discord")) return "discord"

                    return "application-x-executable"
                }
                color: customSlider.textColor
                opacity: (customSlider.stream && customSlider.stream.corked === true) ? 0.5 : 1.0
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                PlasmaComponents3.Label {
                    Layout.fillWidth: true
                    text: customSlider.stream ? customSlider.stream.appName || "Unknown App" : "Unknown"
                    color: customSlider.textColor
                    font.weight: Font.Medium
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                    opacity: (customSlider.stream && customSlider.stream.corked === true) ? 0.5 : 1.0
                }

                PlasmaComponents3.Label {
                    Layout.fillWidth: true
                    text: {
                        if (!customSlider.stream) return ""

                        var windowTitle = customSlider.stream.windowTitle || ""
                        var appName = customSlider.stream.appName || ""

                        // Show window title if it's different from app name and not empty
                        if (windowTitle === "" || windowTitle === appName) {
                            return ""
                        }

                        return windowTitle
                    }
                    color: customSlider.textColor
                    font.pixelSize: 12
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                    opacity: (customSlider.stream && customSlider.stream.corked === true) ? 0.3 : 0.7
                    visible: text !== ""
                }
            }
        }

        // Right Side - Volume Percentage
        PlasmaComponents3.Label {
            text: customSlider.volume > 0 ?
                      Math.round((customSlider.volume / customSlider.normalVolume) * 100) + "%" : "0%"
            color: customSlider.textColor
            font.weight: Font.Bold
            font.family: "monospace"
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
            customSlider.isHovered = true
        }

        onExited: {
            customSlider.isHovered = false
        }

        onPressed: {
            updateVolume(mouse.x)
        }

        onPositionChanged: {
            if (pressed) {
                updateVolume(mouse.x)
            }
        }

        onWheel: (wheel) => {
                     if (!customSlider.stream || !customSlider.stream.model || customSlider.stream.muted === true) return

                     var delta = wheel.angleDelta.y > 0 ? 1 : -1
                     var volumeStep = customSlider.normalVolume * 0.05
                     var newVolume = Math.max(PulseAudio.MinimalVolume,
                                              Math.min(customSlider.normalVolume,
                                                       customSlider.volume + (delta * volumeStep)))

                     customSlider.stream.model.Volume = newVolume
                 }

        function updateVolume(mouseX) {
            if (!customSlider.stream || !customSlider.stream.model || customSlider.stream.muted === true) return

            var clickX = Math.max(0, Math.min(width, mouseX))
            var volumePercentage = clickX / width
            var newVolume = Math.max(PulseAudio.MinimalVolume,
                                     Math.min(customSlider.normalVolume,
                                              volumePercentage * customSlider.normalVolume))

            customSlider.stream.model.Volume = newVolume
        }
    }
}
