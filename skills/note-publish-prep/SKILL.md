---
name: note-publish-prep
description: Prepare assets and transfer files for a Japanese note article after editing. Use when Codex is asked to create a note thumbnail prompt, organize thumbnail assets, create note_transfer.html, create note_body.md, run noteEdit publish preparation scripts, or perform pre-publication checks without actually publishing. For actual thumbnail image generation, hand off to $note-thumbnail-generate.
---

# Note Publish Prep

## Workflow

1. Locate the noteEdit project and draft path. Read `references/project.md` when path conventions matter.
2. Confirm the draft has `# タイトル` and public-safe body text.
3. Create a thumbnail prompt with the local helper when available:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\create-thumbnail-prompt.ps1 -DraftPath .\drafts\YYYY-MM-DD\記事タイトル.md
```

4. If the user asks for the actual thumbnail image, use `$note-thumbnail-generate` after creating the prompt.
5. Create transfer files with the local helper when available:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\create-note-transfer.ps1 -DraftPath .\drafts\YYYY-MM-DD\記事タイトル.md
```

6. Review `references/publish-checklist.md`.
7. Report created prompt, asset references, `note_transfer.html`, and `note_body.md` paths.

## Boundaries

- Do not publish to note.
- Do not press `公開に進む`.
- Leave publication scope, tags, final check, and public release to the user.
