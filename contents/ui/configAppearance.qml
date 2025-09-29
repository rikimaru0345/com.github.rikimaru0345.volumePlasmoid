import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.15
import Qt.labs.platform as Platform
import org.kde.kirigami 2.20 as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQControls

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
    property alias cfg_itemSpacing: itemSpacingSpinBox.value
    property alias cfg_borderRadius: borderRadiusSpinBox.value
    property alias cfg_showLatencyLabel: showLatencyLabelCheckBox.checked
    property alias cfg_latencyLabelFontSize: latencyLabelFontSizeSpinBox.value

    Kirigami.FormLayout {
        id: formLayout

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

        QQC2.SpinBox {
            id: itemSpacingSpinBox
            Kirigami.FormData.label: i18n("Gap Between Sliders (px):")
            from: 0
            to: 16
            value: 6
        }

        QQC2.SpinBox {
            id: borderRadiusSpinBox
            Kirigami.FormData.label: i18n("Border Radius (px):")
            from: 0
            to: 20
            value: 8
        }

        // Latency Label section
        Kirigami.Separator {
            Kirigami.FormData.label: i18n("Audio Latency")
            Kirigami.FormData.isSection: true
        }

        QQC2.CheckBox {
            id: showLatencyLabelCheckBox
            Kirigami.FormData.label: i18n("Show Latency:")
            checked: true
        }

        QQC2.SpinBox {
            id: latencyLabelFontSizeSpinBox
            Kirigami.FormData.label: i18n("Font Size (pt):")
            from: 6
            to: 24
            value: 8
            enabled: showLatencyLabelCheckBox.checked
        }

        // Colors section
        Kirigami.Separator {
            Kirigami.FormData.label: i18n("Colors")
            Kirigami.FormData.isSection: true
        }

        KQControls.ColorButton {
            id: backgroundColorButton
            Kirigami.FormData.label: i18n("Background Color:")
            color: "#4a5568"
            showAlphaChannel: true
            dialogTitle: i18n("Background Color")
        }

        KQControls.ColorButton {
            id: volumeFillColorButton
            Kirigami.FormData.label: i18n("Volume Fill Color:")
            color: "#667eea"
            showAlphaChannel: true
            dialogTitle: i18n("Volume Fill Color")
        }

        KQControls.ColorButton {
            id: hoverColorButton
            Kirigami.FormData.label: i18n("Hover Color:")
            color: "#5a6fd8"
            showAlphaChannel: true
            dialogTitle: i18n("Hover Color")
        }

        KQControls.ColorButton {
            id: textColorButton
            Kirigami.FormData.label: i18n("Text Color:")
            color: "#ffffff"
            showAlphaChannel: true
            dialogTitle: i18n("Text Color")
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
                        fontDialog.fontChosen = Kirigami.Theme.defaultFont;
                    }
                }
            }

            QQC2.Button {
                text: i18nc("@action:button", "Choose Style…")
                icon.name: "settings-configure"
                enabled: manualFontAndSizeRadioButton.checked
                onClicked: {
                    fontDialog.currentFont = fontDialog.fontChosen;
                    fontDialog.open();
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
    }

    // Font dialog following the digital clock approach
    Platform.FontDialog {
        id: fontDialog
        title: i18nc("@title:window", "Choose a Font")
        modality: Qt.WindowModal
        parentWindow: parent.Window.window

        property font fontChosen: Kirigami.Theme.defaultFont

        onAccepted: {
            fontChosen = font;
        }
    }
}
