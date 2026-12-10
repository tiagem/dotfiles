#!/bin/zsh

set -euo pipefail

ROOT_DIR="${${0:A:h}:h}"
TIMESTAMP="$(date +%Y%m%d%H%M%S)"

# Copy repo config into place. Replaces existing symlinks (from older installs)
# with real files/dirs. Rectangle refuses symlinks; copying keeps one code path.
copy_path() {
  local src="$1"
  local dest="$2"

  if [[ ! -e "$src" && ! -L "$src" ]]; then
    echo "(.dotfiles) skip (missing source): $src"
    return 0
  fi

  mkdir -p "${dest:h}"

  if [[ -L "$dest" ]]; then
    local backup="${dest}.bak.${TIMESTAMP}"
    mv "$dest" "$backup"
    echo "(.dotfiles) backed up symlink: $dest -> $backup"
  elif [[ -f "$src" && -f "$dest" ]] && cmp -s "$src" "$dest"; then
    echo "(.dotfiles) ok: $dest"
    return 0
  elif [[ -d "$src" && -d "$dest" ]] && ! [[ -L "$dest" ]] && diff -rq "$src" "$dest" >/dev/null 2>&1; then
    echo "(.dotfiles) ok: $dest"
    return 0
  elif [[ -e "$dest" ]]; then
    local backup="${dest}.bak.${TIMESTAMP}"
    mv "$dest" "$backup"
    echo "(.dotfiles) backed up: $dest -> $backup"
  fi

  if [[ -d "$src" ]]; then
    cp -R "$src" "$dest"
  else
    cp "$src" "$dest"
  fi
  echo "(.dotfiles) copied: $src -> $dest"
}

# Merge repo keys into a JSON file without touching the keys the app owns.
merge_json() {
  local src="$1"
  local dest="$2"

  mkdir -p "${dest:h}"
  [[ -f "$dest" ]] || echo '{}' > "$dest"

  local merged
  merged="$(jq -s '.[0] * .[1]' "$dest" "$src")"
  if [[ "$merged" == "$(jq . "$dest")" ]]; then
    echo "(.dotfiles) ok: $dest"
    return 0
  fi

  cp "$dest" "${dest}.bak.${TIMESTAMP}"
  print -r -- "$merged" > "$dest"
  echo "(.dotfiles) merged: $src -> $dest"
}

echo "(.dotfiles) Copying configs from $ROOT_DIR..."

# Ghostty (directory: config + themes)
copy_path "$ROOT_DIR/apps/ghostty" "$HOME/.config/ghostty"

# Zsh
copy_path "$ROOT_DIR/apps/zsh/.zshrc" "$HOME/.zshrc"
for file in "$ROOT_DIR"/apps/zsh/*.zsh(N); do
  copy_path "$file" "$HOME/.config/zsh/${file:t}"
done

# Starship (matches STARSHIP_CONFIG in .zshrc)
copy_path "$ROOT_DIR/apps/starship/starship.toml" "$HOME/.config/zsh/starship.toml"

# Rectangle — imported on launch, then renamed; must be a real file
copy_path "$ROOT_DIR/apps/rectangle/RectangleConfig.json" "$HOME/Library/Application Support/Rectangle/RectangleConfig.json"

# Zed settings + themes
copy_path "$ROOT_DIR/apps/zed/settings.json" "$HOME/.config/zed/settings.json"
for file in "$ROOT_DIR"/apps/zed/themes/*.json(N); do
  copy_path "$file" "$HOME/.config/zed/themes/${file:t}"
done

# T3 Code themes and keybindings
for file in "$ROOT_DIR"/apps/t3/themes/*.json(N); do
  copy_path "$file" "$HOME/.config/t3/themes/${file:t}"
done
copy_path "$ROOT_DIR/apps/t3/keybindings.json" "$HOME/.t3/userdata/keybindings.json"

# T3 Code app preferences (T3 also writes machine state there, so merge instead of copy)
merge_json "$ROOT_DIR/apps/t3/client-settings.json" "$HOME/.t3/userdata/client-settings.json"

# Tinycast settings
copy_path "$ROOT_DIR/apps/tinycast/settings.json" "$HOME/.config/tinycast/settings.json"

# btop themes (wrapper in aliases.zsh picks light/dark from system)
for file in "$ROOT_DIR"/apps/btop/themes/*.theme(N); do
  copy_path "$file" "$HOME/.config/btop/themes/${file:t}"
done

# Claude Code env (the app owns the rest of settings.json, so merge instead of copy)
for dir in "$HOME/.claude" "$HOME/.claude_personal"; do
  merge_json "$ROOT_DIR/apps/claude/settings-env.json" "$dir/settings.json"
done

echo "(.dotfiles) Copying complete!"
