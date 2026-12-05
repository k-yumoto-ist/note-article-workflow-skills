# noteEdit Project Reference

## Locate the project

- Prioritize a noteEdit project explicitly named by the user.
- If none is specified, use the current workspace when it is noteEdit, then a bundled `noteEdit/` directly under the workspace.
- Use `D:\Codex\noteEdit` only as a fallback candidate. If multiple candidates remain, ask before proceeding and keep the selected project throughout.

## Standard layout

- `inputs/YYYY-MM-DD/source.md`: original source text, preserved without destructive edits
- `prompts/YYYY-MM-DD/edit_prompt.md`: generated editing prompt
- `prompts/YYYY-MM-DD/thumbnail_prompt.md`: generated thumbnail prompt
- `drafts/YYYY-MM-DD/*.md`: edited note articles
- `assets/YYYY-MM-DD/`: thumbnail images and related assets
- `exports/YYYY-MM-DD/note_transfer.html`: manual transfer page
- `exports/YYYY-MM-DD/note_body.md`: note body backup
- `docs/operation_rules.md`: local operation rules
- `checklists/publish_checklist.md`: pre-publish checklist

## Existing helper scripts

Run from the noteEdit project root when available:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\create-edit-prompt.ps1 -SourcePath .\inputs\YYYY-MM-DD\source.md
powershell -ExecutionPolicy Bypass -File .\scripts\create-thumbnail-prompt.ps1 -DraftPath .\drafts\YYYY-MM-DD\記事タイトル.md
powershell -ExecutionPolicy Bypass -File .\scripts\create-note-transfer.ps1 -DraftPath .\drafts\YYYY-MM-DD\記事タイトル.md
powershell -ExecutionPolicy Bypass -File .\scripts\save-note-draft.ps1 -DraftPath .\drafts\YYYY-MM-DD\記事タイトル.md
```

## Safety rules

- Do not perform note publish operations.
- Do not press `公開に進む`, publish, or post externally.
- Save note drafts only when the user explicitly asks or the request clearly includes draft saving.
- Stop and wait for user action on login, reCAPTCHA, two-factor authentication, or final publication decisions.
- Remove or abstract real personal names, customer names, internal meeting names, department names, and unpublished information from public article text.
