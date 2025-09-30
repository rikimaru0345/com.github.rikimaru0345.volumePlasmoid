
// Helper functions for QFont serialization to and from JSON

// Function to serialize a QFont object to a JSON string
function serializeQFont(font) {
    if (!font) {
        return "{}"; // Return empty JSON object for null or undefined font
    }
    return JSON.stringify({
        "family": font.family,
        "pointSize": font.pointSize,
        "weight": font.weight,
        "italic": font.italic,
        // "underline": font.underline,
        // "strikeout": font.strikeout,
        "pixelSize": font.pixelSize,
        "styleHint": font.styleHint,
        "style": font.style,
        // "fixedPitch": font.fixedPitch,
        "styleName": font.styleName,
        // "capitalization": font.capitalization,
        // "letterSpacing": font.letterSpacing,
        // "wordSpacing": font.wordSpacing,
        // "stretch": font.stretch,
        // "kerning": font.kerning
    });
}

// Function to deserialize a JSON string to a QFont object
function deserializeQFont(jsonString) {
    if (!jsonString || jsonString.trim() === "") {
        return Qt.font({}); // Return default font for empty or null string
    }
    try {
        var fontData = JSON.parse(jsonString);
        // Only pass the core properties that Qt.font() accepts reliably
        return Qt.font({
            family: fontData.family || "Sans Serif",
            pointSize: fontData.pointSize || 10,
            weight: fontData.weight || 400,
            italic: fontData.italic || false
        });
    } catch (e) {
        console.error("Failed to parse font JSON:", e);
        return Qt.font({}); // Return default font on parsing error
    }
}
