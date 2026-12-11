# https://github.com/Homebrew/homebrew-bundle

# `brew update-reset && brew update && brew bundle` installs everything here.

# Comments mark lines that are only for one kind of Mac:
# "Desktop" = a Mac you sit at. "Server" = a Mac that runs unattended. No mark = both.

# databases: Postgres, Redis and MySQL come from mise (macos.sh)
# brew 'imagemagick'
# brew 'yarn'
# brew 'pgcli'
brew 'awscli'
# brew 'sops' # tool for managing secrets

# core tools
brew 'mas' # macOS app store command line tools
brew 'gh' # GitHub CLI
# brew 'coreutils'
# brew 'curl'
# brew 'git'
# brew 'asdf' # Version manager for ruby, node, etc.
# asdf plugin add ruby
# asdf list all ruby to see all available versions
# then run asdf install ruby 3.1.4

brew 'jq'
brew 'bat'
# brew 'diffr'
brew 'diff-so-fancy' # used by git diff
brew 'htop'
brew 'tlrc' # the tldr command
# brew 'z' # Like `cd`, but way better. Teleport between disparate directories.
# brew 'zsh-autosuggestions'
# brew 'zsh-syntax-highlighting'
brew 'tree'
brew 'ripgrep'
brew 'fzf' # General-purpose fuzzyfinder. Used in command-line and Vim.
brew 'glow' # Beautiful CLI markdown renderer: .md files look good on the command line!
brew 'aichat'
brew 'pngquant' # used by compressimg
brew 'zopfli' # used by compressimg
brew 'ffmpeg' # convert and edit audio and video


# iOS development, also used by unattended builds on the server
brew 'cocoapods'
brew 'ideviceinstaller' # install apps on a connected iPhone
tap 'meta/fb', trusted: { formulae: ['idb-cli', 'idb-companion'] }
brew 'meta/fb/idb-companion' # drive the iOS simulator
brew 'meta/fb/idb-cli'

# Server: reach it from anywhere. Also install it on the Macs and phones that connect to it.
cask 'tailscale-app'


# kubernetes & docker
# cask 'docker'
cask 'orbstack'
# brew 'docker-compose'
# brew 'kubectx'
# brew 'kubernetes-cli'


# # casks (graphical applications) - Desktop
# cask '1password'
# cask 'alt-tab'
# cask 'bartender'
# cask 'dash'
# cask 'dropbox'
# cask 'iina'
cask 'figma' # the server too: dev-bot runs edit Figma files through it
cask 'iterm2' # Desktop
cask 'mos' # smooth scrolling for non-apple mice - Desktop
cask 'markedit' # Desktop
cask 'notion' # Desktop
cask 'monitorcontrol' # Desktop
# # cask 'plexamp'
# cask 'postman'
cask 'slack' # Desktop
cask 'spotify' # Desktop
cask 'tableplus' # Desktop
cask 'telegram' # Desktop
# # cask 'tunnelblick'
cask 'visual-studio-code' # Desktop
cask 'vox' # Desktop
cask 'whatsapp' # Desktop


# Mac App Store apps
mas 'Magnet', id: 441258766 # Desktop
mas 'Quiver', id: 866773894 # Desktop
# mas 'Tadam', id: 531349534 # Desktop - the App Store no longer finds it
mas 'Xcode', id: 497799835
# mas 'Sequel Ace', id: 1518036000

# fonts
cask 'font-sf-pro'
cask 'font-sf-mono'
cask 'font-jetbrains-mono' # used by iTerm
