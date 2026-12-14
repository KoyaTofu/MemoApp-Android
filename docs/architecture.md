# MemoApp アーキテクチャ（全体の構成）

- 調べた日: 2026-12-13
- 決めた経緯: `docs/plans/2026-12-13-architecture.md`（開発者が 2026-12-13 に承認）
- この文書で決めること: アプリ全体の構成（層、パッケージ、データの持ち方、画面の作りの共通の型、画面遷移の組み方、自動削除と Clock、失敗の扱い、テスト、依存性注入、部品、名前の付け方）。
- 技術スタックそのもの（Kotlin、Compose、Navigation 3、Room 3 など）は `docs/tech-stack.md` で決めてあり、ここでは選び直さない。
- 版の番号はここには書かない。実際に使う版は、プロジェクトを作るときに `libs.versions.toml` で決める。
- コードを扱うときに読む短い決まりは `.claude/rules/` にある。理由はこの文書に書く。

## 開発者の決定（2026-12-13）
1. ドメイン層は案 C（決まりを純粋な関数として MemoRules にまとめる。UseCase は作らない）。MemoRules が 500 行を超えそうになったら案 B（UseCase を置く）に移る。
2. kotlinx-serialization（プラグインと core）を足す。
3. lifecycle の部品（lifecycle-viewmodel-navigation3、lifecycle-viewmodel-compose、lifecycle-runtime-compose）を足す。
4. SQLite のドライバーは AndroidSQLiteDriver（端末に入っている SQLite）。
5. Clock は java.time.Clock。
6. 自動削除は、アプリが前面に出るたび（MainActivity.onStart）に行う。
12. 失敗は Snackbar で知らせ、画面に残る。テスト名は日本語。

## 後の作業で決めること
**画面の詳細は後の作業で決める。** 次のことは、この文書には書かない。
- MemoRepository の関数の一覧と、その名前
- 各画面（一覧画面・編集画面・ゴミ箱画面）の UiState の中身と操作の流れ
- 編集画面で、システムの戻るを横取りする書き方
- 7日の数え方、空白だけの本文の扱い、本文を変えずに保存したときと復元したときの更新日時、編集画面の削除の細かい動き、作りかけの本文を残すか

## パッケージの図
モジュールは `:app` だけ。`<パッケージ>` はひな形で決まる。

```
<パッケージ>/
├── MainActivity、MemoApplication、AppContainer   … アプリの組み立て
├── data/        … Memo（Entity）、MemoDao、MemoDatabase、MemoRepository
├── rules/       … MemoRules（決まりの純粋な関数）
└── ui/
    ├── navigation/  … 画面のキーと NavDisplay をまとめた Composable
    ├── list/        … 一覧画面の Screen と ViewModel（UiState は ViewModel と同じファイル）
    ├── edit/        … 編集画面の Screen と ViewModel
    ├── trash/       … ゴミ箱画面の Screen と ViewModel
    ├── common/      … 一覧画面とゴミ箱画面で共通の 1 行の表示、日時の書式
    └── theme/       … ひな形のまま
```

依存の向き: ui は data と rules を使い、data は rules を使う。rules は何にも依存しない。逆向き（data → ui、rules → data・ui）は禁止。アプリの組み立て（MemoApplication・AppContainer・MainActivity）は、どの層を使ってもよい。ui のうち `ui/navigation` だけは、AppContainer を引数で受け取ってよい。

## 1. ドメイン層（決まりの置き場所）
- 決めたこと: 案 C。このアプリの決まりを、Android にも Room にも頼らない純粋な関数として `rules/MemoRules.kt` の 1 ファイルにまとめる。UseCase のクラスと層は作らない。
  - 中身の例: 自動削除までの期間（7日）、「保存できる本文か」の判定、「今の時刻から自動削除の境目の時刻を出す」計算。
  - 今の時刻は引数で受け取る。MemoRules は Clock を持たない。
  - 使うのは MemoRepository と ViewModel。
  - 並び順とゴミ箱に入っているかの絞り込みは DAO の SQL に置き、DAO に「並び順の決まりは docs/product.md の 5」とコメントを付ける。
  - **MemoRules が 500 行を超えそうになったら案 B（UseCase を置く）に移る。** 移るときは、計画を作って開発者に確かめる。
