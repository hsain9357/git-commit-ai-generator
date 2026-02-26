#!/bin/bash

# Configuration
INSTALL_NAME="git-ai"
INSTALL_DIR="/usr/local/bin"
CONFIG_FILE="$HOME/.gemini_git_key"

echo "Uninstalling $INSTALL_NAME..."

# Remove the binary
if [ -f "$INSTALL_DIR/$INSTALL_NAME" ]; then
    echo "Removing $INSTALL_DIR/$INSTALL_NAME (may require sudo)..."
    if sudo rm "$INSTALL_DIR/$INSTALL_NAME"; then
        echo "Successfully removed the $INSTALL_NAME command."
    else
        echo "Failed to remove $INSTALL_DIR/$INSTALL_NAME. Please check permissions."
    fi
else
    echo "Command '$INSTALL_NAME' not found in $INSTALL_DIR."
fi

# Optional: Remove API key
if [ -f "$CONFIG_FILE" ]; then
    read -p "Do you also want to remove your stored Gemini API key? ($CONFIG_FILE) (y/n): " REMOVE_KEY
    if [[ "$REMOVE_KEY" =~ ^[Yy]$ ]]; then
        rm "$CONFIG_FILE"
        echo "API key removed."
    else
        echo "API key preserved at $CONFIG_FILE."
    fi
fi

echo "Uninstallation complete."
