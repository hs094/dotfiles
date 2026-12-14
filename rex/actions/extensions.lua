local home = os.getenv("HOME") or ""

-- rex-github: the PR and issue panel (https://github.com/luongnv89/rex-extensions/tree/main/github)
dofile(home .. "/.config/rex/rex-extensions/github/rex-github.lua")
rex.bind("cmd+shift+g", "github_panel")

-- rex-worktrees: host/repository/worktree sidebar
dofile(home .. "/.config/rex/rex-extensions/worktrees/rex-worktrees.lua")
rex.bind("ctrl+alt+w", "worktree_sidebar")

-- >>> leaf >>>
-- Managed by `leaf rex install`; `leaf rex uninstall` removes it.
-- plugin: a0bc37c27a208a88
dofile(home .. "/.config/rex/plugins/leaf/init.lua").setup()
-- open: idle classic
-- <<< leaf <<<
