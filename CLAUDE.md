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
リポジトリの一番上で実行する。Windows は PowerShell で `.\gradlew.bat`、Linux・macOS は `./gradlew` を使う（以下は Linux の書き方）。
- 整形の確認（ktlint）: `./gradlew spotlessCheck`
- 整形を直す: `./gradlew spotlessApply`
- Android Lint: `./gradlew lintDebug`
- 単体テスト: `./gradlew testDebugUnitTest`
- ビルド（デバッグ版）: `./gradlew assembleDebug`
- CI と同じ確認をまとめて: `./gradlew spotlessCheck lintDebug testDebugUnitTest assembleDebug`

実機の接続（Wi-Fi デバッグ）は `docs/dev-setup.md` を見る。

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
メインエージェントが、計画・実装・自分のテストを 1 つの流れで行う。サブエージェントは次の 2 つにだけ使う。
- 大量の調査（10 ファイル以上を読む、Web で広く調べるなど）: 組み込みの Explore などに任せ、要約だけ受け取る。
- 独立した検証: `.claude/agents/verifier.md` に任せる。

1. 計画: メインエージェントが調べて計画を作り、`docs/plans/` に保存して開発者に示す。完了条件は、コマンドの結果や見る箇所で合否が出る形で書く。
2. 承認: 開発者の承認を得てから始める。
3. 実装: メインエージェントが、承認された範囲だけを行い、テスト・ビルド・lint も自分で回す。計画にない判断が出たら、止めて開発者に確認する。リポジトリの外を操作するときも、先に確認する。
4. 検証: verifier に、計画と変更点だけを渡して確かめさせる。満たさない点があれば 3 に戻る。やり直しが 2 回を超えたら、止めて開発者に相談する。
5. 報告: したこと・確かめたこと（証拠つき）・残ったことを伝え、計画の状態を更新して、次の指示を待つ。

小さな作業（文書の誤字や表現の修正など、動作に関わらない数行の変更）は、1 の段階で「小さな作業」と示して承認を得る。4 の検証は省いてよい。

この手順で問題が起きたら、手順の直し方を開発者に提案する。

## 8. 用語
`docs/product.md` の「7. 用語」に従う。文書でもコードのコメントでも、同じ言葉を使う。
- 開発者: このプロジェクトを進め、承認やマージを行う人
- メインエージェント: 開発者とやり取りし、計画・実装・テストを行い、調査と検証だけをサブエージェントに任せる Claude（会話の相手）

## 9. 禁止事項・注意点
ToDo: 必要になったら書く
