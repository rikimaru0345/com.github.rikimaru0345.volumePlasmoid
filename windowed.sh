#!/bin/bash

PLASMOID_NAME="org.kde.plasma.volumePlasmoid"

echo "Testing/Debugging Volume Plasmoid..."
echo ""

# Check if kpackagetool5 or kpackagetool6 is available
if command -v kpackagetool6 &> /dev/null; then
    KPACKAGE_TOOL="kpackagetool6"
elif command -v kpackagetool5 &> /dev/null; then
    KPACKAGE_TOOL="kpackagetool5"
else
    echo "Error: Neither kpackagetool6 nor kpackagetool5 found. Please install KDE development tools."
    exit 1
fi

echo "=== System Information ==="
echo "KDE Package Tool: $KPACKAGE_TOOL"
echo "Plasma Version: $(plasmashell --version 2>/dev/null || echo "Unknown")"
echo ""

echo "=== Checking Dependencies ==="
if command -v pactl &> /dev/null; then
    echo "✅ pactl found"
    echo "Current volume: $(pactl get-sink-volume @DEFAULT_SINK@ 2>/dev/null | grep -oP '\d+(?=%)' | head -1 || echo "Unable to get volume")%"
else
    echo "❌ pactl not found - Volume detection will not work!"
    echo "Install PulseAudio utilities: sudo pacman -S pulseaudio-utils (or equivalent)"
fi

if command -v plasmawindowed &> /dev/null; then
    echo "✅ plasmawindowed found"
else
    echo "❌ plasmawindowed not found - Preview testing will not work!"
    echo "Install plasma-workspace package"
fi
echo ""

echo "=== Checking Plasmoid Installation ==="
if $KPACKAGE_TOOL -t Plasma/Applet -s "$PLASMOID_NAME" &>/dev/null; then
    echo "✅ Volume Plasmoid is installed"

    echo ""
    echo "=== Testing Plasmoid Preview ==="
    if command -v plasmawindowed &> /dev/null; then
        echo "Opening plasmoid preview window..."
        echo "Close the window when done testing."
        echo ""
        plasmawindowed "$PLASMOID_NAME"
    else
        echo "❌ Cannot open preview - plasmawindowed not available"
    fi
else
    echo "❌ Volume Plasmoid is not installed"
    echo "Run ./install.sh to install it first"
fi
echo ""

echo "=== QML Syntax Check ==="
if command -v qmllint &> /dev/null; then
    echo "Checking QML syntax with qmllint..."
    qmllint contents/ui/main.qml
    echo ""
    
    # Test QML file loading with qml runtime tool if available
    if command -v qml &> /dev/null; then
        echo "Testing QML file loading..."
        timeout 3s qml contents/ui/main.qml --quit 2>/dev/null || echo "QML file test completed"
    fi
elif command -v qmlscene &> /dev/null; then
    echo "Using fallback qmlscene for syntax checking..."
    qmlscene --quit contents/ui/main.qml 2>&1 | head -10
else
    echo "⚠️  Neither qmllint nor qmlscene available for syntax checking"
    echo "Install Qt development tools for QML validation"
fi
echo ""

echo "=== Debug Information ==="
echo "Manual testing commands:"
echo "• Preview: plasmawindowed $PLASMOID_NAME"
echo "• Volume test: pactl get-sink-volume @DEFAULT_SINK@"
echo "• Plasma logs: journalctl -f | grep plasma"
echo "• QML debug: QML_IMPORT_TRACE=1 plasmawindowed $PLASMOID_NAME"
echo "• QML lint: qmllint contents/ui/main.qml"
echo "• QML test: qml contents/ui/main.qml"
