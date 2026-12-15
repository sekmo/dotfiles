#!/bin/zsh
set -e

sudo -v

# Starts a command at login and again whenever it stops. The PATH starts with the mise shims, which
# work however mise was installed; a login shell would depend on each Mac's ~/.zprofile.
launch_agent() {
  local label=$1 command=$2 plist=~/Library/LaunchAgents/$1.plist
  mkdir -p ~/Library/LaunchAgents ~/Library/Logs
  cat > $plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>$label</string>
  <key>ProgramArguments</key><array><string>/bin/zsh</string><string>-fc</string><string>PATH=$HOME/.local/share/mise/shims:/usr/bin:/bin:/usr/sbin:/sbin; $command</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>StandardOutPath</key><string>$HOME/Library/Logs/$label.log</string>
  <key>StandardErrorPath</key><string>$HOME/Library/Logs/$label.log</string>
</dict>
</plist>
PLIST
  # bootout returns before the old process has stopped; starting again too early fails.
  launchctl bootout gui/$UID/$label 2>/dev/null || true
  while launchctl print gui/$UID/$label >/dev/null 2>&1; do sleep 0.5; done
  launchctl bootstrap gui/$UID $plist
}

# --- Homebrew ---
if [[ ! -x /opt/homebrew/bin/brew ]]; then
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
eval "$(/opt/homebrew/bin/brew shellenv)"
grep -qs 'brew shellenv' ~/.zprofile || echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> ~/.zprofile

# --- Oh My Zsh ---
clone_once() {
  [[ -d $2 ]] || git clone -q --depth 1 https://github.com/$1 $2
}
clone_once ohmyzsh/ohmyzsh ~/.oh-my-zsh
clone_once zsh-users/zsh-autosuggestions ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
clone_once zsh-users/zsh-syntax-highlighting ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting

# A .zshrc that already loads Oh My Zsh by itself is left alone.
if ! grep -qs 'oh-my-zsh.sh' ~/.zshrc; then
  if [[ ${0:t} == macos.sh && -f ${0:A:h}/shell.zsh ]]; then
    cp ${0:A:h}/shell.zsh ~/.shell.zsh
  else
    curl -fsSL https://raw.githubusercontent.com/sekmo/dotfiles/main/shell.zsh -o ~/.shell.zsh
  fi
  grep -qs '.shell.zsh' ~/.zshrc || printf '%s\n' 'source ~/.shell.zsh' '[[ -f ~/.zshrc.local ]] && source ~/.zshrc.local' >> ~/.zshrc
fi

# --- mise, Ruby, Node ---
brew install mise libyaml  # Ruby needs libyaml
grep -qs 'mise activate' ~/.zshrc || echo 'eval "$(mise activate zsh)"' >> ~/.zshrc
# Programs started without anyone typing (for example a bot) do not read .zshrc. Shims in .zprofile
# let them find Node and Ruby in a login shell.
grep -qs 'mise activate zsh --shims' ~/.zprofile || echo 'eval "$(mise activate zsh --shims)"' >> ~/.zprofile
# Exact versions, so that every Mac gets the same. Change them here to upgrade.
mise use --global ruby@4.0.10 node@26.14.0
# pen.dev's command line tool, `pen`: edits .pen design files without the app, also unattended.
mise use --global npm:@pen.dev/cli@0.3.23
# PHP 8.2 from prebuilt static binaries (seconds, no compiling), with a Composer for each PHP version. The
# source build failed to link on a Mac with several ICU versions. Pinned to a release tag of the plugin.
# PHP 8.2 gets security fixes only until the end of 2026.
mise plugins ls | grep -qx php || mise plugin install php https://github.com/verzly/mise-php#v0.10.4
mise config set -f ~/.config/mise/config.toml env._.php.prebuilt_static true
mise use --global php@8.2.36

# --- Databases: Postgres, Redis, MySQL ---
# For Rails apps, on every Mac, from mise rather than Homebrew so that versions are pinned here.
# launchd starts them at login and again if they stop; each listens on this Mac only.
# `services-stop` and `services-start` (shell.zsh) free their ports, for example for a Docker setup.
# Apps share these databases, so each dev-bot slot uses its own.
# BEGIN services
mise use --global postgres@18.7 redis@7.4.7 mysql@8.4.13.1
# Replaced by the mise versions; their data is kept. Homebrew keeps libpq while pgcli needs it.
for formula in redis mysql libpq; do brew uninstall $formula 2>/dev/null || true; done
for old in local.postgres local.redis; do  # labels used before 2026-12-10
  launchctl bootout gui/$UID/$old 2>/dev/null || true
  rm -f ~/Library/LaunchAgents/$old.plist
