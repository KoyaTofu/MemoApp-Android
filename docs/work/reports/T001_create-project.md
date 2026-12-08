# 報告 T001_create-project：開発を始められる状態にする

- 対象のタスク：`docs/work/tasks.md` の T001
- 計画・設計書：なし ( T001 は計画を持たない )
- PR：なし ( 最初のコミット。作業ブランチ `claude/nice-feynman-m4tju6` )

## 承認の記録
| 日付 | 承認したもの ( 計画・成果物・枝番 -1〜-3 ) | 承認の後に変えた箇所 |
|---|---|---|
| — | なし ( T001 は計画と成果物の承認を持たない ) | — |

## 確認の結果
| 項目 ( 受け入れ条件・V-1 など ) | 結果 | 確かめたこと |
|---|---|---|
| テンプレートの複製 | 成功 | `KoyaTofu/android-app-template` を、AppName `MemoApp`・PackageName `com.example.memoapp` で複製した。`new-app.ps1`・`README.md`・`.git` はコピーしていない |
| 目印の置き換え | 成功 | `{{APP_NAME}}`・`{{PACKAGE_NAME}}`・`{{PACKAGE_PATH}}` が残っていない |
| 実行権限 | 成功 | `gradlew`・`scripts/check.sh`・`scripts/setup-android-sdk.sh` を git で実行可能 ( `100755` ) にした |
| Android SDK の導入 | 成功 | `bash scripts/setup-android-sdk.sh` で `build-tools;36.0.0`・`platforms;android-37.0` を `/opt/android-sdk` に入れた |
| `bash scripts/check.sh` | 成功 | 終了コード 0 ( `BUILD SUCCESSFUL` )。`MainActivityTest` が通った |
| クラウド環境の設定 | 済み | 環境「MemoApp」の許可する宛先に `dl.google.com` を足し、`docs/guide/cloud-setup.md` のセットアップスクリプトを登録した |

## 計画とのずれ
- `new-app.ps1` は Windows の PowerShell 用のため、同じ処理 ( コピー・フォルダー名の置き換え・目印の置き換え・置き換え漏れの確認 ) をクラウド ( Linux ) の bash で行った
- 1回目の `check.sh` は Maven Central の一時的な制限 ( HTTP 429 ) で失敗した。流し直して通った
- 最初のコミットは `main` ではなく作業ブランチ `claude/nice-feynman-m4tju6` にした。`main` への取り込みは開発者が行う
- 登録したセットアップスクリプトが新しいセッションで動くかは、まだ確かめていない ( 同じ内容を手で流して動くことは確かめた )

## できたこと
- テンプレートから MemoApp のプロジェクトを作り、クラウドで `bash scripts/check.sh` が通る状態にした
- `AGENTS.md` の「プロジェクト概要」を書いた
- T002 の範囲を先に書いた：`docs/app/requirements/spec.md` の目的・対象・データ・機能 ( F1〜F4 ) を書いた。「範囲外」は `TODO ( 要確認 )` で残している