- 理由:
  - 「決まりは MemoRules に書く」と一言で決まり、AI（Claude）が新しい決まりを足すときに置き場所がぶれない（再現性）。
  - JUnit だけで確かめられる。増えるのは 1 ファイル。
  - 500 行の条件: 1 ファイルが大きすぎると、ファイル全体を読んでから作業するのが難しくなるため。
- 選ばなかった候補:
  - 案 A（ドメイン層を作らない。決まりを MemoRepository・SQL・ViewModel に置く）: ファイルはいちばん少ないが、決まりが散らばり、置き場所がぶれやすい。7日の計算のテストにも MemoRepository と偽物の DAO が要る。
  - 案 B（UseCase を置く）: 決まりはまとまるが、ほとんどが MemoRepository を呼ぶだけのクラスになる。公式ガイドも、そうした UseCase は得るものの少ない複雑さだと書いている。画面 3 つでは重い。

## 2. 層と役割、依存の向き
- 決めたこと:
  - ui 層: 画面の Composable、画面ごとの ViewModel と UiState。Composable は MemoRepository に直接触らない。
  - rules: 純粋な Kotlin と java.time だけ。何にも依存しない。
  - data 層: Room（Entity・DAO・Database）と MemoRepository。
  - アプリの組み立て: MemoApplication、AppContainer、MainActivity。
  - 依存の向きは、ui → data、ui → rules、data → rules。逆向きは禁止。data は ui を知らない。rules は何にも依存しない。
  - アプリの組み立ては、どの層を使ってもよい。ui のうち `ui/navigation` だけは、AppContainer を引数で受け取ってよい。
  - ViewModel は Context を持たない。画面に出す文字列は strings.xml の ID（`@StringRes` の Int）で UiState に入れる。
- 理由: 公式ガイドの形（ui 層と data 層）に合わせると、AI が迷わない。ViewModel が Context を持たなければ、端末なしでテストできる。
- 選ばなかった候補:
  - ViewModel が Context から文字列を取り出す: 端末なしのテストが難しくなる。

## 3. パッケージの分け方
- 決めたこと: 上は層で分け、ui の中は画面ごとに分ける（上の「パッケージの図」）。モジュールは `:app` だけ。
- 理由: 層が名前で分かり、依存の向きを守りやすい。画面のファイルは画面ごとにまとまり、1 つの画面を直すときに探しやすい。
- 選ばなかった候補:
  - 層ごとだけ（ui の中を分けない）: 画面のファイルが 1 か所に混ざる。
  - 機能ごとだけ（list、edit、trash の下にそれぞれ data を持つ）: データはメモ 1 つで画面どうしが共有するので、分けると置き場所がぶれる。

## 4. データの持ち方
- 決めたこと:
  - エンティティ `Memo`（テーブル `memos`）: id（Long、自動採番）、body（本文）、updatedAt（更新日時）、deletedAt（削除日時。null ならゴミ箱に入っていない）。列名は snake_case。作成日時は持たない。タイトルは持たない（docs/product.md「6. 作らないもの」）。
  - ゴミ箱に入っていることは、deletedAt が null かどうかで表す。
  - 日時は Long（エポックからのミリ秒）。画面に出す書式は `yyyy/MM/dd HH:mm`（端末のタイムゾーン）で、ui/common でだけ文字列にする。
  - DB とアプリの中のモデルは分けない。形がずれたら分ける。
  - DAO の並び順は、id を 2 番目の条件にする（同じ日時のときも並びが決まるように）。
  - 破壊的なマイグレーションは使わない。スキーマの書き出しは、プロジェクトの作成で入れる。
