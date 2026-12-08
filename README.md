# dotfiles

These files set up a new Mac with an Apple chip.

- `macos.sh` is a script. A script is a file with commands that the Mac runs in order.
- `Brewfile` is a list of apps and tools. Homebrew installs them. Homebrew is a program that installs software from the Terminal.

## What the script does

1. It installs Homebrew.
2. It installs mise, Ruby and Node. mise is a tool that manages versions of programming languages.
3. It saves a copy of your current settings in `~/macos-defaults-backup`. The `~` sign means your home folder.
4. It changes macOS settings, for example the trackpad, keyboard, Finder and Dock.
5. It installs the apps in the `Brewfile`, including Xcode. Xcode is Apple's app for building software.
6. It installs the iOS simulator and Claude Code.
7. It stops the Mac from sleeping while the charger is connected.

The same files set up a desktop Mac and a server Mac. A server Mac runs with nobody in front of it. Comments in the files show the lines for only one kind.

## Before you start

- You need an administrator password for the Mac.
- You need an Apple Account for the App Store.
- You need an internet connection and enough free disk space for Xcode.

## Steps

1. Open the App Store.
2. Sign in with your Apple Account.
3. Open this repository page in a browser. A repository is a folder of files with a history of changes.
4. Click **Code**.
5. Click **Download ZIP**. A ZIP is one compressed file that holds many files.
6. Open the ZIP in your Downloads folder, if the browser did not open it.
7. Open the Terminal app. The Terminal is an app where you type commands.
8. Type this command and press Return:

   ```zsh
   zsh ~/Downloads/dotfiles-main/macos.sh
   ```

9. Type your password when the script asks for it.
10. Wait for the script to finish. This can take a long time.
11. Press `y` to log out. Some settings start to work only after you log in again.

## After the script

You must do these steps yourself, because they need a password or a sign-in.

All Macs:

1. Run `gh auth login` to connect to GitHub.
2. Run `claude` and sign in.
3. Open Xcode, then **Settings > Accounts**. Add your Apple Account for app signing.
4. Open Tailscale and sign in.

Server Mac only:

1. Open **System Settings > General > Sharing**. Turn on **Remote Login** and **Screen Sharing**.
2. Open **System Settings > Users & Groups**. Set **Automatically log in as** to your user.
3. Keep the lid open and the charger connected.
4. Copy your private keys to the Mac. Never put keys in this repository.

## If something fails

The script stops at the first serious error.

1. Read the error message.
2. Fix the problem.
3. Run the script again.

Each run saves a new copy of the settings. The first copy holds your original settings.
