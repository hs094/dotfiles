-- rex-github: the PR and issue panel (https://github.com/luongnv89/rex-extensions/tree/main/github)
dofile("/Users/hs094/.config/rex/rex-extensions/github/rex-github.lua")
rex.bind("cmd+shift+g", "github_panel")

-- rex-worktrees: host/repository/worktree sidebar
dofile("/Users/hs094/.config/rex/rex-extensions/worktrees/rex-worktrees.lua")
rex.bind("ctrl+alt+w", "worktree_sidebar")

-- >>> leaf >>>
-- Managed by `leaf rex install`; `leaf rex uninstall` removes it.
-- plugin: a0bc37c27a208a88
dofile("/Users/hs094/.config/rex/plugins/leaf/init.lua").setup({ bin = { "/opt/homebrew/bin/leaf" } })
-- open: idle classic
-- <<< leaf <<<
