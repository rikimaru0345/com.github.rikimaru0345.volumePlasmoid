import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.15
import Qt.labs.platform as Platform
import org.kde.kirigami 2.20 as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_backgroundColor: backgroundColorButton.color
    property alias cfg_volumeFillColor: volumeFillColorButton.color
    property alias cfg_hoverColor: hoverColorButton.color
    property alias cfg_textColor: textColorButton.color
    
    // Font properties following digital clock approach
    property alias cfg_autoFontAndSize: autoFontAndSizeRadioButton.checked
    property alias cfg_fontFamily: fontDialog.fontChosen.family
    property alias cfg_boldText: fontDialog.fontChosen.bold
    property alias cfg_italicText: fontDialog.fontChosen.italic
    property alias cfg_fontWeight: fontDialog.fontChosen.weight
    property alias cfg_fontStyleName: fontDialog.fontChosen.styleName
    property alias cfg_fontSize: fontDialog.fontChosen.pointSize
    
    property alias cfg_itemHeight: itemHeightSpinBox.value
    property alias cfg_iconSize: iconSizeSpinBox.value
    property alias cfg_showInactive: showInactiveCheckBox.checked
    property alias cfg_itemAlignment: itemAlignmentCombo.currentIndex
    property var cfg_bannedEntries: []
    
    // Convert configuration StringList to text area display
    function updateTextAreaFromConfig() {
        if (Array.isArray(cfg_bannedEntries)) {
            bannedEntriesTextArea.text = cfg_bannedEntries.join('\n')
        } else if (cfg_bannedEntries && cfg_bannedEntries.length !== undefined) {
            // Handle QML list object
            var items = []
            for (var i = 0; i < cfg_bannedEntries.length; i++) {
                items.push(cfg_bannedEntries[i])
            }
            bannedEntriesTextArea.text = items.join('\n')
        } else {
            bannedEntriesTextArea.text = ""
        }
    }
    
    // Convert text area content to StringList configuration
    function updateConfigFromTextArea() {
        var text = bannedEntriesTextArea.text.trim()
        if (text.length === 0) {
            cfg_bannedEntries = []
        } else {
            var entries = text.split('\n').filter(function(entry) {
                return entry.trim().length > 0
            })
            cfg_bannedEntries = entries
        }
    }
    
    Component.onCompleted: {
        updateTextAreaFromConfig()
    }
    
    // Watch for configuration changes from outside
    onCfg_bannedEntriesChanged: {
        updateTextAreaFromConfig()
    }

    Kirigami.FormLayout {
        id: formLayout

        // Colors section
        Kirigami.Separator {
            Kirigami.FormData.label: i18n("Colors")
            Kirigami.FormData.isSection: true
        }

        ColorPickerButton {
            id: backgroundColorButton
            Kirigami.FormData.label: i18n("Background Color:")
            color: "#4a5568"
            label: i18n("Background Color")
        }

        ColorPickerButton {
            id: volumeFillColorButton
            Kirigami.FormData.label: i18n("Volume Fill Color:")
            color: "#667eea"
            label: i18n("Volume Fill Color")
        }

        ColorPickerButton {
            id: hoverColorButton
            Kirigami.FormData.label: i18n("Hover Color:")
            color: "#5a6fd8"
            label: i18n("Hover Color")
        }

        ColorPickerButton {
            id: textColorButton
            Kirigami.FormData.label: i18n("Text Color:")
            color: "#ffffff"
            label: i18n("Text Color")
        }

        // Font section
        Kirigami.Separator {
            Kirigami.FormData.label: i18n("Font")
            Kirigami.FormData.isSection: true
        }

        QQC2.ButtonGroup {
            buttons: [autoFontAndSizeRadioButton, manualFontAndSizeRadioButton]
        }

        ColumnLayout {
            spacing: Kirigami.Units.smallSpacing
            Kirigami.FormData.label: i18nc("@label:group", "Text display:")
            Kirigami.FormData.buddyFor: autoFontAndSizeRadioButton

            QQC2.RadioButton {
                id: autoFontAndSizeRadioButton
                text: i18nc("@option:radio", "Automatic")
            }

            QQC2.Label {
                text: i18nc("@label", "Text will follow the system font and scale appropriately.")
                Layout.leftMargin: autoFontAndSizeRadioButton.indicator.width + autoFontAndSizeRadioButton.spacing
                textFormat: Text.PlainText
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                font: Kirigami.Theme.smallFont
            }
        }

        RowLayout {
            spacing: Kirigami.Units.smallSpacing

            QQC2.RadioButton {
                id: manualFontAndSizeRadioButton
                text: i18nc("@option:radio setting for manually configuring the font settings", "Manual")
                checked: !cfg_autoFontAndSize
                onClicked: {
                    if (cfg_fontFamily === "") {
                        fontDialog.fontChosen = Kirigami.Theme.defaultFont
                    }
                }
            }

            QQC2.Button {
                text: i18nc("@action:button", "Choose Style…")
                icon.name: "settings-configure"
                enabled: manualFontAndSizeRadioButton.checked
                onClicked: {
                    fontDialog.currentFont = fontDialog.fontChosen
                    fontDialog.open()
                }
            }
        }

        ColumnLayout {
            spacing: Kirigami.Units.smallSpacing

            QQC2.Label {
                visible: manualFontAndSizeRadioButton.checked
                Layout.leftMargin: manualFontAndSizeRadioButton.indicator.width + manualFontAndSizeRadioButton.spacing
                text: i18nc("@info %1 is the font size, %2 is the font family", "%1pt %2", cfg_fontSize, fontDialog.fontChosen.family)
                textFormat: Text.PlainText
                font: fontDialog.fontChosen
            }
            QQC2.Label {
                visible: manualFontAndSizeRadioButton.checked
                Layout.leftMargin: manualFontAndSizeRadioButton.indicator.width + manualFontAndSizeRadioButton.spacing
                text: i18nc("@info", "Note: font size may be adjusted based on available space.")
                textFormat: Text.PlainText
                font: Kirigami.Theme.smallFont
            }
        }

        // Layout section
        Kirigami.Separator {
            Kirigami.FormData.label: i18n("Layout")
            Kirigami.FormData.isSection: true
        }

        QQC2.SpinBox {
            id: itemHeightSpinBox
            Kirigami.FormData.label: i18n("Item Height (px):")
            from: 32
            to: 128
            value: 64
        }

        QQC2.SpinBox {
            id: iconSizeSpinBox
            Kirigami.FormData.label: i18n("Icon Size (px):")
            from: 16
            to: 48
            value: 24
        }

        // Behavior section
        Kirigami.Separator {
            Kirigami.FormData.label: i18n("Behavior")
            Kirigami.FormData.isSection: true
        }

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
                text: ""
                
                onTextChanged: {
                    updateConfigFromTextArea()
                }
            }
        }
    }

    // Font dialog following the digital clock approach
    Platform.FontDialog {
        id: fontDialog
        title: i18nc("@title:window", "Choose a Font")
        modality: Qt.WindowModal
        parentWindow: parent.Window.window

        property font fontChosen: Kirigami.Theme.defaultFont

        onAccepted: {
            fontChosen = font
        }
    }
}