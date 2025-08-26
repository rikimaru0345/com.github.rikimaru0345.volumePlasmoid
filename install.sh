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

echo "Installing $PLASMOID_NAME ($PLASMOID_ID)..."

# Check for kpackage tool
KPACKAGE_TOOL=$(get_kpackage_tool)
if [[ -z "$KPACKAGE_TOOL" ]]; then
    echo "Error: Neither kpackagetool6 nor kpackagetool5 found. Please install KDE development tools."
    exit 1
fi

# Remove existing installation if it exists
echo "Removing any existing installation..."
$KPACKAGE_TOOL -t Plasma/Applet -r "$PLASMOID_ID" 2>/dev/null

# Install the plasmoid
echo "Installing plasmoid using $KPACKAGE_TOOL..."
if $KPACKAGE_TOOL -t Plasma/Applet -i "$SCRIPT_DIR"; then
    echo "✅ $PLASMOID_NAME installed successfully!"
    echo ""
    echo "To add it to your desktop:"
    echo "1. Right-click on your desktop"
    echo "2. Select 'Add Widgets...'"
    echo "3. Search for '$PLASMOID_NAME'"
    echo "4. Drag it to your desktop"
    echo ""
    
    # Option to restart plasmashell
    echo "Do you want to restart plasmashell to refresh the widget list? [y/N]"
    read -r response
    if [[ "$response" =~ ^[Yy]$ ]]; then
        echo "Restarting plasmashell..."
        # Use nohup and disown to detach the process
        nohup plasmashell --replace > /dev/null 2>&1 & disown
        echo "✅ plasmashell restart initiated in background"
    else
        echo "Note: You may need to restart plasmashell manually to see new widgets"
    fi
else
    echo "❌ Installation failed!"
    exit 1
fi