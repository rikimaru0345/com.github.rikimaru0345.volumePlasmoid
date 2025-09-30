import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.15
import Qt.labs.platform as Platform
import org.kde.kirigami 2.20 as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_showInactive: showInactiveCheckBox.checked
    property alias cfg_showLatencyLabel: showLatencyLabelCheckBox.checked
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

        QQC2.CheckBox {
            id: showLatencyLabelCheckBox
            Kirigami.FormData.label: i18n("Show Latency:")
            text: i18n("Show latency label on audio streams")
            checked: true
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Scroll Step:")
            spacing: Kirigami.Units.smallSpacing

            QQC2.SpinBox {
                id: scrollStepSpinBox
                from: 1
                to: 1000
                value: 50
                editable: true

                property int decimals: 1
                property real realValue: value / 10.0

                validator: DoubleValidator {
                    bottom: Math.min(scrollStepSpinBox.from, scrollStepSpinBox.to)
                    top: Math.max(scrollStepSpinBox.from, scrollStepSpinBox.to)
                }

                textFromValue: function(value, locale) {
                    return Number(value / 10.0).toLocaleString(locale, 'f', 1)
                }

                valueFromText: function(text, locale) {
                    return Number.fromLocaleString(locale, text) * 10.0
                }

                Component.onCompleted: {
                    value = plasmoid.configuration.scrollStep * 10.0
                }

                onValueModified: {
                    plasmoid.configuration.scrollStep = realValue
                }
            }

            QQC2.Label {
                text: i18n("%")
                textFormat: Text.PlainText
            }
        }

        RowLayout {
            Kirigami.FormData.label: i18n("Volume Scale Exponent:")
            spacing: Kirigami.Units.smallSpacing

            QQC2.TextField {
                id: volumeExponentTextField
                Layout.preferredWidth: Kirigami.Units.gridUnit * 6
                text: (plasmoid.configuration.volumeExponent || 3.0).toString()

                property string lastValidValue: text

                validator: DoubleValidator {
                    bottom: 0.001
                    top: 1000.0
                    decimals: 3
                }

                // Timer for throttled configuration updates
                Timer {
                    id: serializeTimer
                    interval: 300
                    onTriggered: {
                        var value = parseFloat(volumeExponentTextField.text)
                        if (!isNaN(value) && value >= 0.001 && value <= 1000.0) {
                            plasmoid.configuration.volumeExponent = value
                            volumeExponentTextField.lastValidValue = volumeExponentTextField.text
                        } else {
                            // Restore last valid value
                            volumeExponentTextField.text = volumeExponentTextField.lastValidValue
                        }
                    }
                }

                onEditingFinished: {
                    serializeTimer.stop()
                    var value = parseFloat(text)
                    if (!isNaN(value) && value >= 0.001 && value <= 1000.0) {
                        plasmoid.configuration.volumeExponent = value
                        lastValidValue = text
                    } else {
                        // Restore last valid value
                        text = lastValidValue
                    }
                }

                // Handle mouse wheel for incrementing/decrementing
                MouseArea {
                    anchors.fill: parent
                    acceptedButtons: Qt.NoButton
                    propagateComposedEvents: true

                    onWheel: wheel => {
                        var currentValue = parseFloat(volumeExponentTextField.text)
                        if (isNaN(currentValue)) currentValue = 3.0

                        var delta = wheel.angleDelta.y > 0 ? 0.1 : -0.1
                        var newValue = Math.max(0.001, Math.min(1000.0, currentValue + delta))

                        volumeExponentTextField.text = newValue.toFixed(1)
                        serializeTimer.restart()
                        wheel.accepted = true
                    }
                }
            }

            QQC2.Label {
                text: i18n("(0.001 - 1000.0)")
                textFormat: Text.PlainText
                opacity: 0.7
                font: Kirigami.Theme.smallFont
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