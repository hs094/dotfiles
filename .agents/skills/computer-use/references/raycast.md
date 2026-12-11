# Raycast

## Observed on this Mac

- Raycast is a transient launcher: it may disappear when another app takes focus. The configured hotkey was **Command-Space**; confirm the current user's hotkey if it differs.
- To create a snippet, open the launcher, type `create snippet`, select **Create Snippet**, and press **Return**. Wait for the form. Opening the launcher alone or typing the query does not execute the command.
- The form observed contained **Snippet** body, **Name & Icon**, **Keyword**, and **Tags**. Its **Save Snippet** action showed Command-Return.
- From the body, Tab reached the name; the next Tab reached the icon picker, not the keyword. Escape and Tab behavior depends on current focus: inspect the resulting state before typing. An earlier attempt accidentally sent text to the icon picker and later dismissed the form.
- Raycast's transient window was not consistently discoverable by `find_roots`; absence from that list did not mean Raycast was uninstalled. A Settings window can be persistent, but activating it or switching focus can hide the launcher.
- AppleScript `System Events` keystrokes worked in some states, but targeting the process did not guarantee foreground focus. `click at` did not reliably focus the intended field, and script success did not prove delivery. Screenshot pixels and input coordinates must not be assumed to match. Check focus and visible UI after each transition.
- Searching inside the wrong command can launch unintended actions: one attempt triggered file indexing. Confirm launcher root and selected command before pressing Return.

## Safe snippet workflow

1. Inspect whether a matching snippet already exists before creating one, especially after an interrupted or uncertain save.
2. Open the launcher with the configured hotkey; search `create snippet`; confirm the highlighted command is **Create Snippet**; press Return. Verify the form and focused field.
3. Enter the exact requested body, name, and keyword. Inspect each field after input; don't guess the tab sequence. Avoid changing icon, tags, or other settings unless requested.
4. Use the visible **Save Snippet** action or its displayed shortcut only when fields are verified. Search snippets and inspect the saved entry to verify name, keyword, and complete body. If save or verification is uncertain, report that rather than claiming success or creating another copy.

Prior session reached the creation form and entered content, but did not verify a saved snippet. Treat its outcome as unknown; check for an existing entry before retrying.
