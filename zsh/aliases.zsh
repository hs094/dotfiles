alias loadenv='source <(cat .env)'
alias ecron='nvim ~/.config/cron/crontab'
alias cron-sync='crontab "$HOME/.config/cron/crontab"'
alias clip-sync='pbpaste | ssh hs094@personal-machine "pbcopy'

unalias mformat 2>/dev/null
mformat() {
  local -a changed files
  if [[ "$1" == "--staged" && "$#" -eq 1 ]]; then
    changed=("${(@f)$(git diff --cached --relative --name-only --diff-filter=ACMR -- "*.py")}")
  elif [[ "$#" -eq 0 ]]; then
    changed=("${(@f)$(git diff --relative --name-only "$(git merge-base main HEAD)" -- "*.py"; git ls-files --others --exclude-standard -- "*.py" | sed -n "s#^python/security_assistant/##p" | sort -u)}")
  else
    echo "Usage: mformat [--staged]"
    return 2
  fi
  files=()
  for file in "${changed[@]}"; do
    [[ -f "$file" ]] && files+=("$file")
  done
  if (( ! ${#files} )); then
    echo "No changed Python files to format."
    return 0
  fi
  command uvx --python 3.11 --from ruff==0.9.6 ruff format "${files[@]}" || return $?
  command uvx --python 3.11 --from ruff==0.9.6 ruff check --fix "${files[@]}" || return $?
  command uvx --python 3.11 --from black==25.1.0 black "${files[@]}" || return $?
  command uvx --python 3.11 --from isort==5.13.2 isort --profile black --resolve-all-configs "${files[@]}"
}




alias eherdr="nvim ~/.config/herdr/config.toml"

alias n="nvim"

alias ghbranches='git fetch --quiet 2>/dev/null; printf "\033[1;37m%-35s %-15s %10s\033[0m\n" "BRANCH" "UPDATED" "BEHIND|AHEAD"; printf "\033[2m%s\033[0m\n" "$(printf "%.80s" "────────────────────────────────────────────────────────────────────────────────")"; git for-each-ref --sort=-committerdate --format="%(refname:short)|%(committerdate:relative)" refs/heads/ | while IFS="|" read branch date; do
  if [ "$branch" != "main" ]; then
    counts=$(git rev-list --left-right --count main...${branch} 2>/dev/null)
    if [ -n "$counts" ]; then
      behind=$(echo $counts | awk '\''{print $1}'\'')
      ahead=$(echo $counts | awk '\''{print $2}'\'')
      if [ $behind -eq 0 ] && [ $ahead -eq 0 ]; then
        color="\033[0;32m"
      elif [ $behind -gt 0 ] && [ $ahead -eq 0 ]; then
        color="\033[0;31m"
      elif [ $behind -eq 0 ] && [ $ahead -gt 0 ]; then
        color="\033[0;36m"
      else
        color="\033[0;33m"
      fi
      printf "${color}%-35s\033[0m \033[2m%-15s\033[0m %2d\033[2m|\033[0m%2d\n" "$branch" "$date" "$behind" "$ahead"
    fi
  fi
done'

alias rm='trash'
alias ghopen='gh repo view --web'
alias ghb='gh browse --branch $(git rev-parse --abbrev-ref HEAD)'
alias sa='npx skills add -g -y'
alias srm='npx skills remove -g -y'
alias sl='npx skills list -g'
alias su='npx skills update -g -y'
alias sf='npx skills find'
alias jl='jless'

# Suffix aliases — run `file.ext` directly to open it
alias -s json='jless'
alias -s {py,java,cpp,c,go,js,ts}="$EDITOR"
alias -s {mov,mp4,png}='open'
# md/yaml: cmux preview when inside cmux, else $EDITOR / bat (see utils.zsh)
alias -s {md,yaml,yml}='_open_cmux'

# Brew Upgrade and Update
alias brewup="brew update && brew upgrade && brew cleanup && brew doctor"

# Secret Generators
alias genpass="openssl rand -base64 12" 

# Generating a Public SSH Key
alias sshpass="ssh-keygen -t ed25519 -C" # Usage type sshpass <"YOUR_EMAIL@DOMAIN.COM">

# Disk Utility Manger
alias duai="dua interactive"

# Vim -> Neovim
alias vim="nvim"

# Weathers
alias pnq="weather Pune"
alias blr="weather Bengaluru"

# CLI AI Editors
alias cl="cline"
alias kil="kilocode"
alias qw="qwen"
alias fb="freebuff"
# alias cf=

# Hunk Aliases
alias hm="hunk diff main"

alias lc="nvim leetcode.nvim"

# Help 
alias help="bat ~/.config/README.md"
alias ff="fastfetch"

# uv Aliases
alias uvt="uv tree"
alias uva="uv add --active"
alias uvr="uv remove --active"


# Edit Important Files
alias ezshrc="nvim ~/.zshrc"
alias ealias="nvim ~/.config/zsh/aliases.zsh"
alias eexport="nvim ~/.config/zsh/export.zsh"
alias ecustom="nvim ~/.config/zsh/custom.zsh"
alias eghost="nvim ~/.config/ghostty/config"


# Folders
alias doc="cd $HOME/Documents"
alias dow="cd $HOME/Downloads"
alias dev="cd $HOME/Dev.hs"
alias ss="cd $HOME/Screenshot/"

# Add personal aliases and configurations
alias zshreload="source ~/.zshrc"
alias zshr="source ~/.zshrc"
alias sshconf='bat ~/.ssh/config'
alias zshconfig="bat ~/.zshrc"
# eza bug: v0.23.0+ silently produces no output when called without a path
# See https://github.com/eza-community/eza/issues/1568
ls() {
  if [ $# -eq 0 ]; then
    eza --no-filesize --icons=always --color=always --ignore-glob=.git --no-user .
  else
    eza --no-filesize --icons=always --color=always --ignore-glob=.git --no-user "$@"
  fi
}
ll() {
  if [ $# -eq 0 ]; then
    eza -al --no-filesize --icons=always --color=always --ignore-glob=.git --no-user .
  else
    eza -al --no-filesize --icons=always --color=always --ignore-glob=.git --no-user "$@"
  fi
}

# System
alias shutdown='sudo shutdown now'
alias restart='sudo reboot'
alias suspend='sudo pm-suspend'
alias sleep='pmset sleepnow'
alias c='clear'
alias e='exit'

# Modern Replacements to Linux Distros
alias cat='bat'
alias cd='z'
alias htop='btop'
alias y='yazi'

# fzf
alias fzfb='fzf --preview "bat --color=always {}"'
alias fzlof="~/.config/scripts/fzf_listoldfiles.sh"
alias fzfd="docker ps -a | fzf --preview 'docker inspect {1}'" # Docker
alias fzman="command -v | fzf | xargs man" # opens documentation through fzf (eg: git,zsh etc.)
alias fzbat='bat --color=always --paging=never | fzf --ansi'
alias fzo="~/.config/scripts/zoxide_openfiles_nvim.sh"
alias gafzf='git ls-files -m -o --exclude-standard | grep -v "__pycache__" | fzf -m --print0 | xargs -0 -o -t git add' # Git add with fzf
alias grmfzf='git ls-files -m -o --exclude-standard | fzf -m --print0 | xargs -0 -o -t git rm' # Git rm with fzf
alias grfzf='git diff --name-only | fzf -m --print0 | xargs -0 -o -t git restore' # Git restore with fzf
alias grsfzf='git diff --name-only | fzf -m --print0 | xargs -0 -o -t git restore --staged' # Git restore --staged with fzf


# Git
alias ga='git add'
alias gc='git commit'
alias gcm='git commit -m'
alias gcmnv='git commit --no-verify -m'
alias gcanenv='git commit --amend --no-edit --no-verify'

alias gd='git diff'
alias gl='git log --oneline --graph --all'
alias gb='git branch'
alias gbd='git branch -d'
alias gbD='git branch -D'

alias gi='git init'
alias gcl='git clone git@github.com:' # Usage: gcl <username/repo.git>

alias gs="git status --short"
alias gf='git fetch'
alias gpu='git push origin'
alias gpuf='git push --force-with-lease'
alias gfo='git fetch origin'
alias gfp='git fetch --prune'
alias gup='git fetch && git rebase'
alias gtd='git tag --delete'
alias gtdr='git tag --delete origin'
alias gpl='git pull origin --rebase'

alias gb='git branch '
alias gbr='git branch -r'
alias gba='git branch -a'
alias gd="git diff --output-indicator-new=' ' --output-indicator-old=' '"
alias gco='git switch'
alias gcob='git switch -c'

alias gcofzf='git branch | fzf | xargs git checkout' # Select branch with fzf
alias gre='git remote'

alias gres='git remote show'
alias glgg='git log --graph --max-count=5 --decorate --pretty="oneline"'
alias gm='git merge'

alias gph='git push'
alias gpo='git push origin'
alias gcph='git push origin $1'

# Git Worktree
alias gwl='git worktree list'

# Worktrunk (wt) — git worktree management (brew install worktrunk)
ws() {
  if [[ -n ${HERDR_PANE_ID:-} ]]; then
    wt switch --no-cd "$@"
  else
    wt switch "$@"
  fi
}
wsc() {
  if [[ -n ${HERDR_PANE_ID:-} ]]; then
    wt switch -c --base=@ --no-cd "$@"
  else
    wt switch -c --base=@ "$@"
  fi
}
alias wsx='wt switch -c -x --base=@' # Usage: wsx <cmd> <branch>, e.g. wsx claude feat-a
alias wl='wt list'
alias wlf='wt list --full'
alias wm='wt merge'
wr() {
  local branch=${1:-$(git branch --show-current)} up default
  [[ -n "$branch" && "$branch" != -* && $# -le 1 ]] || { wt remove "$@"; return }
  up=$(git rev-parse --abbrev-ref --symbolic-full-name "$branch@{upstream}" 2>/dev/null) || up=
  default=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null); default=${default:-main}
  wt remove --no-delete-branch "$@" || return
  if [[ -n "$up" ]] && ! git rev-parse --verify --quiet "$up" >/dev/null 2>&1 &&
    git merge-base --is-ancestor "$branch" "$default" 2>/dev/null; then
    git branch -d "$branch"
  fi
}
alias wrd='wt remove -D'
alias wch='wt copy-hidden'         # Manually copy hidden files from primary worktree
wscp() { wt switch -c --base=@ "$@" && echo "✓ Hidden files copied (via post-start hook)"; }

# Worktrunk completions for wrappers: prepend their native wt command context.
_wt_complete_as() {
  local -a prefix=("$@") rest
  rest=("${words[@]:2}")
  words=("${prefix[@]}" "${rest[@]}")
  (( CURRENT += ${#prefix[@]} - 1 ))
  _wt_lazy_complete
}
_ws_complete()   { _wt_complete_as wt switch }
_wsc_complete()  { _wt_complete_as wt switch -c --base=@ }
_wsx_complete()  { _wt_complete_as wt switch -c -x --base=@ }
_wscp_complete() { _wt_complete_as wt switch -c --base=@ }
_wr_complete()   { _wt_complete_as wt remove }

# wprune — remove worktrees whose branch has no remote AND no local changes
# (clean working tree + fully merged into default). Skips current & main worktrees.
wprune() {
  local repo cur default up wt_path branch
  repo=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "Not a git repo"; return 1; }
  cur=$(git rev-parse --abbrev-ref HEAD 2>/dev/null)
  default=$(git symbolic-ref --short refs/remotes/origin/HEAD 2>/dev/null); default=${default:-main}
  for r in $(git remote); do git remote prune "$r" >/dev/null 2>&1; done
  local -a cand=()
  while read -r wt_path branch; do
    branch=${branch#refs/heads/}
    [[ -z "$branch" || "$branch" == "$cur" || "$wt_path" == "$repo" ]] && continue
    up=$(git rev-parse --abbrev-ref --symbolic-full-name "$branch@{upstream}" 2>/dev/null) || up=
    if [[ -n "$up" ]] && git rev-parse --verify --quiet "$up" >/dev/null 2>&1; then
      continue  # remote branch still exists
    fi
    [[ -n "$(git -C "$wt_path" status --porcelain 2>/dev/null)" ]] && continue  # uncommitted changes
    git merge-base --is-ancestor "$branch" "$default" 2>/dev/null || continue  # unpushed commits
    cand+=("$branch")
  done < <(git worktree list --porcelain | awk '/^worktree /{p=$2} /^$/{p=""} /^branch /{if (p != "") print p, $2}')
  if (( ${#cand} == 0 )); then
    echo "No worktrees to prune."; return 0
  fi
  echo "Removing ${#cand} worktree(s) with no remote and no local changes:"
  printf '  %s\n' "${cand[@]}"
  read -q "reply?Proceed? [y/N] " || { echo; return 0 }
  echo
  local b
  for b in "${cand[@]}"; do wt remove "$b" --foreground -y; done
}

# Git Stash Alias Shortcuts
alias gsl='git stash list'
alias gsu='git stash -u'

# Docker 
alias d='docker'
alias di='docker images --tree'
alias ddf='docker system df'
alias dpsa='docker ps -a'
alias dstop='docker stop $(docker ps -q)'        # Stop all Containers 
alias drmf='docker rm $(docker ps -aq)'          # Remove all Containers 
alias drm='docker container prune -f'            # Only Remove Stopped Containers
alias drmi='docker image prune -a -f'            # Remove all Images that are not associated with a container
alias dlog='docker logs -f'
alias dinspect='docker inspect'

# Docker Compose
alias dc='docker compose'
alias dcd='docker compose down'
alias dcr='docker compose restart'
alias dcu='docker compose up'
alias dcud='docker compose up -d'
alias dcub='docker compose up --build'
alias dcudb='docker compose up -d --build'
alias dcb='docker compose build'
alias dcl='docker compose logs'
alias dclf='docker compose logs -f'

# Python
alias aenv='source .venv/bin/activate'
alias denv='deactivate'

# Go
  # These alias need to have the same exact space as written here
  # HACK: For Running Go Server using Air
alias air='$(go env GOPATH)/bin/air'



################################################################################
####################              Lazy-Tookit             ######################
################################################################################
alias lg="lazygit"
alias ld="lazydocker"
alias lssh="lazyssh"
alias lsql="lazysql"
alias lenv="lazyenv"
alias lnpm="lazynpm"
alias lact="lazyactions"

alias mmdc="mmdc -p $HOME/.config/mermaid/puppeteer-config.json"
