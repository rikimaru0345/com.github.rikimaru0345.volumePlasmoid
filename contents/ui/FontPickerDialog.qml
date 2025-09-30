import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.15
import org.kde.kirigami 2.20 as Kirigami

QQC2.Dialog {
    id: fontPickerDialog

    title: i18n("Choose Font")
    modal: true

    width: Math.min(Kirigami.Units.gridUnit * 45, parent.width * 0.9)
    height: Math.min(Kirigami.Units.gridUnit * 35, parent.height * 0.9)

    property font selectedFont: Qt.font({
        family: "Sans Serif",
        pointSize: 10,
        weight: Font.Normal,
        italic: false
    })

    // Temporary working font that's modified as user changes selections
    property font workingFont: selectedFont

    // Store original font to restore on cancel
    property font originalFont

    // Flag to prevent initialization changes from triggering signals
    property bool isDialogOpen: false

    signal fontSelected(font font)
    signal fontModified(font font)
    signal fontCancelled(font originalFont)

    // Font weight presets
    readonly property var fontWeights: [
        { name: i18n("Thin"), value: 100 },
        { name: i18n("Extra Light"), value: 200 },
        { name: i18n("Light"), value: 300 },
        { name: i18n("Normal"), value: 400 },
        { name: i18n("Medium"), value: 500 },
        { name: i18n("Semi Bold"), value: 600 },
        { name: i18n("Bold"), value: 700 },
        { name: i18n("Extra Bold"), value: 800 },
        { name: i18n("Black"), value: 900 }
    ]

    onAboutToShow: {
        // Mark dialog as open to allow change signals
        isDialogOpen = true;

        // Store the original font for potential cancel
        originalFont = selectedFont;

        // Reset working font to current selection
        workingFont = selectedFont;

        // Update controls
        fontFamilyField.text = workingFont.family;
        fontWeightField.value = workingFont.weight;
        fontSizeField.value = workingFont.pointSize;
        italicCheckBox.checked = workingFont.italic;

        // Select in lists
        var familyIndex = fontFamilyList.model.indexOf(workingFont.family);
        if (familyIndex >= 0) {
            fontFamilyList.currentIndex = familyIndex;
            fontFamilyList.positionViewAtIndex(familyIndex, ListView.Center);
        }

        var weightIndex = fontWeights.findIndex(w => w.value === workingFont.weight);
        if (weightIndex >= 0) {
            fontWeightList.currentIndex = weightIndex;
            fontWeightList.positionViewAtIndex(weightIndex, ListView.Center);
        }

        var sizeIndex = fontSizeList.model.indexOf(workingFont.pointSize);
        if (sizeIndex >= 0) {
            fontSizeList.currentIndex = sizeIndex;
            fontSizeList.positionViewAtIndex(sizeIndex, ListView.Center);
        }
    }

    onWorkingFontChanged: {
        // Only emit live changes if dialog is actually open (not during initialization)
        if (isDialogOpen) {
            fontModified(workingFont);
        } else {
            console.log("[FontPickerDialog] Ignoring workingFont change - dialog not open yet");
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: Kirigami.Units.smallSpacing

        // Three column layout: Font Family | Weight | Size
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Kirigami.Units.smallSpacing

            // Font Family Column
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Kirigami.Units.smallSpacing

                QQC2.Label {
                    text: i18n("Font:")
                    font.bold: true
                }

                QQC2.TextField {
                    id: fontFamilyField
                    Layout.fillWidth: true
                    text: workingFont.family
                    onTextChanged: {
                        if (text && Qt.fontFamilies().indexOf(text) >= 0) {
                            workingFont = Qt.font({
                                family: text,
                                pointSize: workingFont.pointSize,
                                weight: workingFont.weight,
                                italic: workingFont.italic
                            });
                        }

                        // Find matching font and update ListView selection
                        var families = Qt.fontFamilies();
                        var exactMatch = families.indexOf(text);

                        if (exactMatch >= 0) {
                            // Exact match found
                            fontFamilyList.currentIndex = exactMatch;
                            fontFamilyList.positionViewAtIndex(exactMatch, ListView.Center);
                        } else if (text.length > 0) {
                            // Try to find partial match (case insensitive)
                            var lowerText = text.toLowerCase();
                            for (var i = 0; i < families.length; i++) {
                                if (families[i].toLowerCase().startsWith(lowerText)) {
                                    fontFamilyList.currentIndex = i;
                                    fontFamilyList.positionViewAtIndex(i, ListView.Center);

                                    // Auto-complete with selection
                                    var cursorPos = fontFamilyField.cursorPosition;
                                    fontFamilyField.text = families[i];
                                    fontFamilyField.select(cursorPos, families[i].length);
                                    break;
                                }
                            }
                        }
                    }
                }

                QQC2.ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    ListView {
                        id: fontFamilyList
                        model: Qt.fontFamilies()

                        delegate: QQC2.ItemDelegate {
                            width: ListView.view.width
                            text: modelData
                            highlighted: ListView.isCurrentItem

                            onClicked: {
                                fontFamilyList.currentIndex = index;
                                fontFamilyField.text = modelData;
                                workingFont = Qt.font({
                                    family: modelData,
                                    pointSize: workingFont.pointSize,
                                    weight: workingFont.weight,
                                    italic: workingFont.italic
                                });
                            }
                        }
                    }
                }
            }

            // Weight Column
            ColumnLayout {
                Layout.fillHeight: true
                Layout.preferredWidth: Kirigami.Units.gridUnit * 10
                spacing: Kirigami.Units.smallSpacing

                QQC2.Label {
                    text: i18n("Weight:")
                    font.bold: true
                }

                QQC2.SpinBox {
                    id: fontWeightField
                    Layout.fillWidth: true
                    from: 1
                    to: 999
                    value: 400
                    stepSize: 1

                    onValueModified: {
                        workingFont.weight = value;

                        // Update ListView selection to match weight
                        var weightIndex = fontPickerDialog.fontWeights.findIndex(w => w.value === value);
                        if (weightIndex >= 0) {
                            fontWeightList.currentIndex = weightIndex;
                            fontWeightList.positionViewAtIndex(weightIndex, ListView.Center);
                        } else {
                            // No exact match, clear selection
                            fontWeightList.currentIndex = -1;
                        }
                    }

                    // Custom wheel event for ±100 steps
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.NoButton
                        onWheel: (wheel) => {
                            var newValue;
                            if (wheel.angleDelta.y > 0) {
                                newValue = Math.min(fontWeightField.to, fontWeightField.value + 100);
                            } else {
                                newValue = Math.max(fontWeightField.from, fontWeightField.value - 100);
                            }
                            fontWeightField.value = newValue;
                            workingFont.weight = newValue;

                            // Update ListView selection
                            var weightIndex = fontPickerDialog.fontWeights.findIndex(w => w.value === newValue);
                            if (weightIndex >= 0) {
                                fontWeightList.currentIndex = weightIndex;
                                fontWeightList.positionViewAtIndex(weightIndex, ListView.Center);
                            } else {
                                fontWeightList.currentIndex = -1;
                            }

                            wheel.accepted = true;
                        }
                    }
                }

                QQC2.ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    ListView {
                        id: fontWeightList
                        model: fontPickerDialog.fontWeights

                        delegate: QQC2.ItemDelegate {
                            width: ListView.view.width
                            text: modelData.name
                            highlighted: ListView.isCurrentItem

                            onClicked: {
                                fontWeightList.currentIndex = index;
                                fontWeightField.value = modelData.value;
                                workingFont.weight = modelData.value;
                            }
                        }
                    }
                }
            }

            // Size Column
            ColumnLayout {
                Layout.fillHeight: true
                Layout.preferredWidth: Kirigami.Units.gridUnit * 8
                spacing: Kirigami.Units.smallSpacing

                QQC2.Label {
                    text: i18n("Size:")
                    font.bold: true
                }

                QQC2.SpinBox {
                    id: fontSizeField
                    Layout.fillWidth: true
                    from: 6
                    to: 96
                    value: 10
                    stepSize: 1

                    onValueModified: {
                        workingFont.pointSize = value;

                        // Update ListView selection to match size
                        var sizeIndex = fontSizeList.model.indexOf(value);
                        if (sizeIndex >= 0) {
                            fontSizeList.currentIndex = sizeIndex;
                            fontSizeList.positionViewAtIndex(sizeIndex, ListView.Center);
                        } else {
                            // No exact match, clear selection
                            fontSizeList.currentIndex = -1;
                        }
                    }

                    // Custom wheel event for ±1 steps (default behavior, but explicit)
                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.NoButton
                        onWheel: (wheel) => {
                            var newValue;
                            if (wheel.angleDelta.y > 0) {
                                newValue = Math.min(fontSizeField.to, fontSizeField.value + 1);
                            } else {
                                newValue = Math.max(fontSizeField.from, fontSizeField.value - 1);
                            }
                            fontSizeField.value = newValue;
                            workingFont.pointSize = newValue;

                            // Update ListView selection
                            var sizeIndex = fontSizeList.model.indexOf(newValue);
                            if (sizeIndex >= 0) {
                                fontSizeList.currentIndex = sizeIndex;
                                fontSizeList.positionViewAtIndex(sizeIndex, ListView.Center);
                            } else {
                                fontSizeList.currentIndex = -1;
                            }

                            wheel.accepted = true;
                        }
                    }
                }

                QQC2.ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true

                    ListView {
                        id: fontSizeList
                        model: [6, 7, 8, 9, 10, 11, 12, 13, 14, 16, 18, 20, 22, 24, 26, 28, 32, 36, 40, 48, 56, 64, 72, 80, 96]

                        delegate: QQC2.ItemDelegate {
                            width: ListView.view.width
                            text: modelData
                            highlighted: ListView.isCurrentItem

                            onClicked: {
                                fontSizeList.currentIndex = index;
                                fontSizeField.value = modelData;
                                workingFont.pointSize = modelData;
                            }
                        }
                    }
                }
            }
        }

        // Italic checkbox
        QQC2.CheckBox {
            id: italicCheckBox
            text: i18n("Italic")

            onToggled: {
                workingFont.italic = checked;
            }
        }

        // Sample/Preview Section
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            QQC2.Label {
                text: i18n("Sample:")
                font.bold: true
            }

            QQC2.ScrollView {
                Layout.fillWidth: true
                Layout.preferredHeight: Kirigami.Units.gridUnit * 6
                clip: true

                QQC2.TextArea {
                    id: sampleTextArea
                    text: i18n("The Quick Brown Fox Jumps Over The Lazy Dog")
                    font: workingFont
                    wrapMode: TextEdit.Wrap
                    selectByMouse: true
                    background: Rectangle {
                        color: Kirigami.Theme.backgroundColor
                        border.color: Kirigami.Theme.disabledTextColor
                        border.width: 1
                        radius: 4
                    }
                }
            }
        }
    }

    standardButtons: QQC2.Dialog.Ok | QQC2.Dialog.Cancel

    onAccepted: {
        selectedFont = workingFont;
        fontSelected(workingFont);
        isDialogOpen = false;
    }

    onRejected: {
        // Restore original font on cancel
        fontCancelled(originalFont);
        isDialogOpen = false;
    }
}
