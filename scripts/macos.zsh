#!/bin/zsh
#
# Apply my macOS System Settings with `defaults write`.
# Values were read from my Mac (macOS 27.2). Safe to run again: each write
# sets a value, nothing is toggled. Settings that macOS does not let a script
# change are listed in AGENTS.md under "Manual steps".

set -euo pipefail

echo "(.dotfiles) Applying macOS settings..."

# Quit System Settings so it does not overwrite what we write.
osascript -e 'tell application "System Settings" to quit' 2>/dev/null || true

# --- Appearance --------------------------------------------------------------
defaults write NSGlobalDomain AppleInterfaceStyleSwitchesAutomatically -bool true   # Auto light/dark
defaults write NSGlobalDomain AppleIconAppearanceTheme -string "RegularAutomatic"    # Icon style: default, auto
defaults write NSGlobalDomain AppleReduceDesktopTinting -bool true                    # No wallpaper tinting in windows
defaults write NSGlobalDomain AppleDisableTagBasedIconTinting -bool true
defaults write NSGlobalDomain NSGlassTintAmount -float 0
defaults write NSGlobalDomain AppleShowScrollBars -string "WhenScrolling"
defaults write NSGlobalDomain AppleWindowTabbingMode -string "always"                 # Prefer tabs when opening documents
defaults write NSGlobalDomain AppleMiniaturizeOnDoubleClick -bool false               # Double-click title bar zooms
defaults write NSGlobalDomain AppleMenuBarVisibleInFullscreen -bool true
defaults write NSGlobalDomain AppleSpacesSwitchOnActivate -bool true

# --- Language & region -------------------------------------------------------
defaults write NSGlobalDomain AppleLanguages -array "en-US" "pt-PT"
defaults write NSGlobalDomain AppleLocale -string "en_US@rg=ptzzzz"                   # English, Portugal region

# --- Keyboard ----------------------------------------------------------------
defaults write NSGlobalDomain KeyRepeat -float 5
defaults write NSGlobalDomain InitialKeyRepeat -float 30
defaults write NSGlobalDomain AppleKeyboardUIMode -int 0
defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain WebAutomaticSpellingCorrectionEnabled -bool false
defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool true
defaults write NSGlobalDomain shouldShowRSVPDataDetectors -bool false
defaults write com.apple.TextInputMenu visible -bool false                           # No input menu in the menu bar

# Input source: Portuguese keyboard layout only.
defaults write com.apple.HIToolbox AppleEnabledInputSources -array \
  '<dict><key>InputSourceKind</key><string>Keyboard Layout</string><key>KeyboardLayout ID</key><integer>10</integer><key>KeyboardLayout Name</key><string>Portuguese</string></dict>' \
  '<dict><key>Bundle ID</key><string>com.apple.CharacterPaletteIM</string><key>InputSourceKind</key><string>Non Keyboard Input Method</string></dict>' \
  '<dict><key>Bundle ID</key><string>com.apple.PressAndHold</string><key>InputSourceKind</key><string>Non Keyboard Input Method</string></dict>'

# --- Trackpad & mouse --------------------------------------------------------
for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
  defaults write $domain Clicking -bool true                                  # Tap to click
  defaults write $domain TrackpadRightClick -bool true                        # Two-finger secondary click
  defaults write $domain TrackpadCornerSecondaryClick -int 0
  defaults write $domain TrackpadThreeFingerDrag -bool true                   # Three-finger drag
  defaults write $domain Dragging -bool false
  defaults write $domain DragLock -bool false
  defaults write $domain TrackpadThreeFingerHorizSwipeGesture -int 0          # Three fingers are used for dragging,
  defaults write $domain TrackpadThreeFingerVertSwipeGesture -int 0           # so swipes move to four fingers
  defaults write $domain TrackpadThreeFingerTapGesture -int 0
  defaults write $domain TrackpadFourFingerHorizSwipeGesture -int 2           # Swipe between full-screen apps
  defaults write $domain TrackpadFourFingerVertSwipeGesture -int 2            # Mission Control / App Exposé
  defaults write $domain TrackpadFourFingerPinchGesture -int 2                # Launchpad
  defaults write $domain TrackpadFiveFingerPinchGesture -int 2
  defaults write $domain TrackpadTwoFingerDoubleTapGesture -int 1             # Smart zoom
  defaults write $domain TrackpadTwoFingerFromRightEdgeSwipeGesture -int 3    # Notification Center
  defaults write $domain TrackpadPinch -int 1
  defaults write $domain TrackpadRotate -int 1
  defaults write $domain TrackpadMomentumScroll -bool true
