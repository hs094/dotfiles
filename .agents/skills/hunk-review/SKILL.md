---
name: hunk-review
description: Inspect and act on comments in live Hunk review sessions, guide interactive Hunk code reviews, and address review notes. Use whenever the user mentions Hunk, a Hunk review/session, review comments, or asks to fix notes from a diff review.
---

# Hunk review workflow

Use Hunk's session CLI; never run interactive `hunk diff`, `hunk show`, or other TUI commands directly. For the full command reference, read the bundled Hunk skill with `hunk skill path hunk-review` and follow it.

## Find and inspect the session

1. Get the current repository root (`git rev-parse --show-toplevel`).
2. Run `hunk session list --json`; match the live session by its `Repo` path. If there are multiple matches, use the session ID explicitly. If none exists, ask the user to open Hunk in that worktree.
3. To inspect what the user wrote, run `hunk session comment list --repo <root> --type user --json`. Do not confuse user comments with agent notes or AI sidecar notes.
4. Report comments with file path, line anchor, and exact text. Use `hunk session review --json` or `context --json` if needed to resolve anchors or understand focus. Add `--include-patch` only when source diff text is needed.

## When asked to fix comments

Treat the user's notes as requested changes. Read the relevant source and nearby callers/tests before editing; check every caller if changing a shared function. Implement only what the notes request, preserve existing error handling and compatibility where possible, and update directly affected tests. Run the narrowest meaningful verification. Do not mark, delete, or reply to Hunk comments unless asked.

If a note is ambiguous or would require a consequential/destructive change, clarify before editing. For any Hunk comment additions, navigate to the relevant location first; use `comment apply` for a batch and make the first agent note visible with `--focus`.

## Report

Summarize the comments found or the exact changes made, list verification results, and call out anything not checked. Never claim that comments were resolved in Hunk unless the user explicitly asked for that and the Hunk session was updated.
