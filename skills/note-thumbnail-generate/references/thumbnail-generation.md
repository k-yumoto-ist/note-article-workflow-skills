# Thumbnail Generation Rules

## Project paths

- Select the noteEdit project by prioritizing a project explicitly named by the user; otherwise use the current workspace when it is noteEdit, then a bundled `noteEdit/` directly under the workspace, with `D:\Codex\noteEdit` only as a fallback. If multiple candidates remain, ask before proceeding and keep the selected project throughout.
- Save generated thumbnails under `assets/YYYY-MM-DD/`.
- Use `prompts/YYYY-MM-DD/thumbnail_prompt.md` when available.

## Prompt constraints

The generated image should:

- Be 1280 x 670.
- Be an illustration, not a literal screenshot.
- Communicate the article theme through metaphor.
- Avoid readable text unless the user explicitly requests text.
- Avoid real people, customer/company identity, service logos, internal materials, and identifiable office scenes.
- Avoid dark, blurry, purely atmospheric visuals when the theme needs to be inspected quickly.

## Filename rules

- Use `thumbnail-1280x670.png` for the selected final image.
- If multiple variants are made, use `thumbnail-1280x670-v2.png`, `thumbnail-1280x670-v3.png`, etc.
- Keep source/intermediate images separate, such as `thumbnail-source.png`.

## After generation

Use `$note-thumbnail-share` to paste the saved image in chat. Include the absolute path so the user can inspect the exact file.
