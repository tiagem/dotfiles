<h1 align="center">🦧 dotfiles</h1>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-Apple%20silicon-110d1a?style=flat&logo=apple&logoColor=white" alt="macOS on Apple silicon" />
  <img src="https://img.shields.io/badge/shell-zsh-3fa266?style=flat&logo=gnubash&logoColor=white" alt="zsh" />
  <img src="https://img.shields.io/badge/Homebrew-Brewfile-d2943e?style=flat&logo=homebrew&logoColor=white" alt="Homebrew Brewfile" />
</p>

<h2 align="center">My Mac, one command away.</h2>

<p align="center">
  The apps, terminal, editor and themes I use every day, kept in one repo. Run one script on a new Mac and it installs everything and puts each config in place.
</p>

<h3 align="center"><a href="#get-started"><ins>Get started</ins></a> &nbsp;·&nbsp; <a href="#set-up-with-an-agent"><ins>Set up with an agent</ins></a> &nbsp;·&nbsp; <a href="#whats-inside"><ins>What's inside</ins></a></h3>

<p align="center">
  <img src="docs/screenshots/hero.png" alt="Two Ghostty windows in the tiage dark and light themes, one running install.zsh and the other checking the Brewfile" width="960" />
</p>

## What's inside

<table>
<tr>
<td width="45%" valign="middle">

### Every app in one Brewfile

The Homebrew bundle installs the apps I use today, with T3 Code, Zed and Ardia at the center, along with the command-line tools, fonts and taps they need.

</td>
<td width="55%" align="center">
  <img src="docs/screenshots/brewfile.png" alt="The Brewfile grouped into code, browsing, Mac, chat and font apps, with T3 Code, Zed and Ardia highlighted, and the list of command-line tools" width="440" />
</td>
</tr>
<tr>
<td width="45%" valign="middle">

### A terminal that matches the system

Ghostty with Fira Code Nerd Font, ligatures and blur, plus a two-line Starship prompt. The tiage themes switch between light and dark with macOS, and btop uses the same colors.

</td>
<td width="55%" align="center">
  <img src="docs/screenshots/palettes.png" alt="The 16 colors of the tiage-dark and tiage-light terminal palettes" width="440" />
</td>
</tr>
<tr>
<td width="45%" valign="middle">

### T3 Code, set up the way I like it

Themes, keybindings and app preferences for T3 Code. Preferences are merged into T3's own settings file, so the app keeps its per-machine state.

</td>
<td width="55%" align="center">
  <img src="docs/screenshots/t3-themes.png" alt="Seven T3 Code themes, with Nyx Plus marked active" width="440" />
</td>
</tr>
</table>

**Also in the box:** macOS settings (appearance, keyboard, trackpad, sound, Dock, hot corners, Finder and menu bar) applied with `defaults write`, Zed settings, zsh with autosuggestions, syntax highlighting, fzf-tab, zoxide and a lazy-loaded nvm, a `ddev` wrapper that starts OrbStack on demand, Rectangle and Tinycast settings, and Claude Code environment keys.

## Get started

```bash
git clone https://github.com/tiagem/dotfiles.git
cd dotfiles
zsh ./install.zsh
```

This installs Homebrew if it is missing, installs everything in the `Brewfile`, copies each config into place, and applies the macOS settings from `scripts/macos.zsh`.

To copy the configs again without running Homebrew:

```bash
zsh ./scripts/link.zsh
```

Configs are **copied**, not symlinked. Edit them in this repo, then run `link.zsh` again. Before a file is replaced, the old one is moved to `*.bak.<timestamp>`. Files that are already identical are left alone.

## Set up with an agent

Don't want to run the scripts yourself? Paste this into Claude Code, T3 Code, Codex or any coding agent on the new Mac:

> Set up this Mac from https://github.com/tiagem/dotfiles. Follow the instructions in its AGENTS.md.

The agent asks which parts you want (apps, app configs, macOS settings), runs them, and walks you through the steps macOS doesn't let a script do, such as sign-ins, permissions and login items. It never touches your passwords and asks before anything that needs `sudo`. The full instructions are in [AGENTS.md](AGENTS.md).

<details>
<summary><b>Where each config goes</b></summary>

<br />

| Repo path | Destination |
| --- | --- |
| `apps/ghostty/` | `~/.config/ghostty` |
| `apps/zsh/.zshrc` | `~/.zshrc` |
| `apps/zsh/*.zsh` | `~/.config/zsh/*.zsh` |
| `apps/starship/starship.toml` | `~/.config/zsh/starship.toml` |
| `apps/zed/settings.json` | `~/.config/zed/settings.json` |
| `apps/t3/themes/*.json` | `~/.config/t3/themes/*.json` |
| `apps/t3/keybindings.json` | `~/.t3/userdata/keybindings.json` |
| `apps/t3/client-settings.json` | merged into `~/.t3/userdata/client-settings.json` |
| `apps/rectangle/RectangleConfig.json` | `~/Library/Application Support/Rectangle/RectangleConfig.json` |
| `apps/tinycast/settings.json` | `~/.config/tinycast/settings.json` |
| `apps/btop/themes/*.theme` | `~/.config/btop/themes/*.theme` |
| `apps/claude/settings-env.json` | merged into `~/.claude/settings.json` and `~/.claude_personal/settings.json` |

Rectangle needs a real file, not a symlink: on launch it imports `RectangleConfig.json` into its settings and then renames the file.

</details>

<details>
<summary><b>Keeping it up to date</b></summary>

<br />

- **Brewfile:** run `brew bundle dump --force --file=apps/Brewfile` and review the diff before you commit.
- **macOS settings:** read a value with `defaults read <domain> <key>` and update `scripts/macos.zsh`.
- **Configs:** copy a changed config from its destination back into `apps/`, using the table above.
- **README images:** run `python3 docs/generate-images.py` after changing a theme or the Brewfile. It needs Google Chrome.
- **Ardia** runs on its defaults, so only the app is in the Brewfile. If `~/.config/ardia/config.json` is ever created, add it here.

</details>