- 理由:
  - 項目が 4 つで、DB とアプリで形が同じなので、分けても写すだけのコードが増える。
  - ゴミ箱に入っているかを別の列（例: isDeleted）でも持つと、削除日時と食い違うおそれがある。
  - Long なら型の変換を書かずに済む。
  - 破壊的なマイグレーションは、DB の形を変えたときにメモが消える。
- 選ばなかった候補:
  - isDeleted の列を足す: 上のとおり食い違うおそれがある。
  - 日時を Instant などで持ち、型の変換を書く: このアプリでは手間が増えるだけ。
  - DB 用とアプリ用のモデルを分ける: 今は形が同じ。

## 5. 画面の作りの共通の型
- 決めたこと:
  - ViewModel は `StateFlow<XxxUiState>` を公開し、画面は `collectAsStateWithLifecycle` で受け取る。
  - 画面は Route（ViewModel を受け取る）と Screen（UiState とラムダだけを受け取る）に分ける。
  - UiState は ViewModel と同じファイルに置く。
  - 一度だけ起きること（画面を閉じる、メッセージを出す）は UiState の値で表す。Channel・SharedFlow は使わない。
- 理由: 公式ガイドが、一度だけ起きることを UiState で表すよう勧めている。Screen が UiState とラムダだけなら、ViewModel なしで見た目を確かめられる。
- 選ばなかった候補:
  - Channel・SharedFlow で一度だけのことを送る: 画面が受け取れないときに取りこぼすおそれがあり、公式ガイドの勧めと違う。
  - Route と Screen を分けない: 画面の見た目が ViewModel なしで扱えなくなる。

## 6. 画面遷移の組み方（Navigation 3）
- 決めたこと:
  - キーは画面ごとに 1 つ。`@Serializable` を付け、`NavKey` を実装する。`MemoListKey`、`MemoEditKey(memoId: Long?)`（null は作成）、`TrashKey`。
  - `rememberNavBackStack(MemoListKey)` と `NavDisplay` を使う。デコレーターは `rememberSaveableStateHolderNavEntryDecorator()` と `rememberViewModelStoreNavEntryDecorator()` の 2 つ。ViewModel は画面ごとに作られ、画面を閉じると消える。
  - バックスタックの並びを変えるのは `ui/navigation` の 1 か所だけ。画面はバックスタックに触らず、「開く」「閉じる」のラムダを受け取るだけ。
  - 画面を移るボタンには `dropUnlessResumed` を使う。
  - ViewModel は entry の中で `viewModel { ... }` で作る。AppContainer は MainActivity から引数で渡す。CompositionLocal は使わない。
  - NavController・NavHost は使わない。
- 理由:
  - `rememberNavBackStack` は、キーが NavKey で `@Serializable` であることを求める。
  - デコレーター 2 つで、画面の状態の保存と、画面ごとの ViewModel がそろう。
  - 並びを変える場所が 1 つなら、画面のつながりを 1 か所で確かめられる。
  - `dropUnlessResumed` は、2 度押しで同じ画面が重なるのを防ぐ（公式ガイドの勧め）。
  - CompositionLocal は、どこから何が来るかが見えにくい。引数なら見える。
- 選ばなかった候補:
  - NavController・NavHost（Navigation Compose 2.x の書き方）: Navigation 3 では使わない（docs/tech-stack.md の 2-3）。
  - 各画面がバックスタックを直接変える: 並びを変える場所が散らばる。
  - CompositionLocal で AppContainer を渡す: 上のとおり見えにくい。

## 7. 自動削除と Clock
- 決めたこと:
  - 時計は `java.time.Clock`。AppContainer が `Clock.systemDefaultZone()` を作り、MemoRepository に渡す。ViewModel と MemoRules は Clock を持たない（MemoRules は今の時刻を引数で受け取る）。
  - 自動削除は、アプリが前面に出るたび（`MainActivity.onStart`）に MemoRepository を通して行う。何度行っても結果は同じ。
