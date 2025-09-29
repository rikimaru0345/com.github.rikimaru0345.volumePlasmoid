import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.15
import org.kde.kirigami 2.20 as Kirigami
import org.kde.kcmutils as KCM
import org.kde.kquickcontrols as KQControls
import "fontUtils.js" as FontUtils

KCM.SimpleKCM {
    property alias cfg_backgroundColor: backgroundColorButton.color
    property alias cfg_volumeFillColor: volumeFillColorButton.color
    property alias cfg_hoverColor: hoverColorButton.color
    property alias cfg_textColor: textColorButton.color

    property alias cfg_itemHeight: itemHeightSpinBox.value
    property alias cfg_iconSize: iconSizeSpinBox.value
    property alias cfg_itemSpacing: itemSpacingSpinBox.value
    property alias cfg_borderRadius: borderRadiusSpinBox.value
    property alias cfg_showLatencyLabel: showLatencyLabelCheckBox.checked

    // Font string properties
    property string cfg_mainLabelFont
    property string cfg_latencyLabelFont
    property string cfg_subtitleLabelFont
    property string cfg_volumePercentageFont

    // Working fonts for dialogs
    property font mainLabelFont
    property font latencyLabelFont
    property font subtitleLabelFont
    property font volumePercentageFont

    Component.onCompleted: {
        // Deserialize font strings to font objects
        mainLabelFont = FontUtils.deserializeQFont(cfg_mainLabelFont);
        latencyLabelFont = FontUtils.deserializeQFont(cfg_latencyLabelFont);
        subtitleLabelFont = FontUtils.deserializeQFont(cfg_subtitleLabelFont);
        volumePercentageFont = FontUtils.deserializeQFont(cfg_volumePercentageFont);
    }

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

        // Fonts section
        Kirigami.Separator {
            Kirigami.FormData.label: i18n("Fonts")
            Kirigami.FormData.isSection: true
        }

        QQC2.Label {
            text: i18n("Note: Font sizes may be adjusted based on available space.")
            textFormat: Text.PlainText
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            Kirigami.FormData.buddyFor: mainLabelButton
        }

        // Main Label Font
        RowLayout {
            Kirigami.FormData.label: i18n("Main Label:")
            spacing: Kirigami.Units.smallSpacing

            QQC2.Button {
                id: mainLabelButton
                text: i18n("Choose Font...")
                icon.name: "preferences-desktop-font"
                onClicked: {
                    mainLabelFontDialog.selectedFont = mainLabelFont;
                    mainLabelFontDialog.open();
                }
            }
        }

        QQC2.Label {
            Layout.leftMargin: Kirigami.Units.largeSpacing
            text: i18nc("@info %1 is the font size, %2 is the font family", "%1pt %2", mainLabelFont.pointSize, mainLabelFont.family)
            textFormat: Text.PlainText
            font: mainLabelFont
        }

        // Latency Label Font
        RowLayout {
            Kirigami.FormData.label: i18n("Latency Label:")
            spacing: Kirigami.Units.smallSpacing
            enabled: showLatencyLabelCheckBox.checked

            QQC2.Button {
                id: latencyLabelButton
                text: i18n("Choose Font...")
                icon.name: "preferences-desktop-font"
                onClicked: {
                    latencyLabelFontDialog.selectedFont = latencyLabelFont;
                    latencyLabelFontDialog.open();
                }
            }
        }

        QQC2.Label {
            Layout.leftMargin: Kirigami.Units.largeSpacing
            text: i18nc("@info %1 is the font size, %2 is the font family", "%1pt %2", latencyLabelFont.pointSize, latencyLabelFont.family)
            textFormat: Text.PlainText
            font: latencyLabelFont
            enabled: showLatencyLabelCheckBox.checked
        }

        // Subtitle Label Font
        RowLayout {
            Kirigami.FormData.label: i18n("Subtitle Label:")
            spacing: Kirigami.Units.smallSpacing

            QQC2.Button {
                id: subtitleLabelButton
                text: i18n("Choose Font...")
                icon.name: "preferences-desktop-font"
                onClicked: {
                    subtitleLabelFontDialog.selectedFont = subtitleLabelFont;
                    subtitleLabelFontDialog.open();
                }
            }
        }

        QQC2.Label {
            Layout.leftMargin: Kirigami.Units.largeSpacing
            text: i18nc("@info %1 is the font size, %2 is the font family", "%1pt %2", subtitleLabelFont.pointSize, subtitleLabelFont.family)
            textFormat: Text.PlainText
            font: subtitleLabelFont
        }

        // Volume Percentage Font
        RowLayout {
            Kirigami.FormData.label: i18n("Volume Percentage:")
            spacing: Kirigami.Units.smallSpacing

            QQC2.Button {
                id: volumePercentageButton
                text: i18n("Choose Font...")
                icon.name: "preferences-desktop-font"
                onClicked: {
                    volumePercentageFontDialog.selectedFont = volumePercentageFont;
                    volumePercentageFontDialog.open();
                }
            }
        }

        QQC2.Label {
            Layout.leftMargin: Kirigami.Units.largeSpacing
            text: i18nc("@info %1 is the font size, %2 is the font family", "%1pt %2", volumePercentageFont.pointSize, volumePercentageFont.family)
            textFormat: Text.PlainText
            font: volumePercentageFont
        }
    }

    // Font Picker Dialogs
    FontPickerDialog {
        id: mainLabelFontDialog
        parent: formLayout.Window.window.contentItem

        onFontChanged: (font) => {
            // Live preview: immediately apply to plasmoid (bypasses Apply button)
            plasmoid.configuration.mainLabelFont = FontUtils.serializeQFont(font);
            mainLabelFont = font;
            cfg_mainLabelFont = FontUtils.serializeQFont(font);
        }

        onFontSelected: (font) => {
            // OK clicked: finalize
            plasmoid.configuration.mainLabelFont = FontUtils.serializeQFont(font);
            mainLabelFont = font;
            cfg_mainLabelFont = FontUtils.serializeQFont(font);
        }

        onFontCancelled: (originalFont) => {
            // Cancel clicked: restore original
            plasmoid.configuration.mainLabelFont = FontUtils.serializeQFont(originalFont);
            mainLabelFont = originalFont;
            cfg_mainLabelFont = FontUtils.serializeQFont(originalFont);
        }
    }

    FontPickerDialog {
        id: latencyLabelFontDialog
        parent: formLayout.Window.window.contentItem

        onFontChanged: (font) => {
            // Live preview: immediately apply to plasmoid (bypasses Apply button)
            plasmoid.configuration.latencyLabelFont = FontUtils.serializeQFont(font);
            latencyLabelFont = font;
            cfg_latencyLabelFont = FontUtils.serializeQFont(font);
        }

        onFontSelected: (font) => {
            // OK clicked: finalize
            plasmoid.configuration.latencyLabelFont = FontUtils.serializeQFont(font);
            latencyLabelFont = font;
            cfg_latencyLabelFont = FontUtils.serializeQFont(font);
        }

        onFontCancelled: (originalFont) => {
            // Cancel clicked: restore original
            plasmoid.configuration.latencyLabelFont = FontUtils.serializeQFont(originalFont);
            latencyLabelFont = originalFont;
            cfg_latencyLabelFont = FontUtils.serializeQFont(originalFont);
        }
    }

    FontPickerDialog {
        id: subtitleLabelFontDialog
        parent: formLayout.Window.window.contentItem

        onFontChanged: (font) => {
            // Live preview: immediately apply to plasmoid (bypasses Apply button)
            plasmoid.configuration.subtitleLabelFont = FontUtils.serializeQFont(font);
            subtitleLabelFont = font;
            cfg_subtitleLabelFont = FontUtils.serializeQFont(font);
        }

        onFontSelected: (font) => {
            // OK clicked: finalize
            plasmoid.configuration.subtitleLabelFont = FontUtils.serializeQFont(font);
            subtitleLabelFont = font;
            cfg_subtitleLabelFont = FontUtils.serializeQFont(font);
        }

        onFontCancelled: (originalFont) => {
            // Cancel clicked: restore original
            plasmoid.configuration.subtitleLabelFont = FontUtils.serializeQFont(originalFont);
            subtitleLabelFont = originalFont;
            cfg_subtitleLabelFont = FontUtils.serializeQFont(originalFont);
        }
    }

    FontPickerDialog {
        id: volumePercentageFontDialog
        parent: formLayout.Window.window.contentItem

        onFontChanged: (font) => {
            // Live preview: immediately apply to plasmoid (bypasses Apply button)
            plasmoid.configuration.volumePercentageFont = FontUtils.serializeQFont(font);
            volumePercentageFont = font;
            cfg_volumePercentageFont = FontUtils.serializeQFont(font);
        }

        onFontSelected: (font) => {
            // OK clicked: finalize
            plasmoid.configuration.volumePercentageFont = FontUtils.serializeQFont(font);
            volumePercentageFont = font;
            cfg_volumePercentageFont = FontUtils.serializeQFont(font);
        }

        onFontCancelled: (originalFont) => {
            // Cancel clicked: restore original
            plasmoid.configuration.volumePercentageFont = FontUtils.serializeQFont(originalFont);
            volumePercentageFont = originalFont;
            cfg_volumePercentageFont = FontUtils.serializeQFont(originalFont);
        }
    }
}