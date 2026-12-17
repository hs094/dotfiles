#!/usr/bin/env bash
set -euo pipefail

# macOS reads this before zsh starts; suppress its login notices during setup.
hushlogin="$HOME/.hushlogin"
if [[ ! -e "$hushlogin" && ! -L "$hushlogin" ]]; then
  : > "$hushlogin"
  printf 'Created %s to suppress login notices.\n' "$hushlogin"
fi
