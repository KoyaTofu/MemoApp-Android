# MemoApp

テキストのメモを作る・見る・直す・消すことができ、一覧で見返せるシンプルなメモアプリ。

## 機能
- メモの一覧表示 ( 更新日時の新しい順 )
- メモの作成・表示・編集・削除 ( 削除の前に確認する )

機能と受け入れ条件の詳しい内容は [docs/app/requirements/spec.md](docs/app/requirements/spec.md) にある。

## 対象
- 利用者：開発者本人
- 言語：日本語
- 端末：Android 10 以降

## 使う技術
- Kotlin / Jetpack Compose + Material3
- Room ( 端末内の SQLite に保存 )・Navigation Compose・ViewModel + StateFlow・手書きの DI
- 理由は [docs/work/adr/T001_tech-stack.md](docs/work/adr/T001_tech-stack.md) にある
- 版は `app/build.gradle.kts` ( SDK ) と `gradle/libs.versions.toml` ( ライブラリ ) にある

## 必要なもの
| 場所 | 必要なもの |
|---|---|
| PC ( Windows ) | Android Studio ( 付属の Java 21 と Android SDK を使う )・PowerShell・git |
| クラウド ( Linux ) | Java 21・Android SDK ( 入れ方は [docs/guide/cloud-setup.md](docs/guide/cloud-setup.md) ) |

## 確かめ方
Android lint・ktlint・単体テスト ( Robolectric ) をまとめて流す。

PC ( PowerShell ) では次を実行する。

```powershell
powershell -ExecutionPolicy Bypass -File scripts\check.ps1
```

Linux・クラウド ( bash ) では次を実行する。

```bash
bash scripts/check.sh
```

- 初回は SDK・Gradle・ライブラリの取得で時間がかかる
- 失敗したときの扱いは [docs/guide/check-failures.md](docs/guide/check-failures.md) にある

## 中身
| 場所 | 中身 |
|---|---|
| `app/` | アプリのコードとテスト |
| `scripts/` | 確認のスクリプト ( `check.ps1`・`check.sh` ) と、クラウドで Android SDK を入れるスクリプト |
| `AGENTS.md`・`CLAUDE.md`・`.claude/agents/` | AI 向けの指示書と、4つの担当 ( 計画・レビュー・テスト・実装 ) |
| `docs/` | 要件・設計・テスト設計・作業の書類。構成は [docs/README.md](docs/README.md) |

## 進め方
- 作業の進め方は [AGENTS.md](AGENTS.md) にある
- タスクと進み具合は [docs/work/tasks.md](docs/work/tasks.md)・[docs/work/progress.md](docs/work/progress.md) にある