- 理由:
  - java.time.Clock は minSdk 29 でそのまま使え、テストで `Clock.fixed`・`Clock.offset` を使って「7日たった状態」を作れる。
  - onStart なら、アプリを裏に置いたまま日がたっても、前面に戻したときに自動削除される。
- 選ばなかった候補:
  - kotlin.time.Clock: Kotlin の標準にもあるが、java.time.Clock で足りる。2 種類を混ぜない。
  - Application.onCreate で行う: プロセスが残っていると、何日たっても行われないことがある。
  - 一覧画面の ViewModel の init で行う: 画面の仕事とデータの片付けが混ざる。ViewModel が残っていると行われない。

## 8. 失敗の扱い
- 決めたこと:
  - MemoRepository は例外をそのまま投げる。
  - ViewModel が書き込み（保存・削除・復元）を try/catch で囲み、失敗したら UiState にメッセージを入れ、画面は Snackbar で出す。画面は閉じずに残る。CancellationException は投げ直す。
  - 保存に失敗したら編集画面に残り、本文を失わない。
  - 読み込みの失敗は、Flow の catch で UiState にメッセージを入れる。
  - 自動削除の失敗は何も出さない（次に前面に出たときにまた行う）。
- 理由: 利用者は 1 人で、失敗はまれ。それでも書いた本文を失わないことがいちばん大事。CancellationException を飲み込むと、コルーチンが止まらなくなる。
- 選ばなかった候補:
  - 何もしない: 失敗したときに本文が消えたり、アプリが落ちたりする。
  - Result 型を全体で使う: このアプリの大きさには重い。

## 9. 層ごとのテスト
- 決めたこと:
  - MemoRules: JUnit4 で確かめる。7日の境目などの決まり。
  - MemoRepository: JUnit4 + kotlinx-coroutines-test。偽物の DAO と `Clock.fixed` を使う。日時の付き方、自動削除の境目、空の本文を保存しないこと。
  - ViewModel: kotlinx-coroutines-test。Dispatchers.Main を差し替える。偽物の DAO と本物の MemoRepository を組み合わせる。
  - DAO の SQL: 端末で動かすテストを少しだけ（`inMemoryDatabaseBuilder`）。並び順、ゴミ箱のメモが一覧画面に出ないこと、自動削除の境目。
  - Composable と画面遷移: 最初の版は自動テストなし。端末で確かめる。
  - MemoRepository はインターフェースにしない。
  - テスト名は日本語（何を確かめるかを文で書く）。
- 理由: 決まりと日時の扱いは、端末なしで速く確かめたい。DAO はインターフェースとして書く（実装は Room が作る）ので、偽物を作りやすい。偽物の DAO があれば MemoRepository をインターフェースにしなくても ViewModel を確かめられる。テスト名が日本語なら、docs/product.md の言葉と並べて読める。
- 選ばなかった候補:
  - Robolectric・Turbine を足す: 最初は要らない（docs/tech-stack.md の 2-10）。
  - MemoRepository をインターフェースにして偽物を作る: 偽物の DAO で足りる。ファイルが増える。
  - 画面の自動テストを最初から書く: 画面 3 つなら、端末で確かめるほうが早い。

## 10. 依存性注入
- 決めたこと: AppContainer が MemoDatabase、MemoRepository、Clock を持つ。AppContainer は MemoApplication が持つ。MainActivity が取り出し、`ui/navigation` の Composable に引数で渡す。
- 理由: 渡すものが 3 つだけなので、手で書いても短い（docs/tech-stack.md の 2-6）。
- 選ばなかった候補:
  - Hilt・Koin: docs/tech-stack.md の 2-6 のとおり。
  - CompositionLocal で渡す: 6 のとおり見えにくい。

