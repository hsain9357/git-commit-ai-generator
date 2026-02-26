# Git AI Commit Generator

An AI-powered shell script that generates professional, structured git commit messages based on your staged changes using the latest Gemini models.

## Features

- **Automated Summaries**: Generates concise headers and detailed bullet points.
- **Conventional Commits**: Automatically detects and applies types like `feat`, `fix`, `refactor`, `chore`, etc.
- **Smart Context**: Analyzes `git diff --cached` to understand exactly what you changed.
- **Secure Key Storage**: Saves your Gemini API key locally in `~/.gemini_git_key`.

## Prerequisites

- `git`
- `curl`
- `jq` (for JSON parsing)
- A [Gemini API Key](https://aistudio.google.com/app/apikey)

## Installation

1. **Clone or download** this repository.
2. **Run the installation script**:
   ```bash
   chmod +x install.sh
   ./install.sh
   ```
   *This installs the command as `git-ai` in your `/usr/local/bin`.*

## Uninstallation

To remove the tool and optionally delete your API key:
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

3. **Review and Confirm**: The script will show you the proposed message. Type `y` to commit with that message or `n` to abort.

## Example Output

```text
feat(auth): implement jwt token refresh logic

- Added `RefreshToken` model to the database schema.
- Created `refresh` endpoint in `AuthController` to handle token rotation.
- Updated frontend `apiClient` to automatically retry requests on 401 errors.
```

## Configuration

The API key is stored in `~/.gemini_git_key`. To change your key, simply edit or delete that file.
