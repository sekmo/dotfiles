# Notes for a server Mac

A server Mac runs with nobody in front of it. These notes explain choices in `macos.sh`.

## Which shell files zsh reads

| How the command starts | `.zshenv` | `.zprofile` | `.zshrc` |
| --- | --- | --- | --- |
| A Terminal window | yes | yes | yes |
| `ssh server 'command'` | yes | no | no |
| A script, for example `zsh macos.sh` | yes | no | no |
| `zsh -lc 'command'` (login shell) | yes | yes | no |
| `launchd` runs a program without a shell | no | no | no |

Put settings that unattended programs need in `.zprofile`. Put settings for typing, such as the prompt and aliases, in `.zshrc`.

## Programs that start by themselves

`launchd` is the part of macOS that starts programs in the background. A settings file in `~/Library/LaunchAgents` tells it to start a program at login, and to start it again if it stops.

`launchd` gives a program a small environment. Its search path has only system folders. It does not have Homebrew, `mise` or `~/.local/bin`.

Start such a program through a login shell:

```zsh
zsh -lc 'program'
```

Then the program finds the same tools as your Terminal, and you keep one list of settings. A mistake in `.zprofile` can stop the program, so the program must report missing tools.

To see what such a program finds, run:

```zsh
env -i HOME="$HOME" USER="$USER" /bin/zsh -lc 'which node ruby claude'
```

## mise shims

`.zshrc` has `mise activate zsh`, for typing. `.zprofile` has `mise activate zsh --shims`, for everything else. A shim is a small stand-in for `node` or `ruby`. It runs the version for the current folder.

## UTF-8

CocoaPods fails with an encoding error without a UTF-8 locale. `.zprofile` sets `LANG`.

## SSH and the keychain

The keychain is Apple's store for passwords and keys. It stays locked in an SSH session. There, GitHub or Claude Code can look signed out, and signing fails. Programs started in the desktop session can use it. Automatic login gives the server a desktop session after a restart.

## Signing: "0 valid identities found"

The Mac needs Apple's certificate that vouches for your development certificate. `macos.sh` adds it. Check with:

```zsh
security find-identity -v -p codesigning
```

When macOS asks if a tool can use your signing key, choose **Always Allow**. Nobody can answer that question later.

## Sleep and the lid

`macos.sh` stops sleep while the charger is connected. Keep the lid open. A closed MacBook sleeps, unless it has a display or you turn sleep off completely.

## Databases

`macos.sh` installs Postgres, Redis and MySQL with mise on every Mac, and starts them through `launchd`. Each listens on this Mac only. Their launch agents do not use a login shell: they put the mise shims folder, `~/.local/share/mise/shims`, first in the search path. That works on any Mac, whatever its shell files contain.

| | Postgres | Redis | MySQL |
| --- | --- | --- | --- |
| Data | `~/.local/share/postgres/18` | `~/.local/share/redis` | `~/.local/share/mysql/8.4` |
| Log | `~/Library/Logs/local.services.postgres.log` | `~/Library/Logs/local.services.redis.log` | `~/Library/Logs/local.services.mysql.log` |
| User | yours, no password | none | `root`, no password |

To restart one: `launchctl kickstart -k gui/$UID/local.services.postgres`. To stop all of them, for example to free their ports for a Docker setup: `services-stop`. `services-start` starts them again, and so does the next login.

Apps share these servers, so on a server each dev-bot slot must use its own databases. For example, a slot uses `myapp_test_slot2`, and Redis database number 2. Without that, tests in two slots would delete each other's data.

To upgrade, change the versions in `macos.sh`. A new major Postgres version needs a new data folder and a copy of the data (`pg_upgrade`).
