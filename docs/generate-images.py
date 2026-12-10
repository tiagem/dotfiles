"""Generate the README images in docs/screenshots from the repo's real configs.

Usage: python3 docs/generate-images.py

Builds one HTML page per image from the Ghostty themes, the T3 themes and the
Brewfile, then renders each page to a 2x PNG with headless Google Chrome.
"""
import json
import pathlib
import re
import subprocess
import sys
import tempfile

repo = pathlib.Path(__file__).resolve().parent.parent
out = repo / "docs/screenshots"
out.mkdir(parents=True, exist_ok=True)
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

MONO = "'FiraCode Nerd Font Mono', 'Fira Code', ui-monospace, monospace"
SANS = "-apple-system, 'SF Pro Text', 'Helvetica Neue', sans-serif"


def ghostty_theme(name):
    t = {"palette": {}}
    for line in (repo / "apps/ghostty/themes" / name).read_text().splitlines():
        k, _, v = (p.strip() for p in line.partition("="))
        if k == "palette":
            i, _, c = v.partition("=")
            t["palette"][int(i)] = c
        elif k:
            t[k] = v
    return t


dark = ghostty_theme("tiage-dark")
light = ghostty_theme("tiage-light")

BASE_CSS = f"""
* {{ box-sizing: border-box; margin: 0; padding: 0; }}
html, body {{ width: 100%; height: 100%; }}
body {{ font-family: {SANS}; -webkit-font-smoothing: antialiased; overflow: hidden; }}
.mono {{ font-family: {MONO}; font-feature-settings: "liga", "dlig"; }}
"""

pages = {}


# --- hero: two Ghostty windows in tiage-dark and tiage-light ---------------
def term(theme, lines, title, cls):
    p = theme["palette"]
    bg = theme["background"]
    rows = "\n".join(f"<div>{line}</div>" for line in lines)
    return f"""
<div class="win {cls}" style="--bg:{bg}; color:{theme['foreground']}">
  <div class="bar"><span style="background:#FF5F57"></span><span style="background:#FEBC2E"></span><span style="background:#28C840"></span>
    <em style="color:{p[8]}">{title}</em></div>
  <div class="body mono">{rows}</div>
</div>"""


