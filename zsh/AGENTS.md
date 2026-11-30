# Shell and aliases

## Load order and mode

`.zshrc` sources `zsh/*.zsh` in this order: `export.zsh → custom.zsh → bindkeys.zsh → hooks.zsh → utils.zsh → aliases.zsh → plugins.zsh → cleanup.zsh`.

Vi mode is enabled with `bindkey -v` and `KEYTIMEOUT=10`. Plugin management uses zinit; do not assume oh-my-zsh is installed.

## Alias documentation

`aliases.zsh` is the alias documentation. Add new aliases to the `mh` (my help) system:

- `mh` — top-level menu
- `mh docker` / `dsvc` — Docker service wrappers (dozzle, n8n, metabase, infisical, …)
- `mh lazy` / `lsvc` — lazy-toolkit TUIs (lg, ld, lssh, lsql, ...)
- `mh wt` / `wth` — worktrunk aliases (ws, wsc, wsx, wl, wm, wr)
- `mh agent` / `codh` — coding-agent aliases (oc=opencode, co=codex, cc=claude, ...)

Use `mh` to browse, then `mh <submenu>` for details.

## Key zsh features

- `cd` → `z` (zoxide); `ls` → `eza --no-filesize --icons`.
- `cat` → `bat`; `diff` → `difft`; `htop` → `btop`; `rm` → `trash`.
- `hooks.zsh` auto-activates `.venv` or `venv` on directory changes and switches Node versions from `.nvmrc`.
- FZF is integrated across shell workflows. See `bindkeys.zsh` for `^X*` shortcuts such as `^Xgc` (git commit skeleton) and `^Xgd` (diff vs main).

## Known config-name pitfall

`.zshrc` references `export.zsh` (no trailing s). The `eexport` alias points to `exports.zsh`, which does not exist; the file is `export.zsh`. Other config-edit aliases include `ealias`, `ecustom`, `ezshrc`, and `eghost`.
