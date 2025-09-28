import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.15
import Qt.labs.platform as Platform
import org.kde.kirigami 2.20 as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_showInactive: showInactiveCheckBox.checked
    property alias cfg_itemAlignment: itemAlignmentCombo.currentIndex
    // Custom property that handles StringList <-> TextArea conversion
    property var cfg_bannedEntries: []

    // Internal property to track text area content
    property string bannedEntriesText: {
        // Convert config to text on load
        if (Array.isArray(cfg_bannedEntries)) {
            return cfg_bannedEntries.join('\n')
        } else if (cfg_bannedEntries && cfg_bannedEntries.length !== undefined) {
            // Handle QML list object
            var items = []
            for (var i = 0; i < cfg_bannedEntries.length; i++) {
                items.push(cfg_bannedEntries[i])
            }
            return items.join('\n')
        } else {
            return ""
        }
    }

    // Update configuration when text changes
    onBannedEntriesTextChanged: {
        var text = bannedEntriesText.trim()
        if (text.length === 0) {
            cfg_bannedEntries = []
        } else {
            var entries = text.split('\n').filter(function(entry) {
                return entry.trim().length > 0
            })
            cfg_bannedEntries = entries
        }
    }

    Kirigami.FormLayout {
        id: formLayout

        QQC2.CheckBox {
            id: showInactiveCheckBox
            Kirigami.FormData.label: i18n("Show Inactive:")
            text: i18n("Show paused audio streams")
            checked: false
        }

        QQC2.ComboBox {
            id: itemAlignmentCombo
            Kirigami.FormData.label: i18n("Item Alignment:")
            model: [
                i18n("Top"),
                i18n("Bottom")
            ]
            currentIndex: 0
        }

        QQC2.SpinBox {
            id: volumeExponentSpinBox
            Kirigami.FormData.label: i18n("Volume Scale Exponent:")
            from: 1 // 0.1 * 10
            to: 10000 // 1000.0 * 10
            value: (plasmoid.configuration.volumeExponent || 3.0) * 10 // Initialize from config
            stepSize: 1

            property real realValue: value / 10.0

            // Timer for throttled configuration updates (instant apply pattern)
            Timer {
                id: serializeTimer
                interval: 300
                onTriggered: {
                    // Directly update configuration bypassing the Apply button
                    plasmoid.configuration.volumeExponent = volumeExponentSpinBox.realValue
                }
            }

            onValueChanged: {
                // Start the serialize timer on any value change
                serializeTimer.start()
            }

            // Handle mouse wheel events
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                onWheel: wheel => {
                    var delta = wheel.angleDelta.y > 0 ? 1 : -1
                    var newValue = volumeExponentSpinBox.value + delta
                    if (newValue >= volumeExponentSpinBox.from && newValue <= volumeExponentSpinBox.to) {
                        volumeExponentSpinBox.value = newValue
                    }
                    wheel.accepted = true
                }
            }

            textFromValue: function(value, locale) {
                return Number(value / 10.0).toFixed(1)
            }

            valueFromText: function(text, locale) {
                return Math.round(Number(text) * 10)
            }
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Banned Applications:")

            QQC2.Button {
                id: bannedEntriesHelpButton
                icon.name: "help-hint"
                flat: true

                QQC2.ToolTip {
                    text: i18n("Enter application names to hide from the volume list.\n\nEach entry should be on a separate line:\n• Plain text: exact match (e.g., 'firefox')\n• Regex pattern: wrap with /pattern/ (e.g., '/chrom.*/i' for Chrome variants)\n\nRegex patterns support standard regex syntax:\n• .* = match any characters\n• ^ = start of string\n• $ = end of string\n• i flag = case insensitive")
                    visible: bannedEntriesHelpButton.hovered
                    delay: 500
                }
            }
        }

        QQC2.ScrollView {
            Layout.fillWidth: true
            Layout.preferredHeight: 120

            QQC2.TextArea {
                id: bannedEntriesTextArea
                placeholderText: i18n("Enter banned application names, one per line...\nExamples:\nfirefox\n/chrom.*/i")
                wrapMode: TextArea.Wrap
                selectByMouse: true
                text: bannedEntriesText

                onTextChanged: {
                    if (text !== bannedEntriesText) {
                        bannedEntriesText = text
                    }
                }
            }
        }
    }
}