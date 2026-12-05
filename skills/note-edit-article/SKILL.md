---
name: note-edit-article
description: Edit Japanese note article source drafts into public-ready note articles using the user's noteEdit conventions. Use when Codex is asked to turn an article idea, diary-derived draft, rough memo, source.md, or raw Japanese prose into a polished note post; when working in or around a noteEdit project; or when the user asks for note記事編集, 原案編集, 公開用note記事, or editing a draft before publishing.
---

# Note Article Edit

## Workflow

1. Locate and select the noteEdit project using `references/project.md` when paths or helper scripts matter: prioritize a project explicitly named by the user; otherwise use the current workspace when it is noteEdit, then a bundled `noteEdit/` directly under the workspace, with `D:\Codex\noteEdit` only as a fallback. If multiple candidates remain, ask before proceeding, then keep the selected project throughout.
2. Preserve the original source under `inputs/YYYY-MM-DD/source.md` when the user provides new source text or a source file has not yet been saved.
3. Read `references/editing-standard.md` before drafting or revising the article.
4. Produce only the article body unless the user asks for commentary. Put `# タイトル` at the top.
5. Save the edited article under `drafts/YYYY-MM-DD/記事タイトル.md` when working in the project.
6. Mention the saved source and draft paths in the final response.

## Editing Posture

- Transform events into structure, learning, and questions.
- Keep the writer's first-person concern when it helps the article feel grounded.
- Abstract identifying details for public safety.
- Avoid meta text, production notes, or explanations inside the article.

## Use Existing Project Material

If the selected noteEdit project contains `templates/edit_prompt.md` or `docs/operation_rules.md`, treat those files as the local source of truth and prefer them over this skill's summarized references.
