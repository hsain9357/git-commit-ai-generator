#!/bin/bash

# Configuration
INSTALL_NAME="git-ai"
INSTALL_DIR="/usr/local/bin"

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

# Remove provider config
PROVIDER_CONFIG="$HOME/.git-ai-provider"
CUSTOM_CONFIG_FILE="$HOME/.git-ai-custom"
if [ -f "$PROVIDER_CONFIG" ]; then
    rm "$PROVIDER_CONFIG"
    echo "Provider config removed."
fi
if [ -f "$CUSTOM_CONFIG_FILE" ]; then
    rm "$CUSTOM_CONFIG_FILE"
    echo "Custom provider config removed."
fi

# Remove API key files
for key_file in "$HOME/.gemini_git_key" "$HOME/.deepseek_git_key" "$HOME/.openrouter_git_key"; do
    if [ -f "$key_file" ]; then
        read -p "Do you also want to remove your stored API key ($key_file)? (y/n): " REMOVE_KEY
        if [[ "$REMOVE_KEY" =~ ^[Yy]$ ]]; then
            rm "$key_file"
            echo "API key removed: $key_file"
        else
            echo "API key preserved at $key_file."
        fi
    fi
done

echo "Uninstallation complete."
