# CLAUDE.md

## 1. プロジェクトの概要
自分用の Android メモアプリ「MemoApp」。開発者本人が日常で使うために作る。
何を作るか（機能・画面・作らないもの）は `docs/product.md` に書いてある。

## 2. 技術スタック
- 言語: Kotlin
- UI: Jetpack Compose + Material 3（版は Compose BOM で合わせる）
- 画面遷移: Navigation 3
- データ保存: Room 3（端末の中だけ。Room 2.x の書き方を使わない）
- 設計: 画面ごとに ViewModel + UiState（StateFlow）、データは MemoRepository 1つ。ドメイン層（UseCase）は作らず、決まりは純粋な関数として MemoRules 1か所にまとめる（500行を超えそうなら UseCase に移る）
- 依存性注入: 手動 DI（AppContainer 1つ）。Hilt・Koin は使わない
- 非同期処理: コルーチン + Flow
- SDK: minSdk 29、compileSdk・targetSdk 37
- ビルド: Kotlin DSL、version catalog（版は libs.versions.toml にだけ書く）、:app だけ、KSP。デバッグ版だけ
- テスト: JUnit4 + kotlinx-coroutines-test。現在時刻は Clock で差し替える
- lint・整形: Android Lint + ktlint
- 自動削除: アプリが前面に出るたびに、削除から7日たったメモを消す（WorkManager は使わない）
- 自動バックアップ: 切る
- CI: GitHub Actions（プルリクエストのたびにビルド・テスト・lint）

詳しい理由は `docs/tech-stack.md` を見る。

## 3. よく使うコマンド
ToDo: ビルド・テスト・lint のコマンドが決まったら書く

## 4. フォルダ構成
- `docs/product.md`: 何を作るか
- `docs/architecture.md`: 全体の構成（層、パッケージ、データの持ち方、画面遷移の組み方、テスト）と、その理由
- `docs/mockups/`: 画面のモックアップ（SVG）
- `docs/prototype/`: 画面の移動を確かめる試作品（GitHub Pages で公開）

ToDo: アプリのコードを置いたら追記する

## 5. コードに関する決まり
設計の方針・コーディング規約・テストの方針は `.claude/rules/` に置き、対象のファイルを扱うときだけ読み込まれるようにする。
- `architecture.md`: 層と依存の向き、パッケージ、決まりの置き場所、名前の付け方
- `new-apis.md`: Room 3 と Navigation 3 の今の書き方。`testing.md`: テストの決まり
- 理由は `docs/architecture.md` に書く。

## 6. GitHub の運用
- main ブランチへ直接 push しない。
- 変更は作業ブランチにコミットし、main へのプルリクエストとして出す。
- プルリクエストのマージは開発者が行う。Claude はマージしないし、自動マージも設定しない。

## 7. 進め方
進捗の管理と開発者とのやり取りは統括が受け持つ。調査・計画、作業、検証は `.claude/agents/` のエージェントに任せる。

1. 計画: planner が調べて計画を作る。統括がそれを `docs/plans/` に保存し、開発者に示す。
2. 承認: 開発者の承認を得てから始める。
3. 作業: implementer が、承認された範囲だけを行う。計画にない判断が出たら、止めて統括に返す。統括が開発者に確認する。リポジトリの外を操作するときも、先に確認する。
4. 検証: verifier が、計画の完了条件どおりかを確かめる。問題があれば 3 に戻る。
5. 報告: 統括が、したこと・確かめたこと・残ったことを伝え、計画の状態を更新して、次の指示を待つ。

小さな作業（文書の誤字や表現の修正など、動作に関わらない数行の変更）は、統括が直接行う。その場合も、1 の段階で「小さな作業として直接行う」と示し、承認を得る。

この手順で問題が起きたら、手順の直し方を開発者に提案する。

## 8. 用語
`docs/product.md` の「7. 用語」に従う。文書でもコードのコメントでも、同じ言葉を使う。
- 開発者: このプロジェクトを進め、承認やマージを行う人
- 統括: 開発者とやり取りし、エージェントに作業を任せ、進捗を管理する Claude（会話の相手）

## 9. 禁止事項・注意点
ToDo: 必要になったら書く
