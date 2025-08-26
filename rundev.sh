#!/bin/bash

# Quick development testing using plasmoidviewer -a .
# This approach doesn't require installing/removing the plasmoid

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Quick Development Testing ==="
echo "Testing plasmoid directly from source directory..."
echo ""

if command -v plasmoidviewer &> /dev/null; then
    echo "✅ plasmoidviewer found"
    echo "Opening plasmoid preview window..."
    echo "Close the window when done testing."
    echo ""

    # Use plasmoidviewer with current directory - this allows testing without installation
    cd "$SCRIPT_DIR"
    plasmoidviewer -a .
else
    echo "❌ plasmoidviewer not found!"
fi
