# Tiage's Dotfiles

Personal dotfiles and system configuration files.

## Overview

This repository contains the configuration files, installation scripts, and application settings necessary to provision and maintain a consistent development environment.

### Structure

- `apps/`
  - `Brewfile` - Homebrew bundle manifest for packages, casks, and fonts.
  - `zsh/` - Zsh configuration files (`.zshrc`, aliases, completions, exports, plugins, and a `ddev` wrapper that starts OrbStack on demand).
  - `starship/` - Starship prompt configuration (`starship.toml`).
  - Terminal & Editor Configs - `ghostty`, `zed` (settings and themes).
  - `t3/` - T3 Code themes, keybindings, and app preferences (merged into `client-settings.json`).
  - `tinycast/` - Tinycast launcher settings.
  - `claude/` - Claude Code `env` keys, merged into each profile's `settings.json`.
  - `btop/` - btop tiage light/dark themes (auto-picked from system appearance).
  - Tools - `rectangle` window manager configuration.
- `scripts/` - Individual script files (e.g., `homebrew.zsh` for setting up brew and running the bundle, `link.zsh` for copying configs into place).
- `install.zsh` - The main executable script to bootstrap the system.

## Installation

### 1. Bootstrap Setup
Run the main install script. This will make all scripts executable, run the Homebrew setup (installing brew if missing, updating, and installing packages from the `Brewfile`), and copy application configs to their runtime paths.

```bash
zsh ./install.zsh
```

### 2. Copy configs only

To (re)copy configs without running Homebrew:

```bash
zsh ./scripts/link.zsh
```

Existing files at a destination are moved to `*.bak.<timestamp>` before copying. Identical files/dirs are left alone. Old symlinks from previous installs are replaced with real copies.

| Repo path | Destination |
|-----------|-------------|
| `apps/ghostty/` | `~/.config/ghostty` |
| `apps/zsh/.zshrc` | `~/.zshrc` |
| `apps/zsh/*.zsh` | `~/.config/zsh/*.zsh` |
| `apps/starship/starship.toml` | `~/.config/zsh/starship.toml` |
| `apps/rectangle/RectangleConfig.json` | `~/Library/Application Support/Rectangle/RectangleConfig.json` |
| `apps/zed/settings.json` | `~/.config/zed/settings.json` |
| `apps/zed/themes/*.json` | `~/.config/zed/themes/*.json` |
| `apps/t3/themes/*.json` | `~/.config/t3/themes/*.json` |
| `apps/t3/keybindings.json` | `~/.t3/userdata/keybindings.json` |
| `apps/t3/client-settings.json` | merged into `~/.t3/userdata/client-settings.json` |
| `apps/tinycast/settings.json` | `~/.config/tinycast/settings.json` |
| `apps/btop/themes/*.theme` | `~/.config/btop/themes/*.theme` |
| `apps/claude/settings-env.json` | merged into `~/.claude/settings.json` and `~/.claude_personal/settings.json` |

Configs are **copied**, not symlinked. Edit files in this repo, then re-run `link.zsh` to push changes out. Rectangle also requires a real file: on launch it imports `RectangleConfig.json` into its defaults, then renames it.
