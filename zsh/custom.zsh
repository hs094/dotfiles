clip() {
  if [[ -f "$1" ]]; then
    pbcopy < "$1"
    echo "✅ Copied to clipboard: $1"
  else
    echo "❌ File not found: $1"
  fi
}

clipl() {
  if [[ $# -ne 3 ]]; then
    echo "Usage: clipl <file_path> <start_line> <end_line>" >&2
    return 1
  fi

  local file_path="$1"
  local start_line="$2"
  local end_line="$3"

  if [[ ! -f "$file_path" ]]; then
    echo "Error: File '$file_path' not found." >&2
    return 1
  fi

  # Extract lines from start_line to end_line (inclusive), preserving indentation
  # Output to stdout; pipe to pbcopy (macOS), xclip -sel clip (Linux), or similar for clipboard
  sed -n "${start_line},${end_line}p" "$file_path"
}

# Copy file content + metadata to clipboard
clipd() {
  if [[ -z "$1" ]]; then
    echo "Usage: clipd <file>"
    return 1
  fi

  local file="$1"
  if [[ ! -f "$file" ]]; then
    echo "Error: $file is not a file"
    return 1
  fi

  {
    echo "### FILE METADATA"
    echo "Name: $(basename "$file")"
    echo "Path: $(realpath "$file")"
    echo "Size: $(stat -f%z "$file") bytes"
    echo "Permissions: $(stat -f%Sp "$file")"
    echo "Owner: $(stat -f%Su "$file")"
    echo
    echo "### FILE CONTENT"
    cat "$file"
  } | pbcopy
  echo "File + metadata copied to clipboard."
}

# Copy a clean, LLM-safe directory tree to clipboard 📂✨
clipsd() {
  if [ -z "$1" ]; then
    echo "❌ Usage: clipsd <directory-path>"
    return 1
  fi

  local dir="$1"

  # Check directory exists
  if [ ! -d "$dir" ]; then
    echo "❌ Error: '$dir' is not a valid directory."
    return 1
  fi

  # Ensure 'tree' is installed
  if ! command -v tree >/dev/null 2>&1; then
    echo "🌳 Installing 'tree' utility..."
    brew install tree || return 1
  fi

  echo "📋 Copying LLM-safe directory structure for '$dir'..."

  # Ignore hidden files, build, cache, and env folders/files
  tree -a -I '.*|node_modules|__pycache__|.venv|.env|dist|build|target|bin|pkg|.pytest_cache|.mypy_cache|.ruff_cache|*.log|*.lock|.DS_Store' "$dir" | pbcopy

  echo "✅ Directory structure copied to clipboard!"
}


# Copy directory structure (depth=1) + metadata to clipboard
clipfd() {
  if [[ -z "$1" ]]; then
    echo "Usage: clipfd <directory>"
    return 1
  fi

  local dir="$1"
  if [[ ! -d "$dir" ]]; then
    echo "Error: $dir is not a directory"
    return 1
  fi

  {
    echo "### DIRECTORY METADATA"
    echo "Name: $(basename "$dir")"
    echo "Path: $(realpath "$dir")"
    echo "Permissions: $(stat -f%Sp "$dir")"
    echo "Owner: $(stat -f%Su "$dir")"
    echo
    echo "### DIRECTORY CONTENTS (depth=1)"
    find "$dir" -maxdepth 1 -mindepth 1 -exec stat -f "%HT %N (size=%z bytes perms=%Sp owner=%Su group=%Sg mod=%Sm)" {} \;
    echo
    echo "### FILE PREVIEWS (first 20 lines per file)"
    for f in "$dir"/*; do
      if [[ -f "$f" ]]; then
        echo "--- $(basename "$f") ---"
        head -n 20 "$f"
        echo
      fi
    done
  } | pbcopy
  echo "Directory structure + metadata copied to clipboard."
}

weather() {
  if [ -z "$1" ]; then
    curl wttr.in
  else
    curl "wttr.in/$1"
  fi
}

# Kill process(es) listening on a given TCP port
killp() {
  if [[ -z "$1" ]]; then
    echo "Usage: killp <port> [-9]" >&2
    return 1
  fi

  local port="$1"
  local sig="${2:-TERM}"
  sig="${sig#-}"

  local pids
  pids=$(lsof -ti tcp:"$port")

  if [[ -z "$pids" ]]; then
    echo "No process listening on port $port"
    return 0
  fi

  echo "Killing PID(s) on port $port: ${pids//$'\n'/ } (SIG$sig)"
  echo "$pids" | xargs kill -"$sig"
}

dkill() {
    if [[ -z "$1" ]]; then
        echo "Usage: dkill <container-name>"
        return 1
    fi

    docker ps -a --filter "name=$1" --format '{{.Names}}' |
        xargs -r docker rm -f
}

webrc() {
    emulate -L zsh
    setopt pipefail

    local config web_ports static_ports all_ports port output
    local branch serve_status service
    local -i start=$SECONDS failures=0

    local C=$'\e[1;36m'
    local G=$'\e[1;32m'
    local Y=$'\e[1;33m'
    local R=$'\e[1;31m'
    local P=$'\e[1;35m'
    local D=$'\e[2m'
    local N=$'\e[0m'

    local line="━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

    branch=$(git branch --show-current 2>/dev/null)

    printf "\n${P}╔══════════════════════════════════════════════════╗${N}\n"
    printf "${P}║          ⚡ W E B R C  /  DEV CONTROL             ║${N}\n"
    printf "${P}╚══════════════════════════════════════════════════╝${N}\n"
    printf "${D}  Project : %s${N}\n" "${PWD:t}"
    printf "${D}  Branch  : %s${N}\n\n" "${branch:-unknown}"

    # ── 01: Discover ports ──────────────────────────

    printf "${C}01 ━ PORT DISCOVERY${N}\n"

    config=$(docker compose config --format json) || return 1

    web_ports=$(printf '%s\n' "$config" | jq -r '
        .services.web.ports[]?
        | select((.protocol // "tcp") == "tcp")
        | .published // empty
    ' | sort -u) || return 1

    static_ports=$(printf '%s\n' "$config" | jq -r '
        .services.static.ports[]?
        | select((.protocol // "tcp") == "tcp")
        | .published // empty
    ' | sort -u) || return 1

    all_ports=$(printf '%s\n%s\n' "$web_ports" "$static_ports" |
        sed '/^$/d' | sort -u)

    printf "  ${G}◆${N} WEB     → %s\n" "${web_ports//$'\n'/, }"
    printf "  ${G}◆${N} STATIC  → %s\n" "${static_ports//$'\n'/, }"

    # ── 02: Release Tailscale ports ─────────────────

    printf "\n${C}02 ━ TAILSCALE CLEANUP${N}\n"

    for port in ${(f)all_ports}; do
        [[ -z "$port" ]] && continue

        if output=$(tsstop "$port" 2>&1); then
            printf "  ${G}✓${N} Port %s released\n" "$port"
        elif [[ "$output" == *"handler does not exist"* ]]; then
            printf "  ${Y}–${N} Port %s · no active handler\n" "$port"
        else
            printf "  ${R}✗${N} Port %s · cleanup failed\n" "$port"
            printf "    %s\n" "$output"
            return 1
        fi
    done

    # ── 03: Recreate containers ─────────────────────

    printf "\n${C}03 ━ CONTAINER RECREATION${N}\n\n"

    if ! docker compose up -d --no-deps --force-recreate web static; then
        printf "\n${R}✗ Container recreation failed${N}\n"
        printf "${Y}  Tailscale handlers remain stopped.${N}\n"
        return 1
    fi

    printf "\n${G}✓ Both containers started${N}\n"

    # ── 04: Restore Tailscale for every discovered port ─

    printf "\n${C}04 ━ TAILNET ACCESS${N}\n"

    for port in ${(f)all_ports}; do
        [[ -z "$port" ]] && continue

        if printf '%s\n' "$web_ports" | grep -Fxq "$port"; then
            service=WEB
        else
            service=STATIC
        fi
        if printf '%s\n' "$web_ports" | grep -Fxq "$port" &&
            printf '%s\n' "$static_ports" | grep -Fxq "$port"; then
            service="WEB + STATIC"
        fi

        printf "\n  ${P}◆ %s PORT %s${N}\n" "$service" "$port"
        printf "    Local → ${C}http://127.0.0.1:%s${N}\n" "$port"

        if output=$(tsserve "$port" 2>&1); then
            printf "    ${G}✓ Tailscale configured${N}\n"

            # Display the actual URL from tsserve.
            if [[ -n "$output" ]]; then
                printf '%s\n' "$output" | sed 's/^/    /'
            fi
        else
            printf "    ${R}✗ Tailscale failed${N}\n"
            printf "    %s\n" "$output"
            (( failures++ ))
        fi
    done

    # ── 05: Actual Tailscale status ─────────────────

    # printf "\n${C}05 ━ ACTIVE TAILSCALE ENDPOINTS${N}\n\n"
    #
    # if serve_status=$(tailscale serve status 2>&1); then
    #     printf '%s\n' "$serve_status" | sed 's/^/  /'
    # else
    #     printf "  ${Y}⚠ Unable to read Tailscale status${N}\n"
    #     printf "  %s\n" "$serve_status"
    #     (( failures++ ))
    # fi

    # ── Final summary ───────────────────────────────

    printf "\n${D}%s${N}\n" "$line"

    if (( failures == 0 )); then
        printf "${G}  ✓ RECREATION COMPLETE${N}"
    else
        printf "${Y}  ⚠ COMPLETED WITH %d WARNING(S)${N}" "$failures"
    fi

    printf "  ${D}│ %ss elapsed${N}\n" "$(( SECONDS - start ))"
    printf "${D}%s${N}\n\n" "$line"

    return $(( failures > 0 ))
}

drmpat() {
  local pattern="${1:?Provide a regex pattern}"
  docker volume ls -q | grep -E "$pattern" | xargs docker volume rm
}

# Generic docker-service lifecycle: start | stop | status | rm
# Usage: _docker_svc <action> <name> <url> <image> [docker-run-args...]
_docker_svc() {
  local action="$1" name="$2" url="$3" image="$4"
  shift 4

  # Split $@ into docker-run options and CMD (everything after a bare --)
  local -a opts=() cmd=()
  local found_sep=false
  for arg in "$@"; do
    if $found_sep; then
      cmd+=("$arg")
    elif [[ "$arg" == "--" ]]; then
      found_sep=true
    else
      opts+=("$arg")
    fi
  done

  local state
  state=$(docker inspect -f '{{.State.Status}}' "$name" 2>/dev/null)

  case "${action:-start}" in
    start)
      case "$state" in
        running)
          echo "$name is already running at $url"
          ;;
        exited|created|paused)
          echo "Starting existing $name container..."
          docker start "$name" >/dev/null && echo "$name running at $url"
          ;;
        "")
          echo "Creating and starting $name container..."
          docker run -d --name "$name" "${opts[@]}" "$image" "${cmd[@]}" >/dev/null \
            && echo "$name running at $url"
          ;;
        *)
          echo "$name in unexpected state: $state" >&2
          return 1
          ;;
      esac
      ;;
    update)
      docker pull "$image" || return 1
      if [[ "$state" == "running" ]]; then
        docker stop "$name" >/dev/null || return 1
      fi
      if [[ -n "$state" ]]; then
        docker rm "$name" >/dev/null || return 1
      fi
      docker run -d --name "$name" "${opts[@]}" "$image" "${cmd[@]}" >/dev/null \
        && echo "$name updated and running at $url"
      ;;
    stop)
      if [[ "$state" == "running" ]]; then
        docker stop "$name" >/dev/null && echo "$name stopped"
      elif [[ -z "$state" ]]; then
        echo "$name container does not exist"
      else
        echo "$name is not running (state: $state)"
      fi
      ;;
    status)
      if [[ -z "$state" ]]; then
        echo "$name: not created"
      else
        echo "$name: $state"
      fi
      ;;
    rm)
      [[ "$state" == "running" ]] && docker stop "$name" >/dev/null
      if [[ -n "$state" ]]; then
        docker rm "$name" >/dev/null && echo "$name container removed"
      else
        echo "$name container does not exist"
      fi
      ;;
    *)
      echo "Usage: $name [start|update|stop|status|rm]" >&2
      return 1
      ;;
  esac
}

_dozzle_tsstop() {
  local serve_status
  serve_status=$(tailscale serve status 2>&1) || return 1
  if print -r -- "$serve_status" | grep -Eq '^[[:space:]]*https://[^[:space:]]+:8080([[:space:]]|$)'; then
    tsstop 8080
  fi
}

dozzle() {
  local action="${1:-start}"

  case "$action" in
    start|update)
      # Release the HTTPS Serve port before Docker binds it; restore after startup.
      _dozzle_tsstop || return 1
      _docker_svc "$action" dozzle http://localhost:8080 amir20/dozzle:latest \
        -e DOZZLE_AUTH_PROVIDER=simple \
        -v /var/run/docker.sock:/var/run/docker.sock \
        -v dozzle_data:/data \
        -p 8080:8080 \
        -- --enable-mcp --enable-actions --enable-shell || return $?
      tsserve 8080
      ;;
    stop|rm)
      _dozzle_tsstop || return 1
      _docker_svc "$action" dozzle http://localhost:8080 amir20/dozzle:latest \
        -e DOZZLE_AUTH_PROVIDER=simple \
        -v /var/run/docker.sock:/var/run/docker.sock \
        -v dozzle_data:/data \
        -p 8080:8080 \
        -- --enable-mcp --enable-actions --enable-shell
      ;;
    *)
      _docker_svc "$action" dozzle http://localhost:8080 amir20/dozzle:latest \
        -e DOZZLE_AUTH_PROVIDER=simple \
        -v /var/run/docker.sock:/var/run/docker.sock \
        -v dozzle_data:/data \
        -p 8080:8080 \
        -- --enable-mcp --enable-actions --enable-shell
      ;;
  esac
}

floci() {
  _docker_svc "${1:-start}" floci http://localhost:4566 floci/floci:latest \
    -p 4566:4566 \
    -v /var/run/docker.sock:/var/run/docker.sock \
    -u root
}

n8n() {
  local tz="${GENERIC_TIMEZONE:-Asia/Mumbai}"
  _docker_svc "${1:-start}" n8n http://localhost:5678 docker.n8n.io/n8nio/n8n \
    --restart always \
    -p 5678:5678 \
    -e N8N_ENFORCE_SETTINGS_FILE_PERMISSIONS=true \
    -e N8N_HOST=localhost \
    -e N8N_PORT=5678 \
    -e N8N_PROTOCOL=http \
    -e N8N_RUNNERS_ENABLED=true \
    -e N8N_SECURE_COOKIE=false \
    -e NODE_ENV=production \
    -e GENERIC_TIMEZONE="$tz" \
    -e TZ="$tz" \
    -v n8n_data:/home/node/.n8n \
    -v n8n_files:/files
}

metabase() {
  _docker_svc "${1:-start}" metabase http://localhost:3000 metabase/metabase \
    --restart unless-stopped \
    -p 3000:3000 \
    -v metabase_data:/metabase-data
}

jackett() {
  _docker_svc "${1:-start}" jackett http://localhost:9117 lscr.io/linuxserver/jackett:latest \
    --restart unless-stopped \
    -p 9117:9117 \
    -e PUID=1000 \
    -e PGID=1000 \
    -e TZ="${GENERIC_TIMEZONE:-Etc/UTC}" \
    -e AUTO_UPDATE=true \
    -v jackett_config:/config \
    -v jackett_downloads:/downloads
}

lobechat() {
  local envfile="$HOME/.config/images/lobechat/.env"
  local args=(--restart always -p 3210:3210 -e ACCESS_CODE=lobe66)
  [[ -f "$envfile" ]] && args+=(--env-file "$envfile")
  _docker_svc "${1:-start}" lobechat http://localhost:3210 lobehub/lobe-chat "${args[@]}"
}

# Set INFISICAL_DB_URI, INFISICAL_REDIS_URL, INFISICAL_SITE_URL before `infisical start`
infisical() {
  local version="${INFISICAL_VERSION:-latest}"
  _docker_svc "${1:-start}" infisical http://localhost:80 "infisical/infisical:${version}" \
    --restart unless-stopped \
    -p 80:8080 \
    -e ENCRYPTION_KEY="${INFISICAL_ENCRYPTION_KEY:-f40c9178624764ad85a6830b37ce239a}" \
    -e AUTH_SECRET="${INFISICAL_AUTH_SECRET:-q6LRi7c717a3DQ8JUxlWYkZpMhG4+RHLoFUVt3Bvo2U=}" \
    -e DB_CONNECTION_URI="${INFISICAL_DB_URI:?set INFISICAL_DB_URI}" \
    -e REDIS_URL="${INFISICAL_REDIS_URL:?set INFISICAL_REDIS_URL}" \
    -e SITE_URL="${INFISICAL_SITE_URL:?set INFISICAL_SITE_URL}"
}

# Registry: container-name -> "url|description"
teleup() {
  local action="${1:-start}"
  local name="teleup"
  local image="nekmo/telegram-upload:master"
  local config_dir="${HOME}/.config/telegram-upload"
  local files_dir="${HOME}/Movies"

  if [[ "$action" == "start" ]]; then
    mkdir -p "$config_dir" "$files_dir"
    # Run sleep-infinity container so exec works later
    _docker_svc start "$name" "—" "$image" \
      --restart unless-stopped \
      -v "$config_dir:/config" \
      -v "$files_dir:/files" \
      -e TZ="${GENERIC_TIMEZONE:-Etc/UTC}" \
      --entrypoint sleep -- infinity
  else
    _docker_svc "$@" "$name" "—" "$image"
  fi
}

# (lobechat's docker container is named lobe-chat to match the original compose)
typeset -gA DSVC_REGISTRY=(
  dozzle    "http://localhost:8080|Live docker container log viewer"
  floci     "http://localhost:4566|Floci docker UI"
  n8n       "http://localhost:5678|Workflow automation / low-code"
  metabase  "http://localhost:3000|Open-source BI dashboards"
  lobechat  "http://localhost:3210|Multi-LLM chat UI"
  infisical "http://localhost:80|Self-hosted secrets manager"
  jackett  "http://localhost:9117|Torrent indexer / proxy"
  bashly   "—|CLI generator via dannyben/bashly (ephemeral)"
  teleup   "—|Telegram upload via nekmo/telegram-upload (files: ~/Movies)"
)

# Pretty-print all docker service wrappers with current state
dsvc() {
  local hdr=$'\e[1;36m' name_c=$'\e[1;35m' url_c=$'\e[36m'
  local dim=$'\e[2m' rst=$'\e[0m' green=$'\e[32m' yellow=$'\e[33m'

  printf "\n  ${hdr}%-12s %-26s %-10s %s${rst}\n" "SERVICE" "URL" "STATE" "DESCRIPTION"
  printf "  ${dim}%s${rst}\n" "──────────────────────────────────────────────────────────────────────────────"

  local name entry url desc state sc
  for name in ${(ko)DSVC_REGISTRY}; do
    entry="${DSVC_REGISTRY[$name]}"
    url="${entry%%|*}"
    desc="${entry#*|}"
    state=$(docker inspect -f '{{.State.Status}}' "$name" 2>/dev/null)
    [[ -z "$state" ]] && state="—"
    case "$state" in
      running)               sc=$green ;;
      exited|created|paused) sc=$yellow ;;
      *)                     sc=$dim ;;
    esac
    printf "  ${name_c}%-12s${rst} ${url_c}%-26s${rst} ${sc}%-10s${rst} %s\n" \
      "$name" "$url" "$state" "$desc"
  done

  printf "\n  ${dim}Use${rst} ${name_c}<service>${rst} ${dim}[start|stop|status|rm]${rst} ${dim}to control.${rst}\n\n"
}

# Registry: alias -> "binary|description"
typeset -gA LSVC_REGISTRY=(
  lg   "lazygit|Terminal UI for git"
  ld   "lazydocker|Terminal UI for Docker"
  lssh "lazyssh|TUI for SSH connection management"
  lsql "lazysql|TUI for SQL databases"
  lenv "lazyenv|TUI for .env files"
  lnpm "lazynpm|TUI for npm"
  lact "lazyactions|TUI for GitHub Actions workflows"
)

# Pretty-print all lazy-toolkit aliases with installed state
lsvc() {
  local hdr=$'\e[1;36m' name_c=$'\e[1;35m' bin_c=$'\e[36m'
  local dim=$'\e[2m' rst=$'\e[0m' green=$'\e[32m' yellow=$'\e[33m'

  printf "\n  ${hdr}%-8s %-14s %-12s %s${rst}\n" "ALIAS" "COMMAND" "STATE" "DESCRIPTION"
  printf "  ${dim}%s${rst}\n" "──────────────────────────────────────────────────────────────────────────────"

  local alias_name entry bin desc state sc
  for alias_name in ${(ko)LSVC_REGISTRY}; do
    entry="${LSVC_REGISTRY[$alias_name]}"
    bin="${entry%%|*}"
    desc="${entry#*|}"
    if command -v "$bin" >/dev/null 2>&1; then
      state="installed"; sc=$green
    else
      state="missing";   sc=$yellow
    fi
    printf "  ${name_c}%-8s${rst} ${bin_c}%-14s${rst} ${sc}%-12s${rst} %s\n" \
      "$alias_name" "$bin" "$state" "$desc"
  done

  printf "\n  ${dim}Run${rst} ${name_c}<alias>${rst} ${dim}to launch the TUI.${rst}\n\n"
}

wth() {
  local hdr=$'\e[1;36m' alias_c=$'\e[1;35m' cmd_c=$'\e[36m'
  local dim=$'\e[2m' rst=$'\e[0m'

  printf "\n  ${hdr}%-10s %-20s %s${rst}\n" "ALIAS" "EXPANDS TO" "DESCRIPTION"
  printf "  ${dim}%s${rst}\n" "────────────────────────────────────────────────────────────────────────────────"

  local -A WT_ALIASES=(
    ws   "wt switch <branch>          |Switch to a worktree branch"
    wsc  "wt switch -c --base=@       |Create from current branch; stay put in Herdr"
    wsx  "wt switch -c -x --base=@    |Create + run command (e.g. wsx claude feat-a)"
    wl   "wt list                     |List worktrees"
    wlf  "wt list --full              |List worktrees with CI status + summaries"
    wm   "wt merge [branch]           |Merge worktree branch + clean up"
    wr   "wt remove [branch]          |Remove a worktree"
    wprune "wprune                    |Remove worktrees w/ no remote + no local changes"
  )

  local key entry cmd desc
  for key in ${(ko)WT_ALIASES}; do
    entry="${WT_ALIASES[$key]}"
    cmd="${entry%%|*}"
    desc="${entry#*|}"
    printf "  ${alias_c}%-10s${rst} ${cmd_c}%-20s${rst} %s\n" "$key" "$cmd" "$desc"
  done

  printf "\n  ${dim}Core wt workflow:${rst} ${alias_c}wsc <branch>${rst} → work → ${alias_c}wm${rst}\n"
  printf "  ${dim}For Claude Code in a worktree:${rst} ${alias_c}wsx claude <branch>${rst}\n\n"
}

codh() {
  local hdr=$'\e[1;36m' alias_c=$'\e[1;35m' bin_c=$'\e[36m'
  local dim=$'\e[2m' rst=$'\e[0m'

  printf "\n  ${hdr}%-8s %-12s %s${rst}\n" "ALIAS" "BINARY" "DESCRIPTION"
  printf "  ${dim}%s${rst}\n" "──────────────────────────────────────────────────────────────────────────────"

  local -A COD_ALIASES=(
    co   "codex   |Codex CLI"
    oc   "opencode|OpenCode"
    cc   "claude  |Claude Code"
    cl   "cline   |Cline"
    cpl  "copilot |GitHub Copilot"
    kil  "kilocode|Kilo Code"
    qw   "qwen    |Qwen"
    ag   "auggie  |Auggie"
    misv "vibe    |Vibe coding"
    fb   "freebuff|FreeBuff"
  )

  local key entry bin desc
  for key in ${(ko)COD_ALIASES}; do
    entry="${COD_ALIASES[$key]}"
    bin="${entry%%|*}"
    desc="${entry#*|}"
    printf "  ${alias_c}%-8s${rst} ${bin_c}%-12s${rst} %s\n" "$key" "$bin" "$desc"
  done
  printf "\n"
}

# Registry: submenu -> "command|description"
typeset -gA MH_REGISTRY=(
  docker "dsvc|Docker service wrappers (start/stop/status/rm); also teleup, tupload"
  lazy   "lsvc|Lazy-toolkit TUIs (lazygit, lazydocker, lazysql, ...)"
  wt     "wth|Worktrunk aliases (wt switch, list, merge, remove)"
  agent  "codh|Coding agent aliases (claude, opencode, codex, ...)"
)

# mh = my help. Top-level menu, dispatches to submenu commands.
# Usage: mh                 -> list submenus
#        mh <submenu>       -> run the submenu's command (e.g. mh docker -> dsvc)
mh() {
  local hdr=$'\e[1;36m' name_c=$'\e[1;35m' cmd_c=$'\e[36m'
  local dim=$'\e[2m' rst=$'\e[0m'

  if [[ -n "$1" ]]; then
    local entry="${MH_REGISTRY[$1]}"
    if [[ -z "$entry" ]]; then
      echo "mh: unknown submenu '$1'" >&2
      echo "Available: ${(ko)MH_REGISTRY}" >&2
      return 1
    fi
    "${entry%%|*}"
    return
  fi

  printf "\n  ${hdr}%-10s %-10s %s${rst}\n" "SUBMENU" "COMMAND" "DESCRIPTION"
  printf "  ${dim}%s${rst}\n" "──────────────────────────────────────────────────────────────────────────────"

  local key entry cmd desc
  for key in ${(ko)MH_REGISTRY}; do
    entry="${MH_REGISTRY[$key]}"
    cmd="${entry%%|*}"
    desc="${entry#*|}"
    printf "  ${name_c}%-10s${rst} ${cmd_c}%-10s${rst} %s\n" "$key" "$cmd" "$desc"
  done

  printf "\n  ${dim}Run${rst} ${name_c}mh <submenu>${rst} ${dim}or the command directly.${rst}\n\n"
}

# Tab-complete `mh` with its registered submenus
_mh_complete() { compadd -- ${(ko)MH_REGISTRY}; }
(( $+functions[compdef] )) && compdef _mh_complete mh

# Git Sparse Clone and Checkout
gcls() {
  if [ "$#" -lt 2 ]; then
    echo "Usage: gcls <org/repo> <path>"
    return 1
  fi
  repo="$1"
  path="$2"
  git clone --filter=blob:none --sparse "git@github.com:${repo}" &&
  cd "$dir" &&
  git sparse-checkout set "$path"
}

gitfco() {
  local path="$1"

  if [[ -z "$path" ]]; then
    echo "Usage: gitfco <file-or-directory-path>"
    return 1
  fi

  local selected
  selected=$(git log --all --reverse \
    --pretty=format:'%C(yellow)%h%Creset %C(white)%<(50,trunc)%s%Creset %C(cyan)%an%Creset %C(green)%ad%Creset' \
    --date=relative \
    -- "$path" |
    fzf --ansi \
        --no-sort \
        --reverse \
        --height=80% \
        --preview 'git show --color=always {1}' \
        --preview-window=right:60% )

  if [[ -n "$selected" ]]; then
    local commit
    commit=$(echo "$selected" | awk '{print $1}')
    echo "🔁 Checking out commit $commit"
    git checkout "$commit"
  else
    echo "❌ No commit selected"
  fi
}

# source "${HOME}/.nvm/nvm.sh"
# FZF with Git right in the shell by Junegunn : check out his github below
# Keymaps for this is available at https://github.com/junegunn/fzf-git.sh
source ~/.config/scripts/fzf_git.sh
# fzf key bindings and completion are initialized once in .zshrc.

# Autosuggestions — load before syntax highlighting so highlighting wraps it
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh

# Activate syntax highlighting
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
# Disable underline
(( ${+ZSH_HIGHLIGHT_STYLES} )) || typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[path]=none
ZSH_HIGHLIGHT_STYLES[path_prefix]=none
# Change colors
# export ZSH_HIGHLIGHT_STYLES[suffix-alias]=fg=blue
# export ZSH_HIGHLIGHT_STYLES[precommand]=fg=blue
# export ZSH_HIGHLIGHT_STYLES[arg0]=fg=blue


# . "/Users/hardiksoni/.deno/env"
[ -s "/Users/hardiksoni/.bun/_bun" ] && source "/Users/hardiksoni/.bun/_bun"

# Forgit
[ -f $HOMEBREW_PREFIX/share/forgit/forgit.plugin.zsh ] && source $HOMEBREW_PREFIX/share/forgit/forgit.plugin.zsh


# Yazi
function y() {
     local tmp cwd
     tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
     command yazi "$@" --cwd-file="$tmp"  # Ensure it calls 'yazi' and not 'y' again
     if [[ -f "$tmp" ]]; then
         cwd="$(<"$tmp")"
         rm -f "$tmp"

         if [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
             cd "$cwd" || return
         fi
     fi 
}


# bun completions
[ -s "/Users/personal/.bun/_bun" ] && source "/Users/personal/.bun/_bun"

# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"
# . "/Users/personal/.deno/env"´

# History 
HISTSIZE=5000 
HISTFILE=~/.zsh_history 
SAVEHIST=$HISTSIZE 
HISTDUP=erase 
setopt appendhistory 
setopt sharehistory 
setopt hist_ignore_space 
setopt hist_ignore_all_dups 
setopt hist_save_no_dups 
setopt hist_ignore_dups 
setopt hist_find_no_dups

# Completion styling 
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Za-z}'

# Redshift
# export ODBCINI="$HOME/.odbc.ini"
# export ODBCSYSINI="/opt/amazon/redshift/Setup"
# export AMAZONREDSHIFTODBCINI="/opt/amazon/redshift/lib/amazon.redshiftodbc.ini"
# export DYLD_LIBRARY_PATH="$DYLD_LIBRARY_PATH:/usr/local/lib"

# export FZF_CTRL_T_OPTS="
#   --preview 'bat -n --color=always {}'
#   --bind 'ctrl-/:change-preview-window(down|hidden|)'"
# export FZF_DEFAULT_COMMAND='rg --hidden -l ""' # Include hidden files

# # fd - cd to selected directory
# fd() {
#   local dir
#   dir=$(find ${1:-.} -path '*/\.*' -prune \
#                   -o -type d -print 2> /dev/null | fzf +m) &&
#   cd "$dir"
# }

# fh - search in your command history and execute selected command
h() {
   eval $( ([ -n "$ZSH_NAME" ] && fc -l 1 || history) | fzf +s --tac | sed 's/ *[0-9]* *//')
}

# Vi mode
# ANSI cursor escape codes:
# \e[0 q: Reset to the default cursor style.
# \e[1 q: Blinking block cursor.
# \e[2 q: Steady block cursor (non-blinking).
# \e[3 q: Blinking underline cursor.
# \e[4 q: Steady underline cursor (non-blinking).
# \e[5 q: Blinking bar cursor.
# \e[6 q: Steady bar cursor (non-blinking).
# bindkey -v
# export KEYTIMEOUT=1 # Makes switching modes quicker
# export VI_MODE_SET_CURSOR=true 

function zle-keymap-select {
  if [[ ${KEYMAP} == vicmd ]]; then
    echo -ne '\e[1 q' # block
  else
    echo -ne '\e[5 q' # beam
  fi
}

zle -N zle-keymap-select
zle-line-init() {
  zle -K viins
  echo -ne '\e[5 q'
}
zle -N zle-line-init
echo -ne '\e[5 q'

# Yank to the system clipboard
function vi-yank-xclip {
  zle vi-yank
  echo "$CUTBUFFER" | pbcopy -i
}

# Region -> local port map for pg-forward
_pgf_region_port() {
  case "$1" in
    in) echo 15432 ;;
    eu) echo 15433 ;;
    jp) echo 15434 ;;
    us) echo 15435 ;;
    *) return 1 ;;
  esac
}

