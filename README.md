# note-article-workflow-skills

日本語のnote記事を原案から編集し、公開前チェック、転記準備、サムネ生成・表示、必要に応じたnote下書き保存まで進めるCodexスキル集です。

## 収録スキル

| スキル | 役割 |
| --- | --- |
| `note-article-workflow` | 一連の処理を順番に実行する入口 |
| `note-edit-article` | 原案を保存し、公開用の記事に編集 |
| `note-risk-review` | 個人特定・機密情報・表現の公開前チェック |
| `note-publish-prep` | サムネプロンプト、転記用HTML、本文バックアップを作成 |
| `note-thumbnail-generate` | サムネ画像を生成・保存 |
| `note-thumbnail-share` | 作成済みサムネをチャットに表示 |
| `note-draft-save` | 明示的な依頼がある場合にnoteへ下書き保存 |

`skills/` にスキル本体・参照資料・UI設定、`noteEdit/` にPowerShellスクリプト・テンプレート・運用ルールを収録しています。

## 導入

WindowsのPowerShellでリポジトリを取得します。

```powershell
git clone https://github.com/k-yumoto-ist/note-article-workflow-skills.git
Set-Location .\note-article-workflow-skills
```

`skills/` 配下の7フォルダを、利用中のCodexのスキルディレクトリへコピーしてください。既定のコピー先は `$env:USERPROFILE\.codex\skills`、`CODEX_HOME` を設定している場合はその配下の `skills` です。既存の同名スキルは必要に応じてバックアップし、差分を確認して更新してください。

記事作業には同梱の `noteEdit/` をワークスペースとして開くか、その内容を利用中のnoteEditプロジェクトへ取り込んでください。既存ファイルがある場合は差分を確認してください。スクリプトは配置先のnoteEditフォルダを基準に出力します。スキル内の `D:\Codex\noteEdit` は従来の配置場所です。別の場所では、依頼時に対象プロジェクトのパスを指定してください。

## 使い方

Codexに次のように依頼します。

```text
$note-article-workflow
この原案をnote記事に編集し、公開前チェックと転記準備まで進めて。
作業先は、このリポジトリのnoteEditフォルダ。
```

サムネ画像が必要な場合は「サムネ生成とチャット表示まで」、noteへ保存する場合は「note下書き保存まで」と依頼に含めてください。画像生成には利用環境の画像生成機能が必要です。

補助スクリプトの実行例は [noteEdit/README.md](noteEdit/README.md)、記事の編集基準は [運用ルール](noteEdit/docs/operation_rules.md) を参照してください。

## 動作条件と保存範囲

- 補助スクリプトはWindowsとPowerShellを前提にしています。
- note下書き保存はGoogle Chromeと、利用環境で許可されたブラウザ操作機能を使います。ログイン状態は各自の環境で用意してください。
- サムネアップロードを依頼する場合は、原稿のサムネパスが対象記事に使いたい画像を指していることを確認してください。
- noteの編集画面の変更によって自動保存が動かなくなる場合があります。その場合は転記用HTMLから手動で反映してください。
- 自動処理の範囲は下書き保存までです。公開操作は行いません。認証・CAPTCHA・二要素認証はユーザーが操作します。
- 原案・記事・生成画像・転記出力・Chromeプロファイルは同梱していません。`.gitignore` で作業データを除外しています。
- 生成物は日付ごとの固定名で保存されます。同日付で再実行すると前の生成物を置き換えるため、同日に複数記事を扱う場合は記事ごとに別のnoteEdit作業フォルダを使うか、生成前にバックアップしてください。

このリポジトリは既存のローカルスキルを収録したものです。noteEditの運用資料・編集用テンプレートは従来プロジェクトから、転記・サムネ・下書き保存スクリプトは現在の作業環境から取り込んでいます。配布用コピーでは作業先の選択ルールを揃え、転記HTMLへ埋め込むデータのエスケープとサムネのネットワークパス拒否を追加しています。