done

pgdata=~/.local/share/postgres/18
# A file that only a finished setup writes: an empty folder from a failed run is set up again.
if [[ ! -f $pgdata/PG_VERSION ]]; then
  rm -rf $pgdata && mkdir -p $pgdata
  # "trust": no password for users of this Mac, which is the only place Postgres listens.
  $(mise where postgres)/bin/initdb -D $pgdata -U $USER --auth=trust -E UTF8 >/dev/null
fi
# Many connections: Rails tests in several slots at once, each with several workers.
launch_agent local.services.postgres "exec postgres -D $pgdata -c listen_addresses=localhost -c max_connections=300"

mkdir -p ~/.local/share/redis
launch_agent local.services.redis "exec redis-server --bind 127.0.0.1 -::1 --dir $HOME/.local/share/redis"

mysqldata=~/.local/share/mysql/8.4
if [[ ! -f $mysqldata/mysql.ibd ]]; then
  rm -rf $mysqldata && mkdir -p ${mysqldata:h}
  # "insecure": a root user without a password, as on a fresh Homebrew install. Only this Mac can connect.
  $(mise where mysql)/bin/mysqld --initialize-insecure --datadir=$mysqldata 2>/dev/null
fi
# /tmp/mysql.sock is where Rails' MySQL drivers look by default on macOS.
launch_agent local.services.mysql "exec mysqld --datadir=$mysqldata --bind-address=127.0.0.1 --mysqlx=OFF --socket=/tmp/mysql.sock"
# END services

# --- Language ---
# CocoaPods fails with an encoding error without a UTF-8 locale.
grep -qs '^export LANG=' ~/.zprofile || echo 'export LANG=en_US.UTF-8' >> ~/.zprofile

# --- Logout check ---
# Settings that macOS reads only at login
login_settings() {
  local domain key
  for key in com.apple.trackpad.forceClick InitialKeyRepeat KeyRepeat AppleKeyboardUIMode \
    AppleShowAllExtensions AppleShowScrollBars; do
    echo "$key $(defaults read NSGlobalDomain $key 2>/dev/null)"
  done
  for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
    for key in ForceSuppressed ActuateDetents Clicking TrackpadThreeFingerTapGesture TrackpadThreeFingerDrag \
      TrackpadThreeFingerHorizSwipeGesture TrackpadThreeFingerVertSwipeGesture \
      TrackpadFourFingerHorizSwipeGesture TrackpadFourFingerVertSwipeGesture; do
      echo "$domain $key $(defaults read $domain $key 2>/dev/null)"
    done
  done
  echo "tapBehavior $(defaults -currentHost read NSGlobalDomain com.apple.mouse.tapBehavior 2>/dev/null)"
}
settings_before=$(login_settings)

# --- Backup ---
backup=~/macos-defaults-backup/$(date +%Y%m%d-%H%M%S)
mkdir -p $backup
for domain in NSGlobalDomain com.apple.AppleMultitouchTrackpad \
  com.apple.driver.AppleBluetoothMultitouch.trackpad com.apple.TextInputMenu \
  com.apple.finder com.apple.dock com.apple.screencapture com.googlecode.iterm2 \
  com.crowdcafe.windowmagnet com.caldis.Mos com.clipy-app.Clipy; do
  defaults export $domain $backup/$domain.plist
done
defaults -currentHost export NSGlobalDomain $backup/currentHost-NSGlobalDomain.plist
sudo systemsetup -gettimezone > $backup/timezone.txt

# --- Menu bar ---
# Hide the input menu icon
defaults write com.apple.TextInputMenu visible -bool false

# --- Trackpad ---
# Tap to click on the built-in trackpad
defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
# Tap to click on a Bluetooth Magic Trackpad
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
# Tap to click as the system-wide behavior for this Mac
defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
# Turn off "Force Click and haptic feedback", including look up on force click
defaults write NSGlobalDomain com.apple.trackpad.forceClick -bool false
for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
  defaults write $domain ForceSuppressed -bool true
  defaults write $domain ActuateDetents -int 0
