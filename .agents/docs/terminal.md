# Terminal tools

## tmux

Prefix: `C-a` (not `C-b`). `C-a C-a` sends literal `C-a`.

- `C-a |` / `C-a -` — horizontal / vertical split
- `C-a hjkl` — resize pane (repeatable)
- `M-h` / `M-l` — previous / next window (no prefix)
- `C-a p` — floating window (floax); `C-a o` — session manager (sessionx)
- In vi copy mode, `C-a [`, then `v` to select and `y` to yank
- TPM plugins: yank, resurrect, continuum, thumbs, sessionx, floax, vim-tmux-navigator

## Ghostty

- Theme: Catppuccin Mocha, 90% opacity
- Font: JetBrains Mono Nerd Font 15pt, `macos-option-as-alt=true`
- Split navigation: `cmd+s+j/k/h/l`
- Window: 180×45, `window-decoration=none`, `macos-titlebar-style=hidden`
