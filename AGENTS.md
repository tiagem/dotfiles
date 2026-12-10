# Set up a Mac from these dotfiles

Instructions for a coding agent (Claude Code, T3 Code, Codex, Cursor and others) that a user asked to set up their Mac from this repo. Follow the steps in order. The person you are working for is called "the user" below.

## Rules

- **Ask before you start.** These are one person's settings. Before you change anything, ask the user which parts they want, using the list in step 1. "Everything" is a valid answer.
- **Never handle credentials.** Apple ID, iCloud, Bitwarden, GitHub and GitLab sign-ins are for the user to do. Tell them when it is time, and wait.
- **Ask before `sudo`.** Only the energy settings in step 5 need it. Show the commands and let the user run them or approve them.
- **Do not edit the repo** while you install. If something fails, report it with the command's output instead of changing the scripts to make it pass.
- **Back up first.** `scripts/link.zsh` moves any existing file to `*.bak.<timestamp>` before it copies. Do not delete those backups.
- Apple silicon only: the scripts assume Homebrew in `/opt/homebrew`.

## 1. Ask what to install

Offer these parts and let the user pick any of them:

| Part | What it does | Command |
| --- | --- | --- |
| Apps and tools | Installs Homebrew if missing, then every app, CLI tool and font in `apps/Brewfile` | `zsh ./scripts/homebrew.zsh` |
| App configs | Copies zsh, Starship, Ghostty, Zed, T3 Code, Rectangle, Tinycast and btop configs into place | `zsh ./scripts/link.zsh` |
| macOS settings | Appearance, keyboard, trackpad, sound, Dock, hot corners, Finder, menu bar and screenshots | `zsh ./scripts/macos.zsh` |
| Manual steps | Settings macOS does not let a script change (step 5) | Guide the user |

If the user only wants some apps, open `apps/Brewfile` with them, and run `brew install` or `brew install --cask` for the ones they choose instead of the whole bundle.

`scripts/macos.zsh` sets the repo owner's choices, including a Portuguese keyboard layout, English with the Portugal region, and their Dock apps. Point this out to the user. If they want different values, copy the script to a scratch location, change it there, and run that copy.

## 2. Clone the repo

```sh
git clone https://github.com/tiagem/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

If Xcode Command Line Tools are missing, `git` will offer to install them. Wait for that to finish before you continue.

## 3. Run the chosen parts

Run them in this order, skipping the ones the user did not pick:

```sh
zsh ./scripts/homebrew.zsh   # long: give it up to 30 minutes
zsh ./scripts/link.zsh
zsh ./scripts/macos.zsh
```

`zsh ./install.zsh` runs all three in one go when the user wants everything.

`brew bundle` can stop to ask for the user's password, for casks that install system components. Tell the user when that happens.

## 4. Restart what was changed

- Open a new terminal window so the zsh config loads.
- `scripts/macos.zsh` restarts the Dock, Finder and the menu bar itself. Language, region, keyboard and trackpad changes need the user to log out and back in.
- Open Rectangle, Tinycast, Boring Notch, Vorssaint and Bitwarden once each, so macOS asks for their permissions.

## 5. Manual steps

Walk the user through these one at a time, and check each one off.

**Sign in**

- Apple ID and iCloud in System Settings.
- Bitwarden, then `gh auth login` and `glab auth login` in a terminal.

**Privacy & Security** (System Settings › Privacy & Security)

- Accessibility: Rectangle, Tinycast, Boring Notch, MonitorControl.
- Screen & System Audio Recording: Tinycast, and Ardia when the user uses `ardia computer`.
- Grant others as the apps ask for them.

**Login items** (System Settings › General › Login Items)

- Open at login: Rectangle, Vorssaint, Bitwarden, Tinycast, Boring Notch.

**Text replacements** (System Settings › Keyboard › Text Replacements)

- `fds` → `fim de semana`
- `omw` → `On my way!`

These sync through iCloud, so they may already be there after sign-in.

**Wallpaper**

- Set with Equinox (installed by the Brewfile). Pick any dynamic wallpaper.

**Energy** (needs `sudo`; ask first)

```sh
sudo pmset -b displaysleep 20 disksleep 10 sleep 1 powernap 1 lessbright 1
sudo pmset -c displaysleep 60 disksleep 10 sleep 1 powernap 1 womp 1 powermode 2
```

`powermode 2` is High Power on AC, which only some MacBook Pro models support. Skip it if `pmset` rejects it.

## 6. Check the result

Run these and report the output to the user:

```sh
brew bundle check --file=apps/Brewfile
zsh ./scripts/link.zsh        # every line should say "ok"
defaults read com.apple.dock autohide
```

Then give the user a short summary: what was installed, what was skipped, any errors, and which manual steps are still open.

## Updating this repo

When the user asks to update the repo from their Mac instead of the other way round:

- **Brewfile:** `brew bundle dump --force --file=apps/Brewfile`, then review the diff.
- **App configs:** copy each file from its destination back into `apps/`. The table in `README.md` lists where each one lives.
- **macOS settings:** read the current values with `defaults read <domain> <key>` and update `scripts/macos.zsh`.
- **README images:** `python3 docs/generate-images.py`.
- This repo is public. Never commit tokens, emails, device names or other personal data. Check `git diff` before every commit.