_pgf_start_region() {
  local region="$1"
  local port kubeconfig service_name pidfile logfile pid attempt

  [[ "$region" == "sa" ]] && region="us"
  port=$(_pgf_region_port "$region") || {
    echo "[$region] invalid region"
    return 1
  }

  kubeconfig="$HOME/port-forward/simbian-prod-${region}.yaml"
  [[ -f "$kubeconfig" ]] || {
    echo "[$region] Kubernetes config not found: $kubeconfig"
    return 1
  }

  service_name="simbian-prod-${region}-postgres-proxy"
  [[ "$region" == "us" ]] && service_name="prod-postgres-proxy"

  pidfile="/tmp/pg-forward-${region}.pid"
  logfile="/tmp/pg-forward-${region}.log"

  if [[ -f "$pidfile" ]]; then
    pid=$(/bin/cat "$pidfile")
    if kill -0 "$pid" 2>/dev/null; then
      tshare "$port" || return 1
      echo "[$region] already running (PID: $pid, localhost:$port, shared on tailnet)"
      return 0
    fi
    /bin/rm -f "$pidfile"
  fi

  # another process is on our port — fail loudly instead of a broken forward
  if lsof -ti tcp:"$port" -sTCP:LISTEN >/dev/null 2>&1; then
    echo "[$region] port $port already in use by another process; not starting"
    return 1
  fi

  nohup kubectl --kubeconfig="$kubeconfig" \
    port-forward -n simbian \
    "svc/$service_name" \
    "${port}:5432" > "$logfile" 2>&1 < /dev/null &

  pid=$!
  disown %+
  echo "$pid" > "$pidfile"

  for attempt in {1..10}; do
    if grep -q "Forwarding from 127.0.0.1:${port}" "$logfile" 2>/dev/null; then
      tshare "$port" || return 1
      echo "[$region] forwarding started (localhost:$port, shared on tailnet, PID: $pid)"
      return 0
    fi
    if ! kill -0 "$pid" 2>/dev/null; then
      break
    fi
    /bin/sleep 1
  done

  echo "[$region] failed to start:"
  /bin/sed 's/^/  /' "$logfile"
  kill "$pid" 2>/dev/null
  /bin/rm -f "$pidfile"
  return 1
}

