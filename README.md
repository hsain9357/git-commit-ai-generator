# Git AI Commit Generator

An AI-powered shell script that generates professional, structured git commit messages based on your staged changes. Supports Gemini and DeepSeek.

## Features

- **Automated Summaries**: Generates concise headers and detailed bullet points.
- **Conventional Commits**: Automatically detects and applies types like `feat`, `fix`, `refactor`, `chore`, etc.
- **Smart Context**: Analyzes `git diff --cached` to understand exactly what you changed.
- **Multiple AI Providers**: Supports Google Gemini and DeepSeek.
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
   ```

2. **Environment variable** (temporary, overrides config):
   ```bash
   export GIT_AI_PROVIDER=deepseek
   git-ai
   ```

Each provider stores its API key in a separate file (`~/.gemini_git_key`, `~/.deepseek_git_key`) and prompts you on first use.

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

To change an API key, simply edit or delete the corresponding file.
