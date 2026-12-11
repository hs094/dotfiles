---
name: computer-use
description: Operate desktop applications through computer-use tools or accessibility automation. Use when the user asks to interact with an app UI, click, type, navigate a launcher, or perform a desktop workflow. Read the matching application reference before acting.
---

# Computer use

## App references

- Raycast: [references/raycast.md](references/raycast.md)

Add a focused reference when a new app workflow yields reusable, observed facts. Separate verified behavior from hypotheses; do not record private user data. Link each reference here.

## Workflow

1. Honor the user's requested interaction method. Otherwise prefer a reliable app-specific integration over UI automation. Check available tools with discovery; an installed Pi extension is not necessarily loaded in the current session.
2. For Pi computer use, discover `find_roots`, `observe_ui`, `search_ui`, `inspect_ui`, `act_ui`, and `wait_for` through codemode. Read the installed extension's README and `docs/usage.md` for the current API. If unavailable, report that distinction; do not claim the extension is absent. Restart/reload Pi if needed. Do not install or modify global configuration without appropriate authorization.
3. Discover the target, observe the current state, then act. Use refs and the owning state ID; consume the successor state returned by actions. Prefer semantic actions and explicit postconditions. Reobserve after external changes or uncertainty. Batch only steps whose targets and meaning are already established.
4. Before typing or pressing shortcuts, verify the target and focus. Observe after navigation, dropdowns, errors, and saves. Verify actual persisted results, including exact content, not merely a closed form. Never repeat a potentially successful create without checking for duplicates.
5. Treat screenshots and coordinates carefully: use fresh evidence, identify display scaling and coordinate space, and avoid blind clicks. Prefer accessibility refs. Never use broad accessibility-tree dumps when a scoped query suffices. Preserve clipboard contents if using clipboard input.
6. Stop when the UI is ambiguous, focus cannot be controlled, permissions are missing, or an action may have caused an unintended change. Report the evidence, attempted actions, and what is or is not verified. Ask for help rather than repeatedly sending speculative keystrokes.

On macOS, AppleScript/System Events can be a fallback if permitted and appropriate; verify actual foreground/focus and the result of each action. A successful script exit is not proof of UI delivery. Some launchers are transient overlays that disappear on focus changes. Avoid taking focus away between opening and interacting with them.

User data is persistent: do not alter unrelated settings, launch unintended commands, or overwrite existing entries. Avoid logging secrets or sensitive screenshots.
