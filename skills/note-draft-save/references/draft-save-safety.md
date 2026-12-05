# note Draft Save Safety

Use the local `scripts/save-note-draft.ps1` helper only for draft creation.

## Allowed

- Open a new note editor and input title/body.
- Save as a draft.
- Optionally attempt thumbnail upload only when requested.

## Forbidden

- Do not press `公開に進む`.
- Do not publish.
- Do not externally post or syndicate.
- Do not inject content into an existing `https://editor.note.com/notes/.../edit/` tab.
- Do not reuse old edit URLs.
- Do not continue with alternate CDP/manual scripts after `EDITOR_NOT_FOUND`; stop and report.

## Stop conditions

Stop and ask the user to act when login, reCAPTCHA, two-factor authentication, unexpected editor state, or final confirmation appears.
## Transient editor detection failures

When the helper returns `title/editor not found` on `https://editor.note.com/new`, the page was opened but the title or body editor selector was not detected. It is acceptable to rerun the same helper once or on explicit user request, because no existing draft edit URL is reused and no content has been saved. If it repeats, stop and investigate selector/wait logic instead of using ad hoc browser injection.

