---
name: note-draft-save
description: Safely save prepared Japanese note articles as note drafts using the user's noteEdit Chrome automation. Use only when the user explicitly asks to save a note draft, 下書き保存, note反映, note転送, or run save-note-draft.ps1; includes safety rules for login, reCAPTCHA, existing editor tabs, and never publishing.
---

# Note Draft Save

## Required Reading

Read `references/draft-save-safety.md` before running automation.

## Workflow

1. Locate the noteEdit project and the target draft file. Read `references/project.md` for path conventions.
2. Verify the request explicitly includes note draft saving. If not, prepare transfer files instead and stop.
3. Ensure the draft is a public-ready article with `# タイトル`.
4. Run from the noteEdit project root:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\save-note-draft.ps1 -DraftPath .\drafts\YYYY-MM-DD\記事タイトル.md
```

5. Use `-UploadThumbnail` only when the user asks to attempt thumbnail upload:

   Resolve the thumbnail path first and verify that it is the image intended for this article. Do not upload an unrelated local file named by source metadata.

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\save-note-draft.ps1 -DraftPath .\drafts\YYYY-MM-DD\記事タイトル.md -UploadThumbnail
```

6. Stop for user action on authentication, CAPTCHA, two-factor authentication, unexpected editor states, or any final publication prompt.
7. Report the saved draft URL when available and list what the user must manually confirm.

## Hard Boundary

Never publish. Never press `公開に進む`. Never reuse an existing note edit URL as the target.
## Retry Guidance

- If `save-note-draft.ps1` reaches `https://editor.note.com/new` but fails with `title/editor not found`, treat it as a transient editor-detection or page-initialization failure unless authentication/CAPTCHA is visible.
- A clean rerun of the same helper is allowed when no draft URL was created. Do not use alternate CDP/manual DOM injection against the existing editor tab.
- If the same `title/editor not found` failure repeats, stop and report the error with the URL/title payload so the script selectors or wait logic can be reviewed.

