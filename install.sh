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

# Check for glow (optional, for markdown rendering)
if command -v glow &> /dev/null; then
    echo "✓ glow found (markdown rendering enabled)"
else
    echo "Note: 'glow' is not installed. Commit messages will display as plain text."
    echo "      Install it for rendered markdown output:"
    echo "        - Arch:       sudo pacman -S glow"
    echo "        - Debian/Ubuntu: sudo apt install glow  (or use a glown package)"
    echo "        - macOS:      brew install glow"
    echo "        - Other:      https://github.com/charmbracelet/glow"
    read -p "Attempt to install glow now? (y/n): " INSTALL_GLOW
    if [[ "$INSTALL_GLOW" =~ ^[Yy]$ ]]; then
        if command -v apt-get &> /dev/null; then
            sudo apt-get update && sudo apt-get install -y glow
        elif command -v pacman &> /dev/null; then
            sudo pacman -S --noconfirm glow
        elif command -v brew &> /dev/null; then
            brew install glow
        else
            echo "Unsupported package manager. Please install glow manually: https://github.com/charmbracelet/glow"
        fi
    fi
fi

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
    echo "Supported providers: gemini (default), deepseek, custom, openrouter"
    echo "  - Switch with: git-ai --set-provider [gemini|deepseek|custom|openrouter]"
    echo "  - Or set: export GIT_AI_PROVIDER=openrouter"
    echo ""
    echo "First time usage will prompt for your API key."
else
    echo "Failed to install to $INSTALL_DIR. Please check permissions."
    exit 1
fi
