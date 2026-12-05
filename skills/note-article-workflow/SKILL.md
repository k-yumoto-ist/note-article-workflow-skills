---
name: note-article-workflow
description: Orchestrate the full Japanese note article workflow using the user's noteEdit skills in order. Use when Codex is asked to run the whole note記事編集 flow, 一連の流れ, note記事作成から転記準備まで, 原案からnote下書きまで, サムネ生成まで, サムネ表示まで, or to coordinate editing, risk review, publish preparation, thumbnail generation, thumbnail sharing, and optional note draft saving.
---

# Note Article Workflow

## Workflow

Run the component skills in this order:

1. Use `$note-edit-article` to preserve the source and edit it into a public-ready note article.
2. Use `$note-risk-review` to check the edited draft for public disclosure, identification, confidentiality, criticism, and tone risks.
3. If risk review finds issues, revise the draft and run `$note-risk-review` again on the revised text.
4. Use `$note-publish-prep` to create the thumbnail prompt, note transfer HTML, note body backup, and pre-publication checklist items.
5. Use `$note-thumbnail-generate` when the user asks for an actual thumbnail image, not only a thumbnail prompt.
6. Use `$note-thumbnail-share` after a thumbnail image has been created or found, so the image is pasted into the chat for visual confirmation.
7. Use `$note-draft-save` only when the user explicitly asks for note draft saving or the request clearly includes 下書き保存.

## Operating Rules

- Read `references/workflow.md` when deciding what to do next.
- Use the selected noteEdit project's scripts and operation rules when available. Select the project by prioritizing an explicitly named project; otherwise use the current workspace when it is noteEdit, then a bundled `noteEdit/` directly under the workspace, with `D:\Codex\noteEdit` only as a fallback. If multiple candidates remain, ask before proceeding and keep the selected project throughout the workflow.
- Do not publish to note.
- Do not press `公開に進む`.
- Stop for user action on login, reCAPTCHA, two-factor authentication, unexpected note editor states, or final publication decisions.
- In the final response, report each completed stage and the created files.

## When Scope Is Ambiguous

If the user asks for the whole flow but does not explicitly mention note draft saving, stop after `$note-publish-prep`, `$note-thumbnail-generate` when an actual image was requested, and `$note-thumbnail-share` when a thumbnail image exists. Tell the user the draft-save step is ready but was not run because it can operate on note through Chrome.