done
# Turn off three-finger tap look up on the built-in trackpad
defaults write com.apple.AppleMultitouchTrackpad TrackpadThreeFingerTapGesture -int 0
# Turn off three-finger tap look up on a Bluetooth Magic Trackpad
defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadThreeFingerTapGesture -int 0
# Drag with three fingers, moving the three-finger swipes to four fingers
for domain in com.apple.AppleMultitouchTrackpad com.apple.driver.AppleBluetoothMultitouch.trackpad; do
  defaults write $domain TrackpadThreeFingerDrag -bool true
  defaults write $domain TrackpadThreeFingerHorizSwipeGesture -int 0
  defaults write $domain TrackpadThreeFingerVertSwipeGesture -int 0
  defaults write $domain TrackpadFourFingerHorizSwipeGesture -int 2
  defaults write $domain TrackpadFourFingerVertSwipeGesture -int 2
done

# --- Keyboard ---
defaults write NSGlobalDomain InitialKeyRepeat -int 14
defaults write NSGlobalDomain KeyRepeat -int 1
# Tab moves focus between all controls
defaults write NSGlobalDomain AppleKeyboardUIMode -int 2

# --- Finder and appearance ---
defaults write NSGlobalDomain AppleShowAllExtensions -bool true
defaults write NSGlobalDomain AppleShowScrollBars -string "WhenScrolling"
# Hide desktop icons
defaults write com.apple.finder CreateDesktop -bool false
chflags nohidden ~/Library
# Show the Finder status bar
defaults write com.apple.finder ShowStatusBar -bool true
# Hide tags in the Finder sidebar
defaults write com.apple.finder ShowRecentTags -bool false

# --- Screenshots ---
defaults write com.apple.screencapture type jpg
defaults write com.apple.screencapture disable-shadow -bool true

# --- Dock ---
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock autohide-delay -float 0
defaults write com.apple.dock autohide-time-modifier -float 0
# Hot corners: 2 = Mission Control, 3 = Application Windows
defaults write com.apple.dock wvous-bl-corner -int 2
defaults write com.apple.dock wvous-bl-modifier -int 0
defaults write com.apple.dock wvous-br-corner -int 3
defaults write com.apple.dock wvous-br-modifier -int 0

# --- Time zone ---
sudo systemsetup -settimezone Europe/Rome

# --- Power ---
# Never sleep while on the charger, with the lid open. Battery settings stay as they are.
sudo pmset -c sleep 0

# Remember the login session in which the settings changed, so later runs
# keep asking until you have logged in again.
session=$(ps -o pid=,lstart= -p $(pgrep -x -u $UID loginwindow))
logout_marker=~/.macos-setup-needs-logout
if [[ $(login_settings) != $settings_before ]]; then
  echo $session > $logout_marker
fi

# --- Apply ---
/System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
killall Finder Dock SystemUIServer TextInputMenuAgent 2>/dev/null || true

# --- Brewfile ---
# Needs an App Store sign-in
# Use the copy next to this script. When the script is run straight from GitHub, download it.
if [[ ${0:t} == macos.sh && -f ${0:A:h}/Brewfile ]]; then
  brewfile=${0:A:h}/Brewfile
else
  brewfile=$(mktemp)
  curl -fsSL https://raw.githubusercontent.com/sekmo/dotfiles/main/Brewfile -o $brewfile
fi
# One app that cannot be installed must not stop the rest of the setup.
failed_apps=false
if ! brew bundle --file $brewfile; then
  # Some download servers break HTTP/2 transfers, so try once more with HTTP/1.1.
  echo "Retrying the apps that failed..."
  curlrc=$(mktemp)
  echo '--http1.1' > $curlrc
  HOMEBREW_CURLRC=$curlrc brew bundle --file $brewfile || failed_apps=true
fi

# --- Xcode ---
xcode_missing=false
if [[ -d /Applications/Xcode.app ]]; then
  sudo xcode-select -s /Applications/Xcode.app
  sudo xcodebuild -license accept
  sudo xcodebuild -runFirstLaunch
  xcodebuild -downloadPlatform iOS  # the simulator
else
  xcode_missing=true
fi

# --- iTerm ---
# A running iTerm would overwrite the imported settings when it quits.
iterm_skipped=false
if pgrep -xq iTerm2; then
  iterm_skipped=true