def hero():
    d, l = dark["palette"], light["palette"]

    def c(color, text, bold=False):
        w = "font-weight:600;" if bold else ""
        return f'<span style="color:{color};{w}">{text}</span>'

    def prompt(p, branch="main", extra=""):
        return (c(p[4], "~/www/tiage/dotfiles") + " on " + c(p[3], f" {branch}") + extra)

    dot = lambda p: c(p[8], "(.dotfiles)")
    dark_lines = [
        prompt(d),
        c(d[2], "$", True) + " zsh install.zsh",
        f"{dot(d)} Making all scripts executable...",
        f"{dot(d)} Running homebrew script...",
        f"{dot(d)} Running brew bundle...",
        f"{dot(d)} Setup complete!",
        f"{dot(d)} Copying configs...",
        f"{dot(d)} {c(d[2], 'ok:')} ~/.config/ghostty",
        f"{dot(d)} {c(d[4], 'copied:')} apps/zed/settings.json",
        f"{dot(d)} {c(d[4], 'copied:')} apps/t3/themes/nyx-plus.json",
        f"{dot(d)} {c(d[5], 'merged:')} apps/t3/client-settings.json",
        f"{dot(d)} Copying complete!",
        c(d[8], "took ") + c(d[8], "1m12s", True),
        "&nbsp;",
        prompt(d),
        c(d[2], "$", True) + ' <span class="caret" style="background:' + dark["cursor-color"] + '"></span>',
    ]
    light_lines = [
        prompt(l),
        c(l[2], "$", True) + " brew bundle check",
        "The Brewfile's dependencies are",
        "satisfied.",
        "&nbsp;",
        prompt(l),
        c(l[2], "$", True) + " zed .",
    ]
    html = f"""<title>hero</title><style>{BASE_CSS}
body {{ background: radial-gradient(120% 90% at 85% 0%, #3a2f5e 0%, transparent 55%),
         radial-gradient(90% 80% at 0% 100%, #1f3b4a 0%, transparent 60%), #0b0b10; position: relative; }}
.win {{ position: absolute; border-radius: 12px; overflow: hidden;
  background: color-mix(in srgb, var(--bg) 86%, transparent); backdrop-filter: blur(24px);
  box-shadow: 0 30px 80px rgba(0,0,0,.55), 0 0 0 1px rgba(255,255,255,.08) inset; }}
.bar {{ height: 34px; display: flex; align-items: center; gap: 8px; padding: 0 14px; position: relative; }}
.bar span {{ width: 12px; height: 12px; border-radius: 50%; }}
.bar em {{ position: absolute; left: 0; right: 0; text-align: center; font-style: normal; font-size: 12.5px; pointer-events: none; }}
.body {{ padding: 8px 18px 18px; font-size: 13.5px; line-height: 1.62; }}
.body div {{ white-space: pre; }}
.back .body {{ font-size: 12.5px; }}
.front {{ left: 40px; top: 48px; width: 548px; height: 444px; z-index: 2; }}
.back {{ right: 36px; top: 48px; width: 336px; height: 212px; z-index: 1; }}
.caret {{ display: inline-block; width: 2px; height: 1.1em; vertical-align: -0.2em; }}
.tag {{ position: absolute; right: 56px; bottom: 58px; text-align: right; color: #f0f0f0; z-index: 3; }}
.tag b {{ display: block; font-size: 34px; letter-spacing: -0.02em; font-weight: 700; }}
.tag span {{ display: block; margin-top: 6px; font-size: 15px; color: #b9b6c9; line-height: 1.5; }}
</style>
{term(dark, dark_lines, "dotfiles — zsh", "front")}
{term(light, light_lines, "dotfiles — zsh", "back")}
<div class="tag"><b>🦧 dotfiles</b><span>Ghostty · Zed · T3 Code · Ardia<br>one <code class="mono">zsh install.zsh</code> away</span></div>
"""
    pages["hero"] = (html, 960, 540)


# --- tiage palettes ---------------------------------------------------------
NAMES = ["black", "red", "green", "yellow", "blue", "magenta", "cyan", "white"]


def palettes():
    def panel(theme, name, is_dark):
        p = theme["palette"]
        sw = ""
        for row in (range(0, 8), range(8, 16)):
            sw += '<div class="row">'
            for i in row:
                sw += (f'<div class="sw"><i style="background:{p[i]}"></i>'
                       f'<small class="mono">{p[i].lower()}</small></div>')
            sw += "</div>"
        sub = "#8a8a8a" if is_dark else "#6a6a6a"
        return f"""<div class="panel" style="background:{theme['background']};color:{theme['foreground']}">
  <h2>{name}</h2><p style="color:{sub}">{'Dark' if is_dark else 'Light'} · bg {theme['background'].lower()} · fg {theme['foreground'].lower()}</p>
  {sw}</div>"""

    html = f"""<title>palettes</title><style>{BASE_CSS}
body {{ background: #0b0b10; display: grid; grid-template-columns: 1fr 1fr; gap: 16px; padding: 16px; }}
.panel {{ border-radius: 14px; padding: 24px 22px; box-shadow: 0 0 0 1px rgba(127,127,127,.18) inset; }}
h2 {{ font-size: 20px; font-weight: 700; letter-spacing: -0.01em; }}
p {{ font-size: 12.5px; margin: 4px 0 18px; }}
.row {{ display: grid; grid-template-columns: repeat(8, 1fr); gap: 8px; margin-bottom: 10px; }}
.sw i {{ display: block; height: 38px; border-radius: 8px; box-shadow: 0 0 0 1px rgba(127,127,127,.25) inset; }}
.sw small {{ display: block; font-size: 9.5px; margin-top: 5px; opacity: .75; text-align: center; }}
</style>
{panel(dark, "tiage-dark", True)}
{panel(light, "tiage-light", False)}
"""
    pages["palettes"] = (html, 960, 252)