_pgf_stop_region() {
  local region="$1"
  local port pidfile pid

  [[ "$region" == "sa" ]] && region="us"
  port=$(_pgf_region_port "$region") || {
    echo "[$region] invalid region"
    return 1
  }

  pidfile="/tmp/pg-forward-${region}.pid"
  if [[ -f "$pidfile" ]]; then
    pid=$(/bin/cat "$pidfile")
    if kill -0 "$pid" 2>/dev/null; then
      kill "$pid" 2>/dev/null
      echo "[$region] stopped"
    else
      echo "[$region] process was not running"
    fi
    /bin/rm -f "$pidfile"
  else
    echo "[$region] no forwarding process found"
  fi
  tailscale serve --tcp="$port" off
}

_pgf_status_region() {
  local region="$1"
  local port pidfile pid

  [[ "$region" == "sa" ]] && region="us"
  port=$(_pgf_region_port "$region")
  pidfile="/tmp/pg-forward-${region}.pid"

  if [[ -f "$pidfile" ]]; then
    pid=$(/bin/cat "$pidfile")
    if kill -0 "$pid" 2>/dev/null; then
      printf '  \e[32m%-4s\e[0m  \e[32m● running\e[0m  localhost:%s  %s\n' "$region" "$port" "$pid"
      return 0
    fi
    /bin/rm -f "$pidfile"
  fi
  printf '  \e[31m%-4s\e[0m  \e[31m○ stopped\e[0m  %-15s %s\n' "$region" '-' '-'
}