else
  if [[ ${0:t} == macos.sh && -f ${0:A:h}/iterm2.plist ]]; then
    iterm_settings=${0:A:h}/iterm2.plist
  else
    iterm_settings=$(mktemp)
    curl -fsSL https://raw.githubusercontent.com/sekmo/dotfiles/main/iterm2.plist -o $iterm_settings
  fi
  defaults import com.googlecode.iterm2 $iterm_settings
fi

# --- Magnet ---
if [[ -d /Applications/Magnet.app ]]; then
  if [[ ${0:t} == macos.sh && -f ${0:A:h}/magnet.plist ]]; then
    magnet_settings=${0:A:h}/magnet.plist
  else
    magnet_settings=$(mktemp)
    curl -fsSL https://raw.githubusercontent.com/sekmo/dotfiles/main/magnet.plist -o $magnet_settings
  fi
  killall Magnet 2>/dev/null || true  # a running Magnet would overwrite the import
  defaults import com.crowdcafe.windowmagnet $magnet_settings
  open -a Magnet
fi

# --- Mos ---
if [[ -d /Applications/Mos.app ]]; then
  if [[ ${0:t} == macos.sh && -f ${0:A:h}/mos.plist ]]; then
    mos_settings=${0:A:h}/mos.plist
  else
    mos_settings=$(mktemp)
    curl -fsSL https://raw.githubusercontent.com/sekmo/dotfiles/main/mos.plist -o $mos_settings
  fi
  killall Mos 2>/dev/null || true  # a running Mos would overwrite the import
  defaults import com.caldis.Mos $mos_settings
  open -a Mos
fi

# --- Clipy ---
# Settings only. Snippets are not included: import them from the Clipy menu (see README.md).
if [[ -d /Applications/Clipy.app ]]; then
  if [[ ${0:t} == macos.sh && -f ${0:A:h}/clipy.plist ]]; then
    clipy_settings=${0:A:h}/clipy.plist
  else
    clipy_settings=$(mktemp)
    curl -fsSL https://raw.githubusercontent.com/sekmo/dotfiles/main/clipy.plist -o $clipy_settings
  fi
  killall Clipy 2>/dev/null || true  # a running Clipy would overwrite the import
  defaults import com.clipy-app.Clipy $clipy_settings
  open -a Clipy
fi

# --- Git ---
# A Mac that already has these git aliases is left alone.
if ! git config --global --includes alias.s >/dev/null; then
  for file in gitconfig gitignore_global; do
    target=~/.gitconfig.shared
    [[ $file == gitignore_global ]] && target=~/.gitignore
    [[ $file == gitignore_global && -f $target ]] && continue
    if [[ ${0:t} == macos.sh && -f ${0:A:h}/$file ]]; then
      cp ${0:A:h}/$file $target
    else
      curl -fsSL https://raw.githubusercontent.com/sekmo/dotfiles/main/$file -o $target
    fi
  done
  git config --global --add include.path '~/.gitconfig.shared'
fi

# --- Claude Code ---
if [[ ! -x ~/.local/bin/claude ]]; then
  curl -fsSL https://claude.ai/install.sh | bash
fi
grep -qs '.local/bin' ~/.zprofile || echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zprofile

echo "Done. Backup in $backup"
if $failed_apps; then
  echo "These apps or tools still need to be installed or upgraded:"
  brew bundle check --verbose --file $brewfile || true
  echo "Run the script again later to retry them."
fi
if $xcode_missing; then
  echo "Xcode is not installed, so its setup was skipped. Install it and run the script again."
fi
if $iterm_skipped; then
  echo "iTerm is open, so its settings were not imported. Quit it and run the script again from Terminal."
fi
cat <<'STEPS'

Some steps need you.

  1. Run 'gh auth login' to connect to GitHub.
  2. Run 'claude' and sign in.
  3. Run 'pen login' to sign in to pen.dev.
  4. Open Xcode, then Settings > Accounts. Add your Apple Account.
  5. Open Tailscale and sign in.
  6. Open System Settings > Privacy & Security > Accessibility. Turn on Magnet and Mos.
  7. Put your API keys and private shortcuts in ~/.zshrc.local.
  8. Copy your private keys to the Mac. Never put keys in the repository.

STEPS
if [[ -f $logout_marker && $(<$logout_marker) == $session ]]; then
  if read -q "?Log out now to apply everything? (y/n) "; then
    osascript -e 'tell application "System Events" to log out'
  fi
else
  rm -f $logout_marker
fi