# --- T3 themes ---------------------------------------------------------------
def t3_themes():
    active = "nyx-plus"
    cards = ""
    files = sorted((repo / "apps/t3/themes").glob("*.json"))
    for f in files:
        t = json.loads(f.read_text())
        col = t.get("colors", {})
        canvas = col.get("canvas", "#111")
        sidebar = col.get("sidebar", col.get("chrome", canvas))
        border = col.get("border", col.get("toolbarBorder", "#2a2a2a"))
        fg = col.get("foreground", col.get("toolbarForeground", "#eee"))
        accent = col.get("accent", col.get("primary", col.get("ring", fg)))
        badge = '<b class="badge">active</b>' if f.stem == active else ""
        cards += f"""<div class="card" style="--c:{canvas};--s:{sidebar};--b:{border};--f:{fg};--a:{accent}">
  <div class="shot"><div class="side"><i></i><i></i><i class="on"></i><i></i></div>
    <div class="main"><i class="l1"></i><i class="l2"></i><i class="l3"></i><div class="composer"><span></span></div></div></div>
  <div class="meta"><span>{t.get('name', f.stem)}</span>{badge}</div></div>"""
    html = f"""<title>t3</title><style>{BASE_CSS}
body {{ background: radial-gradient(100% 100% at 50% 0%, #1d1838 0%, #0b0b10 70%); padding: 22px; }}
h2 {{ color: #f0f0f0; font-size: 15px; font-weight: 600; margin: 0 0 14px 2px; }}
h2 span {{ color: #8b86a3; font-weight: 400; }}
.grid {{ display: grid; grid-template-columns: repeat(4, 1fr); gap: 14px; }}
.card {{ border-radius: 12px; overflow: hidden; background: #15151b; box-shadow: 0 0 0 1px rgba(255,255,255,.08) inset; }}
.shot {{ height: 120px; display: flex; background: var(--c); border-bottom: 1px solid var(--b); }}
.side {{ width: 32%; background: var(--s); border-right: 1px solid var(--b); padding: 12px 8px; }}
.side i {{ display: block; height: 7px; border-radius: 4px; background: var(--f); opacity: .22; margin-bottom: 9px; }}
.side i.on {{ background: var(--a); opacity: .9; }}
.main {{ flex: 1; padding: 14px 12px; position: relative; }}
.main i {{ display: block; height: 6px; border-radius: 3px; background: var(--f); opacity: .3; margin-bottom: 8px; }}
.l1 {{ width: 80%; }} .l2 {{ width: 62%; }} .l3 {{ width: 70%; }}
.composer {{ position: absolute; left: 12px; right: 12px; bottom: 12px; height: 24px; border-radius: 8px;
  border: 1px solid var(--b); display: flex; justify-content: flex-end; align-items: center; padding-right: 5px; }}
.composer span {{ width: 14px; height: 14px; border-radius: 50%; background: var(--a); }}
.meta {{ display: flex; align-items: center; justify-content: space-between; padding: 10px 12px; color: #e8e8ee; font-size: 13px; font-weight: 500; }}
.badge {{ font-size: 10.5px; font-weight: 600; color: #06061a; background: #8a7fe8; padding: 2px 7px; border-radius: 99px; }}
</style>
<h2>T3 Code themes <span>· apps/t3/themes → ~/.config/t3/themes</span></h2>
<div class="grid">{cards}</div>
"""
    rows = (len(files) + 3) // 4
    pages["t3-themes"] = (html, 960, 32 + 32 + rows * 156 + (rows - 1) * 14 + 6)


# --- Brewfile ----------------------------------------------------------------
GROUPS = {
    "Code": ["t3-code", "zed", "ghostty", "claude-code", "claude", "orbstack", "figma"],
    "Browse": ["ardia", "firefox", "google-chrome"],
    "Mac": ["rectangle", "tinycast", "boring-notch", "monitorcontrol", "vorssaint", "equinox", "homebrew-app", "bitwarden"],
    "Talk & listen": ["discord", "whatsapp", "microsoft-teams", "zoom", "spotify"],
    "Fonts": ["font-fira-code-nerd-font", "font-hack-nerd-font"],
}
LABELS = {
    "t3-code": "T3 Code", "zed": "Zed", "ghostty": "Ghostty", "claude-code": "Claude Code", "claude": "Claude",
    "orbstack": "OrbStack", "figma": "Figma", "ardia": "Ardia", "firefox": "Firefox", "google-chrome": "Chrome",
    "rectangle": "Rectangle", "tinycast": "Tinycast", "boring-notch": "Boring Notch", "monitorcontrol": "MonitorControl",
    "vorssaint": "Vorssaint", "equinox": "Equinox", "homebrew-app": "Homebrew", "bitwarden": "Bitwarden",
    "discord": "Discord", "whatsapp": "WhatsApp", "microsoft-teams": "Teams", "zoom": "Zoom", "spotify": "Spotify",
    "font-fira-code-nerd-font": "Fira Code Nerd Font", "font-hack-nerd-font": "Hack Nerd Font",
}
STAR = {"t3-code", "zed", "ardia"}