done
defaults write com.apple.AppleMultitouchTrackpad FirstClickThreshold -int 1     # Click: medium
defaults write com.apple.AppleMultitouchTrackpad SecondClickThreshold -int 1
defaults write com.apple.AppleMultitouchTrackpad ActuateDetents -int 1
defaults write com.apple.AppleMultitouchTrackpad ForceSuppressed -bool false    # Force click on
defaults write NSGlobalDomain com.apple.trackpad.forceClick -bool true
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
defaults write NSGlobalDomain com.apple.trackpad.scaling -float 2
defaults write NSGlobalDomain com.apple.mouse.scaling -float 2.5
defaults write NSGlobalDomain com.apple.swipescrolldirection -bool false         # Natural scrolling off
defaults write NSGlobalDomain AppleEnableMouseSwipeNavigateWithScrolls -bool true

defaults write com.apple.AppleMultitouchMouse MouseButtonMode -string "TwoButton"
defaults write com.apple.AppleMultitouchMouse MouseOneFingerDoubleTapGesture -int 1
defaults write com.apple.AppleMultitouchMouse MouseTwoFingerDoubleTapGesture -int 3
defaults write com.apple.AppleMultitouchMouse MouseTwoFingerHorizSwipeGesture -int 2

# --- Sound -------------------------------------------------------------------
defaults write NSGlobalDomain com.apple.sound.beep.sound -string "/System/Library/Sounds/Tink.aiff"
defaults write NSGlobalDomain com.apple.sound.beep.volume -float 0.7165313363075256
defaults write NSGlobalDomain com.apple.sound.beep.feedback -int 0              # No feedback when volume changes
defaults write NSGlobalDomain com.apple.sound.beep.flash -int 0

# --- Dock --------------------------------------------------------------------
defaults write com.apple.dock orientation -string "bottom"
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock tilesize -float 41
defaults write com.apple.dock magnification -bool true
defaults write com.apple.dock largesize -float 95
defaults write com.apple.dock launchanim -bool true
defaults write com.apple.dock show-process-indicators -bool false
defaults write com.apple.dock show-recents -bool false
defaults write com.apple.dock mru-spaces -bool false                            # Keep Spaces in order

# Hot corners (modifier 0 = none)
defaults write com.apple.dock wvous-tl-corner -int 13   # Top left: Lock Screen
defaults write com.apple.dock wvous-tr-corner -int 4    # Top right: Desktop
defaults write com.apple.dock wvous-bl-corner -int 2    # Bottom left: Mission Control
defaults write com.apple.dock wvous-br-corner -int 14   # Bottom right: Quick Note
for corner in tl tr bl br; do
  defaults write com.apple.dock wvous-$corner-modifier -int 0
done

# Dock apps, left to right. Apps that are not installed are skipped.
dock_apps=(
  "/System/Applications/Phone.app"
  "/System/Applications/Messages.app"
  "/Applications/WhatsApp.app"
  "/Applications/Spotify.app"
  "/Applications/T3 Code (Beta).app"
  "/Applications/Zed.app"
  "/Applications/Microsoft Teams.app"
  "/Applications/Ardia.app"
  "/Applications/Claude.app"
  "/Applications/Ghostty.app"
  "/Applications/Bitwarden.app"
  "/System/Applications/Mail.app"
  "/System/Applications/Notes.app"
  "/System/Applications/Home.app"
  "/System/Applications/Photos.app"
  "/System/Applications/Calendar.app"
)
defaults write com.apple.dock persistent-apps -array
for app in $dock_apps; do
  if [[ -d "$app" ]]; then
    defaults write com.apple.dock persistent-apps -array-add \
      "<dict><key>tile-data</key><dict><key>file-data</key><dict><key>_CFURLString</key><string>file://${app// /%20}/</string><key>_CFURLStringType</key><integer>15</integer></dict></dict></dict>"
  else
    echo "(.dotfiles) skip Dock app (not installed): $app"
  fi
