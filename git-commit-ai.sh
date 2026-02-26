#!/bin/bash

# Configuration
CONFIG_FILE="$HOME/.gemini_git_key"
MODEL="gemini-3-flash-preview"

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
PROMPT="Analyze the provided git diff and generate a professional commit message.

Guidelines:
1. Use the Conventional Commits format: <type>(<scope>): <summary>
2. Choose the most appropriate type:
   - feat: A new feature
   - fix: A bug fix
   - refactor: Code change that neither fixes a bug nor adds a feature
   - docs: Documentation changes
   - style: Formatting, missing semi colons, etc; no code change
   - perf: Code change that improves performance
   - test: Adding missing tests or correcting existing tests
   - chore: Updating build tasks, package manager configs, etc.
3. Scope should be a brief noun describing the section of the codebase (e.g., checkout, api, auth).
4. Summary should be in present tense, lowercase, and no period at the end.
5. Provide a detailed body using bullet points to explain 'what' and 'why' behind the changes.
6. Use backticks for file names, variable names, or code symbols.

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
