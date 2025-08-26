#!/bin/bash

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/scripts/common.sh"

# Get plasmoid information from metadata.json
PLASMOID_ID=$(get_plasmoid_id "$SCRIPT_DIR/metadata.json")
PLASMOID_NAME=$(get_plasmoid_name "$SCRIPT_DIR/metadata.json")

if [[ -z "$PLASMOID_ID" ]]; then
    echo "Error: Could not read plasmoid ID from metadata.json"
    exit 1
fi

echo "Removing $PLASMOID_NAME ($PLASMOID_ID)..."

# Check for kpackage tool
KPACKAGE_TOOL=$(get_kpackage_tool)
if [[ -z "$KPACKAGE_TOOL" ]]; then
    echo "Error: Neither kpackagetool6 nor kpackagetool5 found. Please install KDE development tools."
    exit 1
fi

# Remove the plasmoid
echo "Removing plasmoid using $KPACKAGE_TOOL..."
if $KPACKAGE_TOOL -t Plasma/Applet -r "$PLASMOID_ID"; then
    echo "✅ $PLASMOID_NAME removed successfully!"
else
    echo "❌ Removal failed or plasmoid was not installed!"
    exit 1
fi