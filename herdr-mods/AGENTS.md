# Herdr custom mods

Before changing Herdr behavior, read the generated `../herdr-app/AGENTS.md` and the relevant API declarations in `../herdr-app/herdr.d.ts` and `../herdr-app/gpui-kit.d.ts`. Herdr regenerates its app-level `AGENTS.md`; do not edit that generated file.

Custom mod and layout sources live here and may be symlinked into `../herdr-app/mods/` or `../herdr-app/layouts/`. Check symlinks and edit the canonical source rather than replacing the app-side link.

For mod changes, run `node --check` on edited JavaScript and `herdr-app check <mod-folder>`. A passing check does not replace runtime verification; avoid sending test keys to a user's active terminal or restarting Herdr without permission.