pg-forward() {
  local action="${1:-start}"
  local region="${2:-}"
  local legacy_pid r failed

  case "$action" in
    start|stop)
      # kill legacy single-region forward from the old scheme
      if [[ -f /tmp/pg-forward.pid ]]; then
        legacy_pid=$(/bin/cat /tmp/pg-forward.pid 2>/dev/null)
        if kill -0 "$legacy_pid" 2>/dev/null; then
          kill "$legacy_pid" 2>/dev/null
          echo "[legacy forward stopped (PID: $legacy_pid)]"
        fi
        /bin/rm -f /tmp/pg-forward.pid
      fi
      ;;
  esac

  case "$action" in
    start)
      failed=0
      if [[ -z "$region" ]]; then
        for r in in eu jp us; do
          _pgf_start_region "$r" || failed=1
        done
      else
        _pgf_start_region "$region" || failed=1
      fi
      return "$failed"
      ;;

    stop)
      failed=0
      if [[ -z "$region" ]]; then
        for r in in eu jp us; do
          _pgf_stop_region "$r" || failed=1
        done
      else
        _pgf_stop_region "$region" || failed=1
      fi
      return "$failed"
      ;;

    status)
      echo "PostgreSQL port forwards:"
      printf '  \e[2mREGION  STATE      ADDRESS           PID\e[0m\n'
      if [[ -z "$region" ]]; then
        for r in in eu jp us; do
          _pgf_status_region "$r"
        done
      else
        _pgf_status_region "$region"
      fi
      ;;

    logs)
      if [[ -z "$region" ]]; then
        echo "Usage: pg-forward logs <region>"
        return 1
      fi
      [[ "$region" == "sa" ]] && region="us"
      if [[ -f "/tmp/pg-forward-${region}.log" ]]; then
        tail -f "/tmp/pg-forward-${region}.log"
      else
        echo "No forwarding logs for region: $region"
        return 1
      fi
      ;;

    *)
      echo "Usage: pg-forward {start [region]|stop [region]|status [region]|logs <region>}"
      return 1
      ;;
  esac
}



