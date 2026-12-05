# Full noteEdit Workflow

## Stage 1: Edit

Invoke or follow `$note-edit-article`.

Expected outputs:

- `inputs/YYYY-MM-DD/source.md`
- `drafts/YYYY-MM-DD/記事タイトル.md`

## Stage 2: Risk review

Invoke or follow `$note-risk-review`.

If issues are found:

- Edit the risky passages.
- Preserve the writer's voice.
- Re-run the risk review before continuing.

## Stage 3: Publish preparation

Invoke or follow `$note-publish-prep`.

Expected outputs:

- `prompts/YYYY-MM-DD/thumbnail_prompt.md`
- `exports/YYYY-MM-DD/note_transfer.html`
- `exports/YYYY-MM-DD/note_body.md`

## Stage 4: Thumbnail generation

Invoke or follow `$note-thumbnail-generate` when the user asks for the actual thumbnail image.

Expected output:

- `assets/YYYY-MM-DD/thumbnail-1280x670.png`

If the user only asks for preparation, creating `thumbnail_prompt.md` is enough.

## Stage 5: Thumbnail share

Invoke or follow `$note-thumbnail-share` when a thumbnail image exists.

Expected output:

- A Markdown image embed in the chat using the absolute thumbnail path.

If no image exists, report the missing image and point to the thumbnail prompt.

## Stage 6: Optional draft save

Invoke or follow `$note-draft-save` only when explicitly requested.

Expected output:

- A note draft URL, when the automation reaches draft save successfully.

## Never do

- Do not publish.
- Do not press `公開に進む`.
- Do not reuse existing note edit URLs.
- Do not work around `EDITOR_NOT_FOUND` with alternate browser manipulation.
