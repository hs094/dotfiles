# Git and Worktrunk

## Git conventions

- URL shortcuts: `gh:` → `git@github.com:`, `hs:` → `git@github.com:hs094/`, `tai:` → `git@github.com:Tailored-AI-Hub/`
- `push.autoSetupRemote=true`, `pull.rebase=true`, `fetch.prune=true`, `rerere.enabled=true`
- `merge.conflictStyle=zdiff3`, `diff.algorithm=histogram`, pager = delta
- `commit-at <date> <msg>` — amend author/committer dates
- `prune-gone` — delete branches whose upstream is gone

## Worktrunk

Primary worktree workflow: `wsc <branch>` → work → `wm`.

The post-start hook auto-copies `.env*` and `.python-version` to new worktrees. `wsx claude <branch>` creates a worktree and launches Claude Code inside it.
