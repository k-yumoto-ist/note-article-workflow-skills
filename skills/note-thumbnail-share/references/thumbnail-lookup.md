# Thumbnail Lookup Rules

## Project locations

- User-specified noteEdit project (highest priority)
- Current workspace when it is noteEdit
- Bundled `noteEdit/` directly under the workspace
- `D:\Codex\noteEdit` as a fallback candidate

If multiple candidates remain, ask before proceeding and keep the selected project throughout.

## Candidate folders

- `assets/YYYY-MM-DD/`
- If a draft path is provided, infer `YYYY-MM-DD` from `drafts/YYYY-MM-DD/`.
- If an export path is provided, infer `YYYY-MM-DD` from `exports/YYYY-MM-DD/`.
- If a prompt path is provided, infer `YYYY-MM-DD` from `prompts/YYYY-MM-DD/`.

## Candidate image priority

1. `thumbnail-1280x670.png`
2. `thumbnail-source.png`
3. Newest `.png`
4. Newest `.jpg` or `.jpeg`
5. Newest `.webp`

## Response

Include the image directly:

```markdown
![サムネ](<selected-noteEdit-project>/assets/YYYY-MM-DD/thumbnail-1280x670.png)
```

Then mention the source path briefly.
