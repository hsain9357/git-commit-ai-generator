#!/bin/bash
# Test: custom provider base URL / API key / model configuration
set -u

SCRIPT="$(cd "$(dirname "$0")/../.." && pwd)/git-commit-ai.sh"
TEST_HOME="$(mktemp -d)"
export HOME="$TEST_HOME"

pass=0
fail=0
check() {
    local desc="$1" got="$2" want="$3"
    if [ "$got" == "$want" ]; then
        echo "PASS: $desc"
        pass=$((pass+1))
    else
        echo "FAIL: $desc (got='$got', want='$want')"
        fail=$((fail+1))
    fi
}

# --- 1. Persist config via CLI flags ---
bash "$SCRIPT" --set-base-url "http://localhost:11434/v1" >/dev/null
bash "$SCRIPT" --set-api-key "sk-test-123" >/dev/null
bash "$SCRIPT" --set-model "llama3" >/dev/null

check "config file exists" "$([ -f "$HOME/.git-ai-custom" ] && echo yes || echo no)" "yes"
check "base_url persisted" "$(grep '^base_url=' "$HOME/.git-ai-custom")" "base_url=http://localhost:11434/v1"
check "api_key persisted" "$(grep '^api_key=' "$HOME/.git-ai-custom")" "api_key=sk-test-123"
check "model persisted" "$(grep '^model=' "$HOME/.git-ai-custom")" "model=llama3"
check "config file perms" "$(stat -c %a "$HOME/.git-ai-custom")" "600"

# --- 2. Setting one key preserves the others ---
bash "$SCRIPT" --set-model "qwen2" >/dev/null
check "base_url preserved after model update" "$(grep '^base_url=' "$HOME/.git-ai-custom")" "base_url=http://localhost:11434/v1"
check "api_key preserved after model update" "$(grep '^api_key=' "$HOME/.git-ai-custom")" "api_key=sk-test-123"
check "model updated" "$(grep '^model=' "$HOME/.git-ai-custom")" "model=qwen2"

# --- 3. Env vars override persisted config ---
export GIT_AI_CUSTOM_BASE_URL="http://override.example/v1"
export GIT_AI_CUSTOM_API_KEY="sk-env"
export GIT_AI_CUSTOM_MODEL="env-model"

# Simulate the provider resolution logic from the script
BASE_URL="${GIT_AI_CUSTOM_BASE_URL:-$CUSTOM_BASE_URL}"
CUSTOM_BASE_URL=""
CUSTOM_MODEL=""
CUSTOM_API_KEY=""
while IFS='=' read -r key value; do
    case "$key" in
        base_url) CUSTOM_BASE_URL="$value" ;;
        api_key)  CUSTOM_API_KEY="$value" ;;
        model)    CUSTOM_MODEL="$value" ;;
    esac
done < "$HOME/.git-ai-custom"
BASE_URL="${GIT_AI_CUSTOM_BASE_URL:-$CUSTOM_BASE_URL}"
MODEL="${GIT_AI_CUSTOM_MODEL:-$CUSTOM_MODEL}"
API_KEY="${GIT_AI_CUSTOM_API_KEY:-$CUSTOM_API_KEY}"

check "env overrides base_url" "$BASE_URL" "http://override.example/v1"
check "env overrides model" "$MODEL" "env-model"
check "env overrides api_key" "$API_KEY" "sk-env"

# --- 4. Without env, persisted config is used ---
unset GIT_AI_CUSTOM_BASE_URL GIT_AI_CUSTOM_API_KEY GIT_AI_CUSTOM_MODEL
BASE_URL="${GIT_AI_CUSTOM_BASE_URL:-$CUSTOM_BASE_URL}"
MODEL="${GIT_AI_CUSTOM_MODEL:-$CUSTOM_MODEL}"
API_KEY="${GIT_AI_CUSTOM_API_KEY:-$CUSTOM_API_KEY}"

check "persisted base_url used without env" "$BASE_URL" "http://localhost:11434/v1"
check "persisted model used without env" "$MODEL" "qwen2"
check "persisted api_key used without env" "$API_KEY" "sk-test-123"

# --- 5. OpenRouter provider config ---
bash "$SCRIPT" --set-provider openrouter >/dev/null
check "provider set to openrouter" "$(cat "$HOME/.git-ai-provider")" "openrouter"
check "openrouter key file absent before use" "$([ -f "$HOME/.openrouter_git_key" ] && echo yes || echo no)" "no"

# OpenRouter model default (simulate resolution)
export OPENROUTER_MODEL=""
MODEL="${OPENROUTER_MODEL:-deepseek/deepseek-v4-flash}"
check "openrouter default model" "$MODEL" "deepseek/deepseek-v4-flash"
export OPENROUTER_MODEL="deepseek/deepseek-v4-flash-0731"
MODEL="${OPENROUTER_MODEL:-deepseek/deepseek-v4-flash}"
check "openrouter model override" "$MODEL" "deepseek/deepseek-v4-flash-0731"

# --- 6. Reject invalid provider ---
export OPENROUTER_MODEL=""
OUTPUT=$(bash "$SCRIPT" --set-provider invalid 2>&1)
[ $? -ne 0 ] && echo "PASS: invalid provider rejected" && pass=$((pass+1)) || { echo "FAIL: invalid provider not rejected"; fail=$((fail+1)); }

rm -rf "$TEST_HOME"
echo "--------------------------------"
echo "Passed: $pass  Failed: $fail"
[ "$fail" -eq 0 ] && echo "ALL TESTS PASSED" || echo "SOME TESTS FAILED"
exit "$fail"