# Forward Doris SQL for regional clusters, shared on the tailnet.
_dof_region_port() {
  case "$1" in
    in) echo 19030 ;;
    eu) echo 19031 ;;
    jp) echo 19032 ;;
    us) echo 19033 ;;
    airgap) echo 19034 ;;
    *) return 1 ;;
  esac
}

_dof_region_config() {
  case "$1" in
    in|eu|jp|us) echo "$HOME/port-forward/simbian-prod-$1.yaml" ;;
    airgap) echo "$HOME/port-forward/airgap.yaml" ;;
    *) return 1 ;;
  esac
}

_dof_start_region() {
  local region="$1"
  local port kubeconfig service_name pidfile logfile pid attempt

  port=$(_dof_region_port "$region") || {
    echo "[$region] invalid region (use in, eu, jp, us, or airgap)"
    return 1
  }
  kubeconfig=$(_dof_region_config "$region")
  [[ -f "$kubeconfig" ]] || {
    echo "[$region] Kubernetes config not found: $kubeconfig"
    return 1
  }

  service_name=simbian-doris-fe-service
  pidfile="/tmp/do-forward-$region.pid"
  logfile="/tmp/do-forward-$region.log"

  if [[ -f "$pidfile" ]]; then
    pid=$(/bin/cat "$pidfile")
    if kill -0 "$pid" 2>/dev/null; then
      tshare "$port" || return 1
      echo "[$region] already running (localhost:$port, shared on tailnet, PID: $pid)"
      return 0
    fi
    /bin/rm -f "$pidfile"
  fi

  if lsof -ti tcp:"$port" -sTCP:LISTEN >/dev/null 2>&1; then
    echo "[$region] port $port already in use by another process; not starting"
    return 1
  fi

  nohup kubectl --kubeconfig="$kubeconfig" port-forward -n simbian \
    "svc/$service_name" "$port:9030" > "$logfile" 2>&1 < /dev/null &
  pid=$!
  disown %+
  echo "$pid" > "$pidfile"

  for attempt in {1..10}; do
    if grep -q "Forwarding from 127.0.0.1:$port" "$logfile" 2>/dev/null; then
      if tshare "$port"; then
        echo "[$region] Doris SQL forwarding started (localhost:$port, shared on tailnet, PID: $pid)"
        return 0
      fi
      break
    fi
    if ! kill -0 "$pid" 2>/dev/null; then
      break
    fi
    /bin/sleep 1
  done

  echo "[$region] failed to start:"
  /bin/sed 's/^/  /' "$logfile"
  kill "$pid" 2>/dev/null
  /bin/rm -f "$pidfile"
  tunshare "$port" >/dev/null 2>&1
  return 1
}

