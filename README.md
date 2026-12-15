# dotfiles

These files set up a new Mac with an Apple chip.

- `macos.sh` is a script. A script is a file with commands that the Mac runs in order.
- `Brewfile` is a list of apps and tools. Homebrew installs them. Homebrew is a program that installs software from the Terminal.

## What the script does

1. It installs Homebrew.
   - It also installs Oh My Zsh and two plugins. Oh My Zsh adds features to the Terminal.
   - It loads shortcuts from `shell.zsh`. Put passwords and private settings in `~/.zshrc.local`. Never put them in this repository.
2. It installs mise, Ruby, Node, PHP 8.2 (prebuilt, with Composer) and pen.dev's `pen` command for design files. mise is a tool that manages versions of programming languages. The script names the exact versions. To upgrade, change them in `macos.sh`.
   - It also installs Postgres, Redis and MySQL, three databases, and starts them at every login. `services-stop` stops them, for example to free their ports for Docker. `services-start` starts them again.
3. It saves a copy of your current settings in `~/macos-defaults-backup`. The `~` sign means your home folder.
4. It changes macOS settings, for example the trackpad, keyboard, Finder and Dock.
5. It installs the apps in the `Brewfile`, including Xcode. Xcode is Apple's app for building software.
6. It installs the iOS simulator and Claude Code.
7. It stops the Mac from sleeping while the charger is connected.
8. It loads the settings for iTerm from `iterm2.plist`. iTerm is a terminal app. This step replaces your current iTerm settings.
9. It loads the settings for Magnet from `magnet.plist`. Magnet is an app that arranges windows. This step replaces your current Magnet settings.
   - It also loads the settings for Mos from `mos.plist`. Mos is an app that makes mouse scrolling smooth. This step replaces your current Mos settings.
   - It also loads the settings for Clipy from `clipy.plist`. Clipy keeps a history of what you copy. It does not load your snippets, because they can hold private text. This step replaces your current Clipy settings.
10. It sets up git. Git is a tool that keeps the history of your files. The name, email and shortcuts come from `gitconfig`. The list of files that git ignores comes from `gitignore_global`.

For the reasons behind some settings, read [docs/notes.md](docs/notes.md).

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

5. Type your password when the script asks for it.
6. Wait for the script to finish. This can take a long time.
7. If the script asks you to log out, press `y`. Some settings start to work only after you log in again.

## After the script

You must do these steps yourself, because they need a password or a sign-in. The script also shows them when it finishes.

1. Run `gh auth login` to connect to GitHub.
2. Run `claude` and sign in.
3. Run `pen login` to sign in to pen.dev.
4. Open Xcode, then **Settings > Accounts**. Add your Apple Account for app signing.
5. Open Tailscale and sign in.
6. Open **System Settings > Privacy & Security > Accessibility**. Turn on **Magnet** and **Mos**.
7. Put your API keys and private shortcuts in `~/.zshrc.local`.
8. Copy your private keys to the Mac. Never put keys in this repository.

## If something fails

The script stops at the first serious error. An app that cannot be installed does not stop it. The script tells you at the end.

1. Read the error message.
2. Fix the problem.
3. Run the script again.

Each run saves a new copy of the settings. The first copy holds your original settings.
