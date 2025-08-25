#!/bin/bash

PLASMOID_NAME="org.kde.plasma.volumePlasmoid"
CURRENT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "Installing Volume Plasmoid..."

# Check if kpackagetool5 or kpackagetool6 is available
if command -v kpackagetool6 &> /dev/null; then
    KPACKAGE_TOOL="kpackagetool6"
elif command -v kpackagetool5 &> /dev/null; then
    KPACKAGE_TOOL="kpackagetool5"
else
    echo "Error: Neither kpackagetool6 nor kpackagetool5 found. Please install KDE development tools."
    exit 1
fi

# Remove existing installation if it exists
echo "Removing any existing installation..."
$KPACKAGE_TOOL -t Plasma/Applet -r $PLASMOID_NAME 2>/dev/null

# Install the plasmoid
echo "Installing plasmoid using $KPACKAGE_TOOL..."
if $KPACKAGE_TOOL -t Plasma/Applet -i "$CURRENT_DIR"; then
    echo "✅ Volume Plasmoid installed successfully!"
    echo ""
    echo "To add it to your desktop:"
    echo "1. Right-click on your desktop"
    echo "2. Select 'Add Widgets...'"
    echo "3. Search for 'Volume Display'"
    echo "4. Drag it to your desktop"
else
    echo "❌ Installation failed!"
    exit 1
fi