_dof_stop_region() {
  local region="$1"
  local port pidfile pid

  port=$(_dof_region_port "$region") || {
    echo "[$region] invalid region (use in, eu, jp, us, or airgap)"
    return 1
  }
  pidfile="/tmp/do-forward-$region.pid"
  if [[ -f "$pidfile" ]]; then
    pid=$(/bin/cat "$pidfile")
    if kill -0 "$pid" 2>/dev/null; then
      kill "$pid" 2>/dev/null
      echo "[$region] stopped"
    else
      echo "[$region] process was not running"
    fi
    /bin/rm -f "$pidfile"
  else
    echo "[$region] no forwarding process found"
  fi
  tunshare "$port"
}

_dof_status_region() {
  local region="$1"
  local port pidfile pid

  port=$(_dof_region_port "$region") || {
    echo "[$region] invalid region"
    return 1
  }
  pidfile="/tmp/do-forward-$region.pid"
  if [[ -f "$pidfile" ]]; then
    pid=$(/bin/cat "$pidfile")
    if kill -0 "$pid" 2>/dev/null; then
      printf '  \e[32m%-4s\e[0m  \e[32m● running\e[0m  localhost:%s  %s\n' "$region" "$port" "$pid"
      return 0
    fi
    /bin/rm -f "$pidfile"
  fi
  printf '  \e[31m%-4s\e[0m  \e[31m○ stopped\e[0m  %-15s %s\n' "$region" '-' '-'
}

