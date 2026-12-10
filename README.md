# dotfiles

These files set up a new Mac with an Apple chip.

- `macos.sh` is a script. A script is a file with commands that the Mac runs in order.
- `Brewfile` is a list of apps and tools. Homebrew installs them. Homebrew is a program that installs software from the Terminal.

## What the script does

1. It installs Homebrew.
   - It also installs Oh My Zsh and two plugins. Oh My Zsh adds features to the Terminal.
   - It loads shortcuts from `shell.zsh`. Put passwords and private settings in `~/.zshrc.local`. Never put them in this repository.
2. It installs mise, Ruby and Node. mise is a tool that manages versions of programming languages. The script names the exact versions. To upgrade, change them in `macos.sh`.
   - On a server Mac it also installs Postgres and Redis, two databases, and starts them at every login.
3. It saves a copy of your current settings in `~/macos-defaults-backup`. The `~` sign means your home folder.
4. It changes macOS settings, for example the trackpad, keyboard, Finder and Dock.
5. It installs the apps in the `Brewfile`, including Xcode. Xcode is Apple's app for building software.
6. It installs the iOS simulator and Claude Code.
7. It stops the Mac from sleeping while the charger is connected.
8. It loads the settings for iTerm from `iterm2.plist`. iTerm is a terminal app. This step replaces your current iTerm settings.
9. It loads the settings for Magnet from `magnet.plist`. Magnet is an app that arranges windows. This step replaces your current Magnet settings.
10. It sets up git. Git is a tool that keeps the history of your files. The name, email and shortcuts come from `gitconfig`. The list of files that git ignores comes from `gitignore_global`.

The same files set up a desktop Mac and a server Mac. A server Mac runs with nobody in front of it. Comments in the files show the lines for only one kind.

For the reasons behind the server settings, read [docs/server.md](docs/server.md).

## Before you start

- You need an administrator password for the Mac.
- You need an Apple Account for the App Store.
- You need an internet connection and enough free disk space for Xcode.

## Steps

1. Open the App Store.
2. Sign in with your Apple Account.
3. Open the Terminal app. The Terminal is an app where you type commands. Do not use iTerm for this.
4. Paste this command and press Return:

   ```zsh
   zsh -c "$(curl -fsSL https://raw.githubusercontent.com/sekmo/dotfiles/main/macos.sh)"
   ```

   The command gets the newest script from GitHub and runs it. The script also gets the `Brewfile`.

   On a server Mac, the first time, put `SERVER=1` in front: `SERVER=1 zsh -c "$(curl ...)"`. The script remembers it in `~/.config/dotfiles/server`, so later runs do not need it.

5. Type your password when the script asks for it.
6. Wait for the script to finish. This can take a long time.
7. If the script asks you to log out, press `y`. Some settings start to work only after you log in again.

## After the script

You must do these steps yourself, because they need a password or a sign-in.

All Macs:

1. Run `gh auth login` to connect to GitHub.
2. Run `claude` and sign in.
3. Open Xcode, then **Settings > Accounts**. Add your Apple Account for app signing.
4. Open Tailscale and sign in.
5. Open **System Settings > Privacy & Security > Accessibility**. Turn on **Magnet**.

Server Mac only:

1. Open **System Settings > General > Sharing**. Turn on **Remote Login** and **Screen Sharing**.
2. Open **System Settings > Users & Groups**. Set **Automatically log in as** to your user.
3. Keep the lid open and the charger connected.
4. Copy your private keys to the Mac. Never put keys in this repository.

## If something fails

The script stops at the first serious error. An app that cannot be installed does not stop it. The script tells you at the end.

1. Read the error message.
2. Fix the problem.
3. Run the script again.

Each run saves a new copy of the settings. The first copy holds your original settings.
