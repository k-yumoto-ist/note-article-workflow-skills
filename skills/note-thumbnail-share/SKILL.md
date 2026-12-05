---
name: note-thumbnail-share
description: Find and paste created note thumbnail images into the chat using Markdown image syntax. Use when Codex is asked to show, paste, preview, display, or attach a generated thumbnail for a noteEdit article; when a thumbnail image exists under assets/YYYY-MM-DD; or when the user asks サムネ画像を貼り付けて, サムネを見せて, チャットに貼って, or thumbnail preview.
---

# Note Thumbnail Share

## Workflow

1. Locate and select the noteEdit project: prioritize a project explicitly named by the user; otherwise use the current workspace when it is noteEdit, then a bundled `noteEdit/` directly under the workspace, with `D:\Codex\noteEdit` only as a fallback. If multiple candidates remain, ask before proceeding, then keep the selected project throughout.
2. Locate the relevant article date from the draft, prompt, export, or user request.
3. Search `assets/YYYY-MM-DD/` for thumbnail image files. Prefer, in order:
   - `thumbnail-1280x670.png`
   - `thumbnail-source.png`
   - the newest `.png`, `.jpg`, `.jpeg`, or `.webp` file in that date folder
4. Verify the file exists before presenting it.
5. Paste the image in chat using Markdown image syntax with an absolute filesystem path.

## Markdown Format

Use forward slashes in the image path for reliable rendering:

```markdown
![サムネ](<selected-noteEdit-project>/assets/YYYY-MM-DD/thumbnail-1280x670.png)
```

Do not use `file://` URLs. Do not use relative paths.

## If No Image Exists

- Do not invent an image path.
- Report that no thumbnail image was found.
- If a thumbnail prompt exists, point to `prompts/YYYY-MM-DD/thumbnail_prompt.md`.
- If the user wants image generation, use the appropriate image generation workflow first, then return here to paste the created file.
