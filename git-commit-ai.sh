#!/bin/bash

# Configuration
CONFIG_FILE="$HOME/.gemini_git_key"
MODEL="gemini-2.0-flash"

# Check if Gemini API Key exists
if [ ! -f "$CONFIG_FILE" ]; then
    echo "Gemini API key not found."
    read -p "Please enter your Gemini API key: " API_KEY
    if [ -z "$API_KEY" ]; then
        echo "Error: API key is required."
        exit 1
    fi
    echo "$API_KEY" > "$CONFIG_FILE"
    chmod 600 "$CONFIG_FILE"
    echo "API key saved to $CONFIG_FILE"
fi

API_KEY=$(cat "$CONFIG_FILE")

# Get staged changes
DIFF=$(git diff --cached)

if [ -z "$DIFF" ]; then
    echo "No staged changes found. Please 'git add' files first."
    exit 1
fi

echo "Generating commit message..."

# Construct the prompt
PROMPT="Generate a git commit message based on the following diff. 
Follow this format:
type(scope): summary

- Bullet points explaining changes
- Use backticks for file names or code symbols

Example:
feat(checkout): add support for existing orders and payment resumption

- Updated \`OrdersService\` in the backend to include user and items when fetching order details.
- Enhanced the \`Checkout\` component to handle an \`orderId\` query parameter.

Diff:
$DIFF"

# Call Gemini API
RESPONSE=$(curl -s -X POST "https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent?key=${API_KEY}" \
    -H "Content-Type: application/json" \
    -d "{
        \"contents\": [{
            \"parts\": [{
                \"text\": $(echo "$PROMPT" | jq -Rs .)
            }]
        }]
    }")

# Extract the message using jq
COMMIT_MSG=$(echo "$RESPONSE" | jq -r '.candidates[0].content.parts[0].text' | sed 's/```//g')

if [ "$COMMIT_MSG" == "null" ] || [ -z "$COMMIT_MSG" ]; then
    echo "Error: Failed to generate message."
    echo "API Response: $RESPONSE"
    exit 1
fi

echo -e "\nProposed Commit Message:\n"
echo "----------------------------------------"
echo "$COMMIT_MSG"
echo "----------------------------------------"

read -p "Apply this commit message? (y/n): " CONFIRM
if [[ "$CONFIRM" =~ ^[Yy]$ ]]; then
    git commit -m "$COMMIT_MSG"
else
    echo "Commit aborted."
fi
