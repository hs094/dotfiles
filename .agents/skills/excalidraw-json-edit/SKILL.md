---
name: excalidraw-json-edit
description: Safely inspect and directly edit existing Excalidraw .excalidraw JSON documents. Use when an agent needs to describe, add, update, remove, connect, or reposition diagram elements in a file, especially while collaborating with the live Herdr Excalidraw renderer.
---

# Edit Excalidraw JSON safely

Edit the user's existing `.excalidraw` document. Do not create a replacement editor, redraw unrelated content, or rewrite the document from a partial representation.

## Find and identify the target

1. Find the document from the user's explicit path or the active task context. Do not guess between multiple drawings. If the target cannot be established, ask.
2. Read the complete file and parse it as JSON. Confirm it is an Excalidraw document (normally `type: "excalidraw"` and an `elements` array). Summarize its current contents before substantial edits.
3. Record a baseline (at least the exact source text or a cryptographic hash) immediately before planning changes. Note the document path and element IDs relevant to the edit.

## Preserve the document

- Make the smallest targeted change. Preserve `appState`, `files`, `source`, unknown top-level fields, and all unrelated element properties.
- Keep existing element IDs stable. Assign every new element a unique ID; do not use array indexes as IDs.
- Preserve Excalidraw element fields and defaults. When possible, create elements using the installed project's Excalidraw helpers rather than hand-inventing schema. Respect element types (for example rectangle, ellipse, text, arrow, line, freedraw) and their geometry.
- Keep relationships consistent. When creating or changing arrows, update bindings and bound-element references coherently; do not leave references to deleted or nonexistent IDs. Container text must keep its `containerId` and corresponding `boundElements` relationship.
- Remove elements by deleting them from the persisted document only when that is the intended operation. Do not silently drop elements marked `isDeleted` or alter grouping, frames, image data, or custom metadata as a cleanup step.
- Preserve image/file payloads in `files`; do not strip large data URLs.

## Collaborate without clobbering live edits

The live renderer may save while the agent is working.

1. Before writing, re-read the file and compare it to the baseline.
2. If it changed, **do not overwrite it**. Inspect the new version, identify the user's concurrent edits, and reapply only the agent's intended changes to that latest version. If changes overlap or cannot be merged confidently, stop and ask.
3. Write atomically where supported (temporary file in the same directory followed by rename). Re-read after writing to verify the result. Avoid holding a stale full-document snapshot across a long design iteration.
4. Do not edit the file while the user is actively making changes if the renderer's persistence mechanism provides a compare-and-write API; use that API. If it does not, coordinate a quiet moment and perform the immediate pre-write comparison above. Never claim this prevents every race unless the write is truly conditional/atomic against the same version.
5. After writing, allow the renderer's file watcher to reload the document. Do not make a second copy and point the GUI at it unless asked.

## Validate and report

- Parse the final file as JSON and validate the Excalidraw envelope and element IDs.
- Check references (arrows, text containers, groups/frames where applicable), element types, and finite geometry values. Report pre-existing anomalies separately; do not "repair" unrelated content silently.
- Review a focused diff against the latest baseline. Confirm only the intended elements and required relationship metadata changed.
- For visual or substantial changes, inspect a screenshot of the actual running GUI when available. JSON validity is not visual verification. Identify clipping, overlap, awkward spacing, and connectors crossing nodes; make targeted corrections and inspect again.
- Report the file path, summary of changed elements, validation performed, and any visual or concurrency checks that could not be performed.
