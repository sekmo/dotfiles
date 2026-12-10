# Shared shell setup, loaded from ~/.zshrc.
# This repository is public: secrets and work settings go in ~/.zshrc.local.

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(z zsh-autosuggestions zsh-syntax-highlighting)
source $ZSH/oh-my-zsh.sh

export LC_ALL=en_US.UTF-8
export AWS_PAGER=
command -v fzf >/dev/null && source <(fzf --zsh)

# --- Tools ---
alias bat='bat --theme="Nord" --no-pager'
alias cat=bat
alias c="code ."
alias cl='claude --model haiku'
alias cla='claude --model sonnet'
alias claa='claude --model opus'

# --- Navigation and files ---
alias o="open ."
alias wo="cd ~/workspace-online"
alias ws="cd ~/workspace"
alias ls='ls -h'
alias ll='ls -lh'
alias lll='ls -alh'
alias llll='du -schx .[!.]* * | sort -h'
alias ..='cd ..'

mkcd() {
  mkdir -p -- "$1" && cd -P -- "$1"
}

alias rmdstore="find . -type f -name '*.DS_Store' -ls -delete"
alias rmhiddenmacfiles="find ./ \( -name '._*' \) -delete"
alias rmdsandhidden="find ./ \( -name '.DS_Store' -or -name '._*' \) -delete"

# sort the lines of a file in place
sortt() {
  if [ -z "$1" ]; then
    echo "Usage: sortt FILEPATH"
  else
    sort "$1" > "$1.tmp" && mv "$1.tmp" "$1"
  fi
}

compressimg() {
  sips -Z 1000 "$1" &&
    pngquant 16 --skip-if-larger --strip --ext=.png --force "$1" &&
    zopflipng --keepchunks=pHYs -y "$1" "$1"
}

# --- Network ---
alias ip="curl ifconfig.co"
alias remoteip="curl -4 ifconfig.co"
alias localip="ipconfig getifaddr en0"
alias nr="sudo ifconfig en0 down && sudo ifconfig en0 up"
alias uuidgen='uuidgen | tr "[:upper:]" "[:lower:]" | tr -d "\n" | pbcopy && pbpaste && echo'

# decode percent-encoded characters in a URL
clean-http-entities() {
  if [ $# -eq 0 ]; then
    echo "Usage: clean-http-entities <url>"
    return 1
  fi
  python3 -c "import sys; from urllib.parse import unquote; print(unquote(sys.argv[1]))" "$1"
}

# --- Docker ---
alias doco="docker compose"
alias run="./run"
alias dockps='docker ps | less -S'
alias dockrm='docker rm $(docker ps -aq)'
alias dockstop='docker kill $(docker ps -aq)'
alias dockflush='docker kill $(docker ps -aq); docker rm $(docker ps -aq)'

dockip() {
  docker inspect --format '{{ .NetworkSettings.IPAddress }}' "$@"
}

# --- Ruby and Rails ---
alias r="rails"
alias be="bundle exec"
alias ber="bundle exec rspec"
alias rbcp="git diff origin/main --name-only | xargs bin/rubocop --force-exclusion"
alias rbcpa="git diff origin/main --name-only | xargs bin/rubocop -a --force-exclusion"

# run the specs changed since main/master
berd() {
  local branch="master"
  git rev-parse --verify main >/dev/null 2>&1 && branch="main"
  bundle exec rspec $(git diff $branch --name-only --diff-filter=AM | grep _spec\.rb)
}

# --- Git ---
alias g="git"
alias gl="git l"
alias gs="git s"
alias gca='git commit --amend --no-edit'
alias ggca='git add . && git commit --amend --no-edit'
alias grc='git rebase --continue'
alias gitclean='git clean -fd && git reset --hard'
alias prcreate='gh pr create --fill'
alias prcreatedraft='gh pr create --fill --draft'
alias prsetreadyforreview='gh pr ready --auto'
alias prcheckout='gh pr checkout'
alias gitpushsetupstream='git push --set-upstream origin $(git branch --show-current)'
alias gpo='git push --set-upstream origin $(git branch --show-current)'

# delete branches matching a pattern
gdelbranch() {
  if [ -z "$1" ]; then
    echo "Usage: gdelbranch <pattern>"
    return 1
  fi
  git branch | grep "$1" | xargs git branch -D
}

# check out main/master and reset it to origin
pomm() {
  local branch="master"
  git rev-parse --verify main >/dev/null 2>&1 && branch="main"
  git fetch origin
  git checkout $branch
  git reset --hard origin/$branch
}

# update main/master without checking it out
pom() {
  local branch="master"
  git rev-parse --verify origin/main >/dev/null 2>&1 && branch="main"
  git fetch origin
  git update-ref "refs/heads/$branch" "origin/$branch"
}

poss() {
  git fetch origin
  git checkout staging
  git reset --hard origin/staging
}

pos() {
  git fetch origin
  git update-ref "refs/heads/staging" "origin/staging"
}

# nt MER-1/add-thing creates the branch mer-1-add-thing (also accepts a ticket URL)
nt() {
  local branch_name
  branch_name=$(ruby -ruri -e '
    input = ARGV[0]
    path = URI.parse(input).path rescue input
    puts path.split("/").last(2).join("-").downcase.gsub(/[^a-z0-9\-]/, "")
  ' "$1")
  git checkout -b "$branch_name"
}

# Background databases started by macos.sh (Postgres, Redis, MySQL). Stop them to free their ports,
# for example for a Docker setup that publishes the same ones. They start again at the next login.
services-stop() {
  for plist in ~/Library/LaunchAgents/local.services.*.plist(N); do
    launchctl bootout gui/$UID $plist 2>/dev/null && echo "stopped ${${plist:t:r}#local.services.}"
  done
}

services-start() {
  for plist in ~/Library/LaunchAgents/local.services.*.plist(N); do
    launchctl bootstrap gui/$UID $plist 2>/dev/null && echo "started ${${plist:t:r}#local.services.}"
  done
}
