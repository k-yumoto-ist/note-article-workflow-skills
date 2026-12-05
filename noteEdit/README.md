# noteEdit

note記事の原案を、公開前の文章に編集し、サムネ準備とnote下書き保存まで進めるための作業場です。

`D:\Codex\diary2note` の「サムネ生成プロンプト」「note転送ページ」「Chromeでの下書き保存」の仕組みを流用し、入口を日記ではなく記事原案にしています。

## 基本フロー

1. 原案を `inputs/YYYY-MM-DD/source.md` に保存する
2. `scripts/create-edit-prompt.ps1` で編集用プロンプトを作る
3. ChatGPTなどで編集し、完成原稿を `drafts/YYYY-MM-DD/記事タイトル.md` に保存する
4. `scripts/create-thumbnail-prompt.ps1` でサムネ生成用プロンプトを作る
5. 生成したサムネを `assets/YYYY-MM-DD/` に保存する
6. `scripts/create-note-transfer.ps1` で手動反映用HTMLを作る
7. 必要に応じて `scripts/save-note-draft.ps1` でnote下書き保存まで行う

## 使い方

```powershell
# リポジトリ直下から実行する場合
Set-Location .\noteEdit

powershell -ExecutionPolicy Bypass -File .\scripts\create-edit-prompt.ps1 `
  -SourcePath .\inputs\2026-06-04\source.md

powershell -ExecutionPolicy Bypass -File .\scripts\create-thumbnail-prompt.ps1 `
  -DraftPath .\drafts\2026-06-04\記事タイトル.md

powershell -ExecutionPolicy Bypass -File .\scripts\create-note-transfer.ps1 `
  -DraftPath .\drafts\2026-06-04\記事タイトル.md

powershell -ExecutionPolicy Bypass -File .\scripts\save-note-draft.ps1 `
  -DraftPath .\drafts\2026-06-04\記事タイトル.md
```

サムネもChrome経由でアップロードを試す場合は、次のようにします。

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\save-note-draft.ps1 `
  -DraftPath .\drafts\2026-06-04\記事タイトル.md `
  -UploadThumbnail
```

## ディレクトリ

- `inputs/YYYY-MM-DD/source.md`: 編集前の原案
- `prompts/YYYY-MM-DD/edit_prompt.md`: 原案編集用プロンプト
- `prompts/YYYY-MM-DD/thumbnail_prompt.md`: サムネ生成用プロンプト
- `drafts/YYYY-MM-DD/*.md`: noteに反映する編集済み記事
- `assets/YYYY-MM-DD/`: サムネ画像など
- `exports/YYYY-MM-DD/note_transfer.html`: 手動反映用ページ
- `exports/YYYY-MM-DD/note_body.md`: note本文バックアップ
- `docs/operation_rules.md`: 運用ルール
- `checklists/publish_checklist.md`: 公開前チェック

## note下書き保存の範囲

Codexが行うのは、note編集画面へのタイトルと本文入力、下書き保存までです。ログイン、reCAPTCHA、二要素認証、最終確認、公開操作はユーザーが行います。

## 生成物の保存

各スクリプトの生成物は日付ごとの固定名です。同日付で再実行すると既存の生成物を置き換えます。同日に複数記事を扱う場合は、記事ごとに別のnoteEdit作業フォルダを使うか、事前に生成物をバックアップしてください。サムネのメタ情報にはローカルのファイルパスを指定してください。