done

# Downloads stack: sort by date added, show as folder, view as grid.
defaults write com.apple.dock persistent-others -array \
  "<dict><key>tile-type</key><string>directory-tile</string><key>tile-data</key><dict><key>arrangement</key><integer>2</integer><key>displayas</key><integer>0</integer><key>showas</key><integer>1</integer><key>file-data</key><dict><key>_CFURLString</key><string>file://$HOME/Downloads/</string><key>_CFURLStringType</key><integer>15</integer></dict></dict></dict>"

# --- Desktop & Stage Manager -------------------------------------------------
defaults write com.apple.WindowManager EnableTilingByEdgeDrag -bool false       # No window tiling: Rectangle does it
defaults write com.apple.WindowManager EnableTopTilingByEdgeDrag -bool false
defaults write com.apple.WindowManager EnableTilingOptionAccelerator -bool false
defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false
defaults write com.apple.WindowManager AppWindowGroupingBehavior -int 1
defaults write com.apple.WindowManager AutoHide -bool true
defaults write com.apple.WindowManager HideDesktop -bool true                   # Hide desktop items
defaults write com.apple.WindowManager StandardHideWidgets -bool true           # Hide widgets on desktop
defaults write com.apple.WindowManager StageManagerHideWidgets -bool true

# --- Finder ------------------------------------------------------------------
defaults write com.apple.finder FXPreferredViewStyle -string "clmv"            # Column view
defaults write com.apple.finder NewWindowTarget -string "PfHm"                 # New windows open Home
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool false
defaults write com.apple.finder ShowSidebar -bool false
defaults write com.apple.finder ShowRecentTags -bool false
defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false
defaults write com.apple.finder FXDefaultSearchScope -string "SCcf"            # Search the current folder
defaults write com.apple.finder FXPreferredGroupBy -string "Date Added"
defaults write com.apple.finder ShowHardDrivesOnDesktop -bool false
defaults write com.apple.finder ShowExternalHardDrivesOnDesktop -bool true
defaults write com.apple.finder ShowRemovableMediaOnDesktop -bool true
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write NSGlobalDomain com.apple.springing.enabled -bool true

# --- Menu bar & Control Center -----------------------------------------------
defaults write com.apple.controlcenter AutoHideMenuBarOption -int 3             # Never hide the menu bar
defaults write com.apple.menuextra.clock IsAnalog -bool false
defaults write com.apple.menuextra.clock ShowDate -int 0                        # Show date: when space allows
defaults write com.apple.menuextra.clock ShowDayOfWeek -bool true
defaults write com.apple.menuextra.clock ShowAMPM -bool true
defaults write com.apple.menuextra.clock ShowSeconds -bool true

# Menu bar items (18 = always show, 2 = show when active, 8 = don't show).
defaults -currentHost write com.apple.controlcenter Sound -int 18
defaults -currentHost write com.apple.controlcenter Bluetooth -int 2
defaults -currentHost write com.apple.controlcenter FocusModes -int 2
defaults -currentHost write com.apple.controlcenter Weather -int 2
defaults -currentHost write com.apple.controlcenter Display -int 8
defaults -currentHost write com.apple.controlcenter NowPlaying -int 8
defaults -currentHost write com.apple.controlcenter ScreenMirroring -int 8
defaults -currentHost write com.apple.controlcenter Siri -int 8
defaults -currentHost write com.apple.controlcenter VoiceControl -int 8
defaults -currentHost write com.apple.controlcenter Battery -int 9
defaults -currentHost write com.apple.controlcenter BatteryShowPercentage -bool false
defaults -currentHost write com.apple.controlcenter KeyboardBrightness -int 9

# --- Screenshots -------------------------------------------------------------
defaults write com.apple.screencapture location -string "~/Downloads"
defaults write com.apple.screencapture target -string "file"
defaults write com.apple.screencapture showsClicks -bool true
defaults write com.apple.screencapture captureHDR -bool false

# --- Apply -------------------------------------------------------------------
for app in Dock Finder SystemUIServer ControlCenter cfprefsd; do
  killall "$app" >/dev/null 2>&1 || true
done

echo "(.dotfiles) macOS settings applied. Some changes need a log out to take effect."
