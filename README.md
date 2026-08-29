# Git AI Commit Generator

An AI-powered shell script that generates professional, structured git commit messages based on your staged changes. Supports Gemini, DeepSeek, and any OpenAI-compatible custom endpoint.

## Features

- **Automated Summaries**: Generates concise headers and detailed bullet points.
- **Conventional Commits**: Automatically detects and applies types like `feat`, `fix`, `refactor`, `chore`, etc.
- **Smart Context**: Analyzes `git diff --cached` to understand exactly what you changed.
- **Multiple AI Providers**: Supports Google Gemini, DeepSeek, and custom OpenAI-compatible endpoints.
- **Secure Key Storage**: Saves your API key locally with restricted permissions.

## Prerequisites

- `git`
- `curl`
- `jq` (for JSON parsing)
- `glow` (optional, but recommended — enables rendered markdown output in the terminal; falls back to plain text if absent)
- An API key for your chosen provider:
  - [Gemini API Key](https://aistudio.google.com/app/apikey)
  - [DeepSeek API Key](https://platform.deepseek.com/api_keys)

## Installation

1. **Clone or download** this repository.
2. **Run the installation script**:
   ```bash
   chmod +x install.sh
   ./install.sh
   ```
   *This installs the command as `git-ai` in your `/usr/local/bin`.*

## Provider Selection

Default provider is **Gemini**. Switch providers using one of these methods:

1. **Persistent switch** (saves to `~/.git-ai-provider`):
   ```bash
   git-ai --set-provider deepseek
   git-ai --set-provider gemini
   git-ai --set-provider custom
   git-ai --set-provider openrouter
   ```

2. **Environment variable** (temporary, overrides config):
   ```bash
   export GIT_AI_PROVIDER=deepseek
   git-ai
   ```

Each provider stores its API key in a separate file (`~/.gemini_git_key`, `~/.deepseek_git_key`, `~/.openrouter_git_key`) and prompts you on first use.

### OpenRouter Provider

The `openrouter` provider talks to OpenRouter's API. The default model is `deepseek/deepseek-v4-flash` (overridable via `OPENROUTER_MODEL`). Get a key at [openrouter.ai/keys](https://openrouter.ai/keys).

### Custom (OpenAI-compatible) Provider

The `custom` provider lets you point the tool at any OpenAI-compatible chat completions API (Ollama, LM Studio, OpenRouter, local servers, etc.). Configure the base URL, API key, and model:

```bash
# Set config values persistently (stored in ~/.git-ai-custom)
git-ai --set-provider custom
git-ai --set-base-url http://localhost:11434/v1
git-ai --set-api-key your-key
git-ai --set-model llama3

# Or override per-call with env vars (takes precedence over persisted config)
export GIT_AI_CUSTOM_BASE_URL=http://localhost:11434/v1
export GIT_AI_CUSTOM_API_KEY=your-key
export GIT_AI_CUSTOM_MODEL=llama3
git-ai
```

The base URL can include or omit the `/chat/completions` suffix; the script appends it as needed.

## Uninstallation

To remove the tool and optionally delete your API keys:
```bash
chmod +x uninstall.sh
./uninstall.sh
```

## Usage

1. **Stage your changes** as usual:
   ```bash
   git add .
   ```

2. **Run the generator**:
   ```bash
   git-ai
   ```

3. **Review and Confirm**: The script will show you the proposed message rendered as markdown (if `glow` is installed). Type `y` to commit with that message or `n` to abort.

## Example Output

```text
feat(auth): implement jwt token refresh logic

- Added `RefreshToken` model to the database schema.
- Created `refresh` endpoint in `AuthController` to handle token rotation.
- Updated frontend `apiClient` to automatically retry requests on 401 errors.
```

## Markdown Rendering

The AI's response is markdown, and by default it's rendered with color and formatting in the terminal. This requires [glow](https://github.com/charmbracelet/glow):

- **Arch**: `sudo pacman -S glow`
- **Debian/Ubuntu**: `sudo apt install glow`
- **macOS**: `brew install glow`
- **Any**: follow the GitHub README installation instructions

The `install.sh` script detects `glow` and offers to install it.

Control rendering via the `GIT_AI_RENDER` environment variable:

| Value     | Behavior                                   |
|-----------|--------------------------------------------|
| `auto`    | (default) use `glow` if available, else plain text |
| `1`       | force rendered markdown (errors if `glow` missing) |
| `0`       | force plain-text output                    |

Example:
```bash
GIT_AI_RENDER=plain git-ai
```

## Configuration

- **Provider**: Stored in `~/.git-ai-provider` (set via `git-ai --set-provider`).
- **Gemini API key**: Stored in `~/.gemini_git_key`.
- **DeepSeek API key**: Stored in `~/.deepseek_git_key`.
- **Gemini model**: Override with `GEMINI_MODEL` env var (default: `gemini-3-flash-preview`).
- **DeepSeek model**: Override with `DEEPSEEK_MODEL` env var (default: `deepseek-chat`).
- **OpenRouter API key**: Stored in `~/.openrouter_git_key`.
- **OpenRouter model**: Override with `OPENROUTER_MODEL` env var (default: `deepseek/deepseek-v4-flash`).
- **Custom provider**: Base URL, API key, and model stored in `~/.git-ai-custom`. Override with `GIT_AI_CUSTOM_BASE_URL`, `GIT_AI_CUSTOM_API_KEY`, `GIT_AI_CUSTOM_MODEL` env vars.

To change an API key, simply edit or delete the corresponding file.
