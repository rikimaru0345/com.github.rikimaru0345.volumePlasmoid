#!/bin/bash

# Common functions and variables for plasmoid scripts

# Function to get plasmoid ID from metadata.json
get_plasmoid_id() {
    local metadata_file="${1:-metadata.json}"
    if [[ -f "$metadata_file" ]]; then
        # Use jq if available, otherwise fall back to grep/sed
        if command -v jq &> /dev/null; then
            jq -r '.KPlugin.Id' "$metadata_file" 2>/dev/null
        else
            # Fallback method using grep and sed
            grep -o '"Id"[[:space:]]*:[[:space:]]*"[^"]*"' "$metadata_file" | sed 's/.*"Id"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/'
        fi
    else
        echo ""
    fi
}

# Function to get plasmoid name from metadata.json
get_plasmoid_name() {
    local metadata_file="${1:-metadata.json}"
    if [[ -f "$metadata_file" ]]; then
        if command -v jq &> /dev/null; then
            jq -r '.KPlugin.Name' "$metadata_file" 2>/dev/null
        else
            grep -o '"Name"[[:space:]]*:[[:space:]]*"[^"]*"' "$metadata_file" | sed 's/.*"Name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/'
        fi
    else
        echo ""
    fi
}

# Function to detect kpackage tool
get_kpackage_tool() {
    if command -v kpackagetool6 &> /dev/null; then
        echo "kpackagetool6"
    elif command -v kpackagetool5 &> /dev/null; then
        echo "kpackagetool5"
    else
        echo ""
    fi
}

# Function to check if plasmawindowed is available
check_plasmawindowed() {
    command -v plasmawindowed &> /dev/null
}

# Function to check if plasmoidviewer is available
check_plasmoidviewer() {
    command -v plasmoidviewer &> /dev/null
}