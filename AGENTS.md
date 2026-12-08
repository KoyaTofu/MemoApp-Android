# AGENTS.md — MemoApp の AI 共通指示書

## プロジェクト概要
- シンプルなメモアプリ。テキストのメモを作る・見る・直す・消すことができ、メモを一覧で見られる
- テキストのメモの基本的な CRUD ( 作成・表示・編集・削除 ) と一覧表示を、シンプルな操作で使えるようにする
- パッケージは `com.example.memoapp`
- 使う技術：Kotlin / Jetpack Compose + Material3・Room・Navigation Compose・ViewModel + StateFlow・手書きの DI。理由は [docs/work/adr/T001_tech-stack.md](docs/work/adr/T001_tech-stack.md)。Room と Navigation Compose は、使う機能を作るときに足す ( はじめは依存に入っていない )
- 今の版は書類に写さず、元のファイルを見る。SDK ( minSdk・targetSdk ) は `app/build.gradle.kts`、ライブラリは `gradle/libs.versions.toml`。版はこの2つだけで管理する

## コマンド
| 目的 | PC ( PowerShell ) | Linux・クラウド ( bash ) |
|---|---|---|
| Android lint＋ktlint＋単体テスト ( 完了の前に必ず実行 ) | `powershell -ExecutionPolicy Bypass -File scripts\check.ps1` | `bash scripts/check.sh` |
| ktlint＋単体テスト ( Android lint を除く ) | 上に `-x lint` を付ける | 上に `-x lint` を付ける |
| 整形を自動で直す ( ktlint ) | `.\gradlew.bat ktlintFormat` | `./gradlew ktlintFormat` |

- 書類で `scripts\check.ps1` と書いたところは、Linux では `bash scripts/check.sh` に読み替える
- Java 21 と Android SDK の場所は、`check.ps1`・`check.sh` が自動で決める。`gradlew` を直接使うときは、`JAVA_HOME` ( Java 21 ) と `ANDROID_HOME` が要る。クラウドの準備は [docs/guide/cloud-setup.md](docs/guide/cloud-setup.md)

## どこに何があるか
| 知りたいこと | 書類 |
|---|---|
| 仕様と受け入れ条件 ( F番号 ) | [docs/app/requirements/spec.md](docs/app/requirements/spec.md) |
| 書類の置き場と番号 ( S・F・T番号 ) | [docs/README.md](docs/README.md) |
| 用語 | [docs/glossary.md](docs/glossary.md) |
| コードの書き方 ( 層・Compose・テスト名・禁止事項 ) | [docs/guide/coding.md](docs/guide/coding.md) |
| 書類の書き方・ファイル名 | 記載ルール [docs/guide/write-rules/](docs/guide/write-rules/) ( `docs/` と同じ階層。共通は `common.md` ) と、ひな形 [docs/guide/templates/](docs/guide/templates/) |
| 秘密情報・承認が要る操作・してはいけない操作 | [docs/guide/work-safety.md](docs/guide/work-safety.md) |
| `check.ps1` が失敗したときの扱い | [docs/guide/check-failures.md](docs/guide/check-failures.md) |
| タスクと進み具合 | [docs/work/tasks.md](docs/work/tasks.md)・[docs/work/progress.md](docs/work/progress.md) |

## 作業の進め方 ( 必ず守る )
工程は、要件定義 → シナリオテスト設計 → 画面設計 → 結合テスト設計 → 土台の製造 → 機能実装 → テスト実施 の順に進める ( `docs/work/tasks.md` の区分の順 )。
1つのタスクは、種類ごとに下の順で担当を替えて進める。担当の詳しい手順は `.claude/agents/` に、進行役 ( メインのセッション ) の役目は `CLAUDE.md` にある。

| 種類 | 流れ ( **太字**は開発者の承認 ) |
|---|---|
| 土台・環境整備 | 計画 ( planner ) → レビュー → **計画の承認** → テスト ( test-writer ) → 製造 ( implementer ) → レビュー → PR |
| 書類の工程 | 計画 ( planner ) → レビュー → **計画の承認** → 成果物 ( planner ) → レビュー → **成果物の承認** → PR |
| 機能実装 | -1 設計書 ( planner ) → レビュー → **承認** → -2 単体テスト設計とテスト ( test-writer ) → レビュー → **承認** → -3 製造 ( implementer ) → レビュー → **承認** → PR |

- どの種類も、最初に進行役が `main` から作業ブランチを作る。最後に実装担当が `scripts\check.ps1` を流し直し、「完了」を付けて PR を作る。開発者が PR をスカッシュマージする
- 次に進む条件は次のとおり
  - レビューの後：指摘が解決した
  - 承認の後：報告 ( `docs/work/reports/` ) の「承認の記録」に日付が入っている。計画なら、計画の「状態」も「承認済み」
  - テストの後：コンパイルが通り、新しいテストが失敗する
  - 製造の後：`scripts\check.ps1` が通る

### 機能実装のタスク ( 枝番 )
- 1つの機能を3つの枝番 ( -1 設計・-2 単体テスト設計とテストのコード・-3 製造 ) に分け、枝番ごとに開発者が承認する
- 設計書は -2・-3 の途中でも直してよい。直したら報告の「計画とのずれ」に書き、その枝番の承認のときに変えた箇所を添える

### 書類の工程のタスク
- 要件定義・シナリオテスト設計・画面設計・結合テスト設計が当たる。計画と成果物を、それぞれ開発者が承認する

### どのタスクにも共通の決まり
- 承認されるまで、次の作業を始めない。承認の後に計画・設計書・成果物を直したら、変えた箇所を添えて承認を取り直す
- 書類を編集する前に、その書類の記載ルールと `docs/guide/write-rules/common.md` を必ず読む
- 担当は自分の範囲だけを行う。範囲外の問題を見つけたら、直さずに報告する
- レビューの指摘は、書いた担当に戻して直させ、レビュー担当がもう一度確かめる。2往復しても解決しなければ開発者に相談する
- 状態が変わったら、変えた担当が `docs/work/progress.md` の WBS を書き換える ( 書き方は `docs/guide/write-rules/work/progress.md` )
- 仕様 ( `spec.md` ) を変えるのは開発者だけ。要件定義のほかの書類は、AI が案を書き、開発者の承認で確定する
- 迷ったら推測で進めず質問する
- 設計判断をしたら、ひな形 `docs/guide/templates/adr.md` から ADR を足す

## git と PR
| 決まり | 内容 |
|---|---|
| ブランチと PR の単位 | 機能実装は機能ごとに1つ ( 3つの枝番で共有する )。ほかはタスクごとに1つ |
| 作業ブランチの名前 | 機能実装は `feature/<機能の T番号>_<設計書の名前の部分>` ( 例：`feature/T010_item-list` )。ほかは `feature/<計画と同じ名前>` ( 例：`feature/T008_domain-model` ) |
| コミットのメッセージ | 機能実装では、枝番で始める ( 例：`T010-2: 一覧の単体テストを書く` ) |
| push | 作業ブランチへの push はいつでもよい ( セーブポイント )。前に、差分に個人情報がないか確かめる ( `work-safety.md` の「公開リポジトリのルール」 ) |
| PR の作成 | `scripts\check.ps1` が通り、レビューが終わった後。機能実装では -3 の承認の後、書類の工程では成果物の承認の後。下書きの PR は作らない |
| マージ | すべての PR を開発者がスカッシュマージする |

- `main` への直接のコミット・マージ・push・force push はしない ( 開発者が行う )