do-forward() {
  local action="$1"
  local region="$2"
  local r failed
  [[ -n "$action" ]] || action=start

  case "$action" in
    start)
      failed=0
      if [[ -z "$region" ]]; then
        for r in in eu jp us airgap; do
          _dof_start_region "$r" || failed=1
        done
      else
        _dof_start_region "$region" || failed=1
      fi
      return "$failed"
      ;;
    stop)
      failed=0
      if [[ -z "$region" ]]; then
        for r in in eu jp us airgap; do
          _dof_stop_region "$r" || failed=1
        done
      else
        _dof_stop_region "$region" || failed=1
      fi
      return "$failed"
      ;;
    status)
      if [[ -z "$region" ]]; then
        echo "Doris SQL port forwards:"
        for r in in eu jp us airgap; do _dof_status_region "$r"; done
      else
        _dof_status_region "$region"
      fi
      ;;
    logs)
      if [[ -z "$region" ]]; then
        echo "Usage: do-forward logs <region>"
        return 1
      fi
      if [[ -f "/tmp/do-forward-$region.log" ]]; then
        tail -f "/tmp/do-forward-$region.log"
      else
        echo "No forwarding logs for region: $region"
        return 1
      fi
      ;;
    *)
      echo "Usage: do-forward {start [region]|stop [region]|status [region]|logs <region>}"
      return 1
      ;;
  esac
}

