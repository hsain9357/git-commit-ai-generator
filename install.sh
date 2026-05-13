#!/bin/bash

# Configuration
SCRIPT_NAME="git-commit-ai.sh"
INSTALL_NAME="git-ai"
INSTALL_DIR="/usr/local/bin"

echo "Installing $INSTALL_NAME..."

# Check dependencies
for cmd in curl jq git; do
    if ! command -v $cmd &> /dev/null; then
        echo "Error: $cmd is not installed. Please install it first."
        exit 1
    fi
done

# Check if script exists
if [ ! -f "$SCRIPT_NAME" ]; then
    echo "Error: $SCRIPT_NAME not found in current directory."
    exit 1
fi

# Make executable
chmod +x "$SCRIPT_NAME"

# Move to install directory
echo "Moving script to $INSTALL_DIR/$INSTALL_NAME (may require sudo)..."
if sudo cp "$SCRIPT_NAME" "$INSTALL_DIR/$INSTALL_NAME"; then
    echo "Successfully installed! You can now use '$INSTALL_NAME' from any git repository."
    echo ""
    echo "Supported providers: gemini (default), deepseek"
    echo "  - Switch with: git-ai --set-provider [gemini|deepseek]"
    echo "  - Or set: export GIT_AI_PROVIDER=deepseek"
    echo ""
    echo "First time usage will prompt for your API key."
else
    echo "Failed to install to $INSTALL_DIR. Please check permissions."
    exit 1
fi
