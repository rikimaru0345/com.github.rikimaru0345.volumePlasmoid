import QtQuick 2.15
import QtQuick.Controls 2.15 as QQC2
import QtQuick.Layouts 1.15
import QtQuick.Dialogs
import org.kde.kirigami 2.20 as Kirigami

RowLayout {
    id: root
    
    property color color: "#ffffff"
    property string label: "Color"
    
    spacing: Kirigami.Units.smallSpacing
    
    // Color preview button with native color picker
    QQC2.Button {
        id: colorButton
        Layout.preferredWidth: 120
        Layout.preferredHeight: 32
        
        contentItem: RowLayout {
            spacing: Kirigami.Units.smallSpacing
            
            Rectangle {
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
                Layout.alignment: Qt.AlignVCenter
                color: root.color
                border.color: Kirigami.Theme.textColor
                border.width: 1
                radius: 2
            }
            
            QQC2.Label {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
                text: i18n("Pick Color")
                elide: Text.ElideRight
            }
        }
        
        onClicked: colorDialog.open()
    }
    
    // Hex input field
    QQC2.TextField {
        id: hexField
        Layout.preferredWidth: 80
        Layout.preferredHeight: 32
        
        text: root.color.toString().toUpperCase()
        placeholderText: "#FFFFFF"
        
        validator: RegularExpressionValidator {
            regularExpression: /^#[0-9A-Fa-f]{6}$/
        }
        
        onTextChanged: {
            if (acceptableInput && text !== root.color.toString().toUpperCase()) {
                root.color = text
            }
        }
        
        // Update field when color changes from color picker
        Connections {
            target: root
            function onColorChanged() {
                if (hexField.text.toUpperCase() !== root.color.toString().toUpperCase()) {
                    hexField.text = root.color.toString().toUpperCase()
                }
            }
        }
    }
    
    // Native color picker dialog
    ColorDialog {
        id: colorDialog
        title: i18n("Select %1", root.label)
        selectedColor: root.color
        
        onAccepted: {
            root.color = selectedColor
        }
    }
}