#!/bin/bash

# Configuration
GEMINI_CONFIG_FILE="$HOME/.gemini_git_key"
DEEPSEEK_CONFIG_FILE="$HOME/.deepseek_git_key"
PROVIDER_CONFIG="$HOME/.git-ai-provider"

# Markdown renderer preference
# 1 = always render markdown (requires glow). 0 = plain text. auto = use glow if available.
RENDER="${GIT_AI_RENDER:-auto}"

# Parse arguments
YES=0
while [ $# -gt 0 ]; do
    case "$1" in
        --set-provider|-s)
            if [ -z "$2" ] || { [ "$2" != "gemini" ] && [ "$2" != "deepseek" ]; }; then
                echo "Usage: git-ai [--set-provider|-s] [gemini|deepseek] [--yes|-Y]"
                exit 1
            fi
            echo "$2" > "$PROVIDER_CONFIG"
            echo "Provider set to '$2'"
            exit 0
            ;;
        --yes|-Y)
            YES=1
            shift
            ;;
        *)
            shift
            ;;
    esac
done

# Determine provider (env var takes precedence, then config file, default gemini)
if [ -n "$GIT_AI_PROVIDER" ]; then
    PROVIDER="$GIT_AI_PROVIDER"
elif [ -f "$PROVIDER_CONFIG" ]; then
    PROVIDER=$(cat "$PROVIDER_CONFIG")
else
    PROVIDER="gemini"
fi

# Provider-specific setup
case "$PROVIDER" in
    gemini)
        CONFIG_FILE="$GEMINI_CONFIG_FILE"
        MODEL="${GEMINI_MODEL:-gemini-3-flash-preview}"
        ;;
    deepseek)
        CONFIG_FILE="$DEEPSEEK_CONFIG_FILE"
        MODEL="${DEEPSEEK_MODEL:-deepseek-chat}"
        ;;
    *)
        echo "Error: Unknown provider '$PROVIDER'. Supported: gemini, deepseek"
        exit 1
        ;;
esac

# Check if API key exists
if [ ! -f "$CONFIG_FILE" ]; then
    echo "API key not found for provider '$PROVIDER'."
    read -p "Please enter your $PROVIDER API key: " API_KEY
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

# Call the appropriate API
case "$PROVIDER" in
    gemini)
        RESPONSE=$(curl -s -X POST "https://generativelanguage.googleapis.com/v1beta/models/${MODEL}:generateContent?key=${API_KEY}" \
            -H "Content-Type: application/json" \
            -d "{
                \"contents\": [{
                    \"parts\": [{
                        \"text\": $(echo "$PROMPT" | jq -Rs .)
                    }]
                }]
            }")
        COMMIT_MSG=$(echo "$RESPONSE" | jq -r '.candidates[0].content.parts[0].text' | sed 's/```//g')
        ;;
    deepseek)
        RESPONSE=$(curl -s -X POST "https://api.deepseek.com/v1/chat/completions" \
            -H "Content-Type: application/json" \
            -H "Authorization: Bearer $API_KEY" \
            -d "{
                \"model\": \"$MODEL\",
                \"messages\": [{
                    \"role\": \"user\",
                    \"content\": $(echo "$PROMPT" | jq -Rs .)
                }]
            }")
        COMMIT_MSG=$(echo "$RESPONSE" | jq -r '.choices[0].message.content' | sed 's/```//g')
        ;;
esac

if [ "$COMMIT_MSG" == "null" ] || [ -z "$COMMIT_MSG" ]; then
    echo "Error: Failed to generate message."
    echo "API Response: $RESPONSE"
    exit 1
fi

# Display the markdown commit message
render_markdown() {
    local msg="$1"

    case "$RENDER" in
        1|always|force)
            render_with_glow "$msg"
            [ "$?" -ne 0 ] && { echo "Error: glow not available. Install it or set GIT_AI_RENDER=auto/0."; exit 1; }
            ;;
        0|no|plain)
            echo "$msg"
            ;;
        *)
            # auto: use glow if available, else plain text
            render_with_glow "$msg" || echo "$msg"
            ;;
    esac
}

render_with_glow() {
    local msg="$1"
    if command -v glow &> /dev/null; then
        printf '%s\n' "$msg" | glow -
        return 0
    fi
    return 1
}

echo -e "\nProposed Commit Message:\n"
echo "----------------------------------------"
render_markdown "$COMMIT_MSG"
echo "----------------------------------------"
if [ "$YES" -eq 1 ]; then
    git commit -m "$COMMIT_MSG"
else
    read -p "Apply this commit message? (y/n): " CONFIRM
    if [[ "$CONFIRM" =~ ^[Yy]$ ]]; then
        git commit -m "$COMMIT_MSG"
    else
        echo "Commit aborted."
    fi
fi
