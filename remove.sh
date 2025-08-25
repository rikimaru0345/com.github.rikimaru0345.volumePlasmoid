#!/bin/bash

PLASMOID_NAME="org.kde.plasma.volumePlasmoid"

echo "Removing Volume Plasmoid..."

# Check if kpackagetool5 or kpackagetool6 is available
if command -v kpackagetool6 &> /dev/null; then
    KPACKAGE_TOOL="kpackagetool6"
elif command -v kpackagetool5 &> /dev/null; then
    KPACKAGE_TOOL="kpackagetool5"
else
    echo "Error: Neither kpackagetool6 nor kpackagetool5 found. Please install KDE development tools."
    exit 1
fi

# Remove the plasmoid
echo "Removing plasmoid using $KPACKAGE_TOOL..."
if $KPACKAGE_TOOL -t Plasma/Applet -r $PLASMOID_NAME; then
    echo "✅ Volume Plasmoid removed successfully!"
else
    echo "❌ Removal failed or plasmoid was not installed!"
    exit 1
fi