dimages() {
  nu -c '
    docker images --format "{{json .}}"
    | from json -o
    | insert Image {|r| $"($r.Repository):($r.Tag)"}
    | select Image Size Containers CreatedSince
    | table
  '
}

dps() {
  nu -c '
    docker ps --format "{{json .}}"
    | from json -o
    | each {|c|
        let name = ($c.Names | str replace "security_assistant-" "")
        let img = ($c.Image | str replace ":latest" "")

        {
          Name: (
            if (($name | str length) > 30) {
              ($name | str substring 0..28) + "…"
            } else {
              $name
            }
          ),
          Image: (
            if (($img | str length) > 30) {
              ($img | str substring 0..28) + "…"
            } else {
              $img
            }
          ),
          Status: $c.Status,
          Ports: (
            $c.Ports
            | split row ", "
            | str join "\n"
          )
        }
      }
    | sort-by Name
  '
}

# Tailscale TCP forwarding
tshare() {
    if [[ -z "$1" ]]; then
        echo "Usage: tshare <port>"
        return 1
    fi

    tailscale serve --bg --tcp="$1" "tcp://127.0.0.1:$1"
}

# Stop TCP forwarding
tunshare() {
    tailscale serve --tcp="$1" off
}

# Tailscale HTTPS forwarding
tsserve() {
    if [[ -z "$1" ]]; then
        echo "Usage: tsserve <port>"
        return 1
    fi

    tailscale serve --bg --https="$1" "http://127.0.0.1:$1"
}

# Stop HTTPS forwarding
tsstop() {
    tailscale serve --https="$1" off
}

# Tailscale HTTP forwarding
tshttp() {
    if [[ -z "$1" ]]; then
        echo "Usage: tshttp <port>"
        return 1
    fi

    tailscale serve --bg --http="$1" "http://127.0.0.1:$1"
}

# Stop HTTP forwarding
tshttpstop() {
    tailscale serve --http="$1" off
}

# Shortcuts
alias ts='tailscale'
alias tss='tailscale serve status'
alias tsreset='tailscale serve reset'
alias tsip='tailscale ip -4'
alias tsstatus='tailscale status'

# Get current machine's MagicDNS hostname
alias tsdns='tailscale status --json | jq -r ".Self.DNSName" | sed "s/\.$//"'
