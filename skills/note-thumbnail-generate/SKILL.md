---
name: note-thumbnail-generate
description: Generate a thumbnail image for a Japanese note article and save it into the noteEdit assets folder. Use when Codex is asked to create, generate, make, or produce a thumbnail image for a noteEdit draft; when a thumbnail_prompt.md exists and the user wants the actual image; or when the user says サムネ画像を作成, サムネを生成, note用サムネ作って, or thumbnail image generation.
---

# Note Thumbnail Generate

## Required Tool

Use the image generation capability for the actual bitmap image. This skill defines the noteEdit-specific prompt, safety, naming, and save-location requirements.

## Workflow

1. Locate and select the noteEdit project: prioritize a project explicitly named by the user; otherwise use the current workspace when it is noteEdit, then a bundled `noteEdit/` directly under the workspace, with `D:\Codex\noteEdit` only as a fallback. If multiple candidates remain, ask before proceeding, then keep the selected project throughout.
2. Locate the target draft and date folder.
3. Ensure a thumbnail prompt exists. If not, use `$note-publish-prep` or the local `scripts/create-thumbnail-prompt.ps1` helper to create `prompts/YYYY-MM-DD/thumbnail_prompt.md`.
4. Read `references/thumbnail-generation.md`.
5. Generate a 1280 x 670 thumbnail image from the article title/body or `thumbnail_prompt.md`.
6. Save the image under `assets/YYYY-MM-DD/` with a clear filename, preferably:
   - `thumbnail-1280x670.png` for the final image
   - `thumbnail-source.png` only for an intermediate/source image
7. Verify the saved file exists.
8. Use `$note-thumbnail-share` to paste the created image into the chat for visual confirmation.

## Image Requirements

- Use 1280 x 670.
- Use no text, or as little text as possible.
- Avoid real people, companies, customers, services, and logos that can be inferred.
- Prefer metaphorical illustrations that communicate the article theme at a glance.
- Make the composition readable in note list thumbnails.

## Output

Report:

- Source draft path
- Thumbnail prompt path
- Saved thumbnail image path
- Any manual review points