def brewfile():
    text = (repo / "apps/Brewfile").read_text()
    casks = [m.split("/")[-1] for m in re.findall(r'^cask "([^"]+)"', text, re.M)]
    brews = [m.split("/")[-1] for m in re.findall(r'^brew "([^"]+)"', text, re.M)]
    grouped = {c for g in GROUPS.values() for c in g}
    missing = [c for c in casks if c not in grouped]
    stale = [c for c in grouped if c not in casks]
    if missing or stale:
        sys.exit(f"Brewfile groups out of date: missing={missing} stale={stale}")
    sections = ""
    for name, items in GROUPS.items():
        chips = "".join(
            f'<span class="chip{" star" if i in STAR else ""}">{LABELS[i]}</span>' for i in items)
        sections += f'<div class="grp"><h3>{name}</h3><div class="chips">{chips}</div></div>'
    cli = "".join(f'<span class="cli mono">{b}</span>' for b in brews)
    html = f"""<title>brewfile</title><style>{BASE_CSS}
body {{ background: radial-gradient(100% 120% at 100% 0%, #2a2140 0%, #0b0b10 60%); padding: 24px 26px; color: #ecebf3; }}
header {{ display: flex; align-items: baseline; justify-content: space-between; margin-bottom: 18px; }}
header b {{ font-size: 19px; letter-spacing: -0.01em; }}
header span {{ color: #8b86a3; font-size: 13px; }}
.grp {{ display: grid; grid-template-columns: 120px 1fr; align-items: start; gap: 12px; margin-bottom: 12px; }}
h3 {{ font-size: 12px; font-weight: 600; color: #8b86a3; text-transform: uppercase; letter-spacing: .06em; padding-top: 7px; }}
.chips {{ display: flex; flex-wrap: wrap; gap: 8px; }}
.chip {{ font-size: 13.5px; padding: 6px 12px; border-radius: 99px; background: rgba(255,255,255,.06);
  box-shadow: 0 0 0 1px rgba(255,255,255,.09) inset; }}
.chip.star {{ background: rgba(138,127,232,.2); box-shadow: 0 0 0 1px rgba(138,127,232,.55) inset; color: #fff; }}
hr {{ border: 0; border-top: 1px solid rgba(255,255,255,.08); margin: 16px 0 14px; }}
.clis {{ display: flex; flex-wrap: wrap; gap: 6px 7px; }}
.cli {{ font-size: 11.5px; color: #b9b6c9; padding: 3px 8px; border-radius: 6px; background: rgba(255,255,255,.04); }}
</style>
<header><b>apps/Brewfile</b><span>{len(casks)} apps · {len(brews)} command-line tools</span></header>
{sections}
<hr>
<div class="grp"><h3>CLI</h3><div class="clis">{cli}</div></div>
"""
    pages["brewfile"] = (html, 960, 378)


hero()
palettes()
t3_themes()
brewfile()

with tempfile.TemporaryDirectory() as tmp:
    for name, (html, w, h) in pages.items():
        page = pathlib.Path(tmp) / f"{name}.html"
        page.write_text(html)
        subprocess.run(
            [CHROME, "--headless=new", "--disable-gpu", "--hide-scrollbars",
             "--force-device-scale-factor=2", f"--window-size={w},{h}",
             f"--screenshot={out / f'{name}.png'}", page.as_uri()],
            check=True, capture_output=True)
        print(f"docs/screenshots/{name}.png")