## 11. 必要になる部品
入れるのは、次の「プロジェクトの作成」の作業。版は `libs.versions.toml` で決める。
- 決めたこと:
  - Room 3: room3-runtime、room3-compiler（KSP）
  - SQLite のドライバー: AndroidSQLiteDriver（sqlite-framework）
  - Navigation 3: navigation3-runtime、navigation3-ui
  - lifecycle: lifecycle-viewmodel-navigation3、lifecycle-viewmodel-compose、lifecycle-runtime-compose
  - kotlinx-serialization（プラグインと core）: 画面のキーに要る。通信のためではない（docs/tech-stack.md の 2-13 の「JSON のライブラリ」とは目的が違う）。
- 理由:
  - Room 3 はドライバーを必ず指定する。端末に入っている SQLite を使えば、アプリに SQLite を入れずに済む。
  - lifecycle-viewmodel-navigation3 は、画面ごとの ViewModel のデコレーターに要る。lifecycle-viewmodel-compose は `viewModel { ... }`、lifecycle-runtime-compose は `collectAsStateWithLifecycle` と `dropUnlessResumed` に要る。
  - `rememberNavBackStack` は、キーが `@Serializable` であることを求める。
- 選ばなかった候補:
  - BundledSQLiteDriver（アプリに SQLite を入れる）: アプリが大きくなる。端末の SQLite で足りる。
  - kotlinx-serialization を入れず、バックスタックを自分で保存する: 決まった書き方から外れる。

## 12. 名前の付け方
- 決めたこと:
  - 名前は docs/product.md「7. 用語」に合わせる。1 つの用語には 1 つの英語を決め、同じ意味で別の英語を使わない。
  - 「ゴミ箱」は trash（例: `ui/trash/`、`TrashKey`）。「メモ」は Memo。
  - 操作（関数など）の名前に「delete」を使わない。用語の「削除」（ゴミ箱へ移すこと）と、DB から消すこと（自動削除）を取り違えないため。ただし削除日時の列 `deletedAt`（4 で決めた名前）はそのまま使う。
  - 具体的な関数の名前は、画面の詳細の作業で決める。
- 理由: 用語と名前が 1 対 1 なら、文書とコードを行き来しやすく、AI の名前の付け方もぶれない。
- 選ばなかった候補:
  - delete を使う: ゴミ箱へ移すことと DB から消すことのどちらか分からなくなる。

## 確かめきれていない点
- 編集画面でシステムの戻るを横取りする書き方（画面の詳細の作業と、実装のときに確かめる）。
- room3-runtime が sqlite-framework を自動で連れてくるか（プロジェクトの作成のときに確かめる）。
- Room 3 を端末なしの JVM テストで動かせるか（今は動かせない前提で、DAO のテストは端末で動かす）。
- CI で端末のテストまで回すか（プロジェクトの作成で決める。最初は回さない見込み）。

## 情報源（2026-12-13 に確認）
- Navigation 3 の基本: https://developer.android.com/guide/navigation/navigation-3/basics
- Navigation 3 の状態の保存と ViewModel の範囲: https://developer.android.com/guide/navigation/navigation-3/save-state
- Navigation 3 のリリースノート: https://developer.android.com/jetpack/androidx/releases/navigation3
- Room 3 のリリースノート: https://developer.android.com/jetpack/androidx/releases/room3
- Room のガイド: https://developer.android.com/training/data-storage/room
- SQLite のドライバー: https://developer.android.com/kotlin/multiplatform/sqlite
- ドメイン層（アーキテクチャガイド）: https://developer.android.com/topic/architecture/domain-layer
- UI のイベント（アーキテクチャガイド）: https://developer.android.com/topic/architecture/ui-layer/events
- Kotlin の Clock: https://kotlinlang.org/api/core/kotlin-stdlib/kotlin.time/-clock/ ／ https://blog.jetbrains.com/kotlin/2025/12/kotlin-2-3-0-released/
- 戻るの横取りの話し合い（参考だけ）: https://slack-chats.kotlinlang.org/t/29836865/i-ve-tested-navigation-3-and-found-an-issue-with-the-back-na
- Claude Code の .claude/rules と paths: https://code.claude.com/docs/en/memory
