---
paths:
  - "app/src/main/**/*.kt"
  - "app/build.gradle.kts"
  - "gradle/libs.versions.toml"
---
# 新しい API の決まり（Room 3 と Navigation 3）

Room 3 と Navigation 3 は新しく、前の版の書き方が混ざりやすい。
書く前に、公式ドキュメント（docs/architecture.md の情報源）で今の API を確かめる。分からなければ推測で書かずに止めて開発者に確認する。
版の番号は `gradle/libs.versions.toml` にだけ書く。

## Room 3
- パッケージは `androidx.room3`。部品は room3-runtime と room3-compiler（KSP）。
- SupportSQLite はない。データベースを作るときに `setDriver(AndroidSQLiteDriver())` を必ず呼ぶ（端末に入っている SQLite を使う）。
- DAO の関数は suspend か Flow を返す。同期の関数は書かない。
- 型の変換は `@ColumnTypeConverter`（`@TypeConverter` は使わない）。日時は Long なので、今は要らない。
- トランザクションは `withWriteTransaction`。
- 使わないもの: Room 2.x の `androidx.room` パッケージ、SupportSQLite、LiveData・RxJava、kapt、破壊的なマイグレーション。
- スキーマは書き出す（設定はプロジェクトの作成で入れる）。
- DAO はインターフェースで書く（テストで偽物を作るため）。

## Navigation 3
- 部品は navigation3-runtime、navigation3-ui、lifecycle-viewmodel-navigation3。
- 画面のキーは `@Serializable` を付けて `NavKey` を実装する（kotlinx-serialization が要る）。
- バックスタックは `rememberNavBackStack(MemoListKey)` で作る。
- 画面は `NavDisplay` に backStack、onBack、entryDecorators、entryProvider を渡して出す。entryProvider は `entryProvider { entry<...> { } }` で書く。
- デコレーターは `rememberSaveableStateHolderNavEntryDecorator()` と `rememberViewModelStoreNavEntryDecorator()` の 2 つ。
- ViewModel は entry の中で `viewModel { ... }` で作る（画面ごとに作られ、閉じると消える）。
- 画面を移るボタンには `dropUnlessResumed`（lifecycle-runtime-compose）。
- 使わないもの: NavController、NavHost、`navigation-compose`（2.x）の書き方、`rememberSceneSetupNavEntryDecorator`（公開 API から外れた）、CompositionLocal での受け渡し。

## lifecycle
- `collectAsStateWithLifecycle` と `dropUnlessResumed` は lifecycle-runtime-compose、`viewModel { ... }` は lifecycle-viewmodel-compose。

理由は docs/architecture.md
