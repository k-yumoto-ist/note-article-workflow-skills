# AGENTS.md

このディレクトリは、note記事の原案を編集し、サムネ準備とnote下書き保存まで行う作業場として扱う。

## 参照ルール

- 既存の原案編集ルールは `docs/operation_rules.md` を優先する。
- note転送、サムネ、Chromeでの下書き保存の仕組みは `D:\Codex\diary2note` 由来のものとして扱う。
- 仕組みを変える場合は、まず `README.md` と `docs/operation_rules.md` を更新する。

## 通常フロー

- 原案は `inputs/YYYY-MM-DD/source.md` に保存する。
- 編集用プロンプトは `scripts/create-edit-prompt.ps1` で作る。
- 編集済み記事は `drafts/YYYY-MM-DD/記事タイトル.md` に保存する。
- サムネプロンプトは `scripts/create-thumbnail-prompt.ps1` で作る。
- note反映用HTMLは `scripts/create-note-transfer.ps1` で作る。
- note下書き保存は `scripts/save-note-draft.ps1` で行う。

## 安全ルール

- noteで公開操作は行わない。
- `公開に進む` は押さない。
- 既存のnote編集タブや過去記事の編集URLには絶対に本文を流し込まない。
- `save-note-draft.ps1` が `EDITOR_NOT_FOUND` で止まった場合、補助スクリプトで既存タブを再利用してはいけない。
- note下書き保存は、新規投稿画面として検出された編集URLだけを対象にする。
- ログイン、reCAPTCHA、二要素認証、最終公開判断はユーザーに任せる。
- 実在の個人名、顧客名、社内会議名、部署名、未公開情報は公開本文から削るか抽象化する。
