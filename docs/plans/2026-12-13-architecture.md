# 計画: MemoApp のアーキテクチャ設計

- 状態: 検証済み（2026-12-13）
- 作成: planner（2026-12-13）。統括が保存した。
- 読んだもの: CLAUDE.md、docs/product.md、docs/tech-stack.md、docs/plans/2026-12-13-tech-stack.md、docs/mockups/*.svg、.claude/agents/*.md、公式ドキュメント（「8. 情報源」）

## 0. 開発者の決定（2026-12-13）。これが 1〜8 より優先する

### 範囲の変更
今回は「技術選定の一つとして、全体としてどんな構成にするか」を決める。画面ごとの詳細は後の作業に回す。

- **今回決める**: 2-1 ドメイン層、2-2 層と依存の向き、2-3 パッケージ、2-4 データの持ち方の方針、2-6 のうち「共通」の段落（画面の作りの共通の型）、2-7 のうち全体の組み方（キーを画面ごとに 1 つ、並びを変えるのは ui/navigation の 1 か所、NavDisplay とデコレーター 2 つ、dropUnlessResumed、NavController・NavHost を使わない）、2-8、2-9 の方針、2-10 の方針、2-11、2-12、名前の付け方の方針（用語に合わせる、「delete」を使わない）。
- **後に回す（画面の詳細の作業）**: 2-5 の関数の一覧表、2-6 の各画面の UiState の中身と操作の流れ、2-7 の編集画面での戻るの横取り、7 の質問 7〜11。docs/architecture.md には「画面の詳細は後の作業で決める」と書き、該当する見出しは置かない。

### 決定
1. ドメイン層: **案 C**（決まりを純粋な関数として MemoRules にまとめる。UseCase は作らない）。ただし **MemoRules が 500 行を超えそうになったら案 B に移る**。理由: 1 ファイルが大きすぎると、ファイル全体を読んでから作業するのが難しくなるため。この条件も docs/architecture.md と .claude/rules/architecture.md に書く。
2. kotlinx-serialization（プラグインと core）を足す。
3. lifecycle の部品（lifecycle-viewmodel-navigation3、lifecycle-viewmodel-compose、lifecycle-runtime-compose）を足す。
4. SQLite のドライバーは AndroidSQLiteDriver（端末に入っている SQLite）。
5. Clock は java.time.Clock。
6. 自動削除は、アプリが前面に出るたび（MainActivity.onStart）に行う。
12. 失敗は Snackbar で知らせ、画面に残る。テスト名は日本語。

### 完了条件の読み替え
- 完了条件 1 は、「今回決める」項目がすべてあることを確かめる。「後に回す」項目は、後に回すと書いてあればよい。
- 完了条件 5 は、名前の対応表ではなく、名前の付け方の方針と決まりの置き場所が docs/architecture.md と同じことを確かめる。
- 完了条件 2 は、案 C と「500 行を超えそうなら案 B」がそろっていることを確かめる。

## 1. 目的
アプリのコードを書く前に、設計（層、パッケージ、データの形、画面の状態、画面遷移、7日の自動削除、失敗の扱い、テスト）を決めて書き残す。AI（Claude）が毎回同じ判断をでき（再現性）、あとから直しやすい（保守性）ようにする。人が読むための理由つきの設計は docs/architecture.md、コードを扱うときだけ読み込まれる短い決まりは .claude/rules/ に書く。技術スタックは選び直さない。ただし、設計に必要でまだ決まっていない部品が 3 つあり、開発者に確かめる（7 の質問 2〜4）。

## 2. 決める項目と、候補・おすすめ・理由

### 2-1. ドメイン層（未確定。開発者が決める）
このアプリの決まり:

| 決まり | 出どころ |
|---|---|
| 本文が空のメモは保存しない | product.md F2 |
| 削除から7日でゴミ箱から自動削除する | F5 |
| 一覧画面は更新日時の新しい順、ゴミ箱画面は削除日時の新しい順 | 5. 画面概要 |
| 保存すると更新日時が変わる。削除すると削除日時が付く。復元すると削除日時が消える | 7. 用語 |
| 保存していない変更があれば、戻るときに破棄するかを確かめる | 編集画面 |

- **案 A: 作らない（今の docs/tech-stack.md のまま）**
  - 置き場所: 「空なら保存しない」「日時を付ける」「7日の境目の計算」は MemoRepository、並び順とゴミ箱の絞り込みは DAO の SQL、「保存していない変更があるか」は EditViewModel。
  - よい点: 公式の最小構成どおりで、ファイルがいちばん少ない。
  - 弱い点: 決まりが Repository・SQL・ViewModel に散らばり、AI が新しい決まりを足すときに置き場所がぶれやすい。7日の計算のテストにも Repository と偽物の DAO が要る。
- **案 B: 作る（UseCase を置く）**
  - ObserveMemos、ObserveTrash、GetMemo、SaveMemo、MoveMemoToTrash、RestoreMemo、PurgeExpiredMemos の 7 つほど。ViewModel は UseCase だけを呼ぶ。
  - よい点: 決まりが domain にまとまる。
  - 弱い点: ほとんどが Repository を呼ぶだけのクラスになる。公式ガイドも、そうした UseCase は得るものの少ない複雑さだと書いている。画面 3 つでは重い。
- **案 C: 中間（おすすめ）**
  - 決まりを、Android にも Room にも頼らない純粋な関数として 1 ファイル（例: `rules/MemoRules.kt`）にまとめる。UseCase のクラスと層は作らない。
  - 中身の例: 自動削除までの期間（7日）、「保存できる本文か」の判定、「今の時刻から自動削除の境目の時刻を出す」計算。今の時刻は引数で受け取り、Clock は持たない。
  - 使うのは MemoRepository と ViewModel。並び順と絞り込みは SQL に置き、DAO に「並び順の決まりは product.md 5」とコメントを付ける。
  - よい点: 「決まりは MemoRules に書く」と一言で決まり、AI の判断がぶれない。JUnit だけで確かめられる。増えるのは 1 ファイル。

**おすすめは案 C**（再現性、テストしやすさ、入れすぎない）。

どの案でも 2-2 以降は成り立つ。違いは、決まりの置き場所、`rules/` か `domain/` を作るか、ViewModel が呼ぶ相手（Repository か UseCase か）の 3 点だけ。docs/architecture.md と .claude/rules/ には決まった案だけを書く。

**決定で直すファイル**
- 案 A: CLAUDE.md「2.」はそのまま。docs/architecture.md に「決まりは MemoRepository に置く」と書く。
- 案 C: CLAUDE.md「2.」の設計の行を「…ドメイン層（UseCase）は作らない。決まりは純粋な関数として1か所にまとめる」のように直す。docs/tech-stack.md の 2-5 に案 C の 1 行と理由を足し、2-13 の「ドメイン層」を「ドメイン層（UseCase）」に直す。
- 案 B: CLAUDE.md「2.」を「ドメイン層（UseCase）を作る」に直す。docs/tech-stack.md の 2-5 を直し、2-13 から「ドメイン層」を外す。
- どの案でも、docs/plans/2026-12-13-tech-stack.md は過去の記録なので変えない。

### 2-2. 層と役割、依存の向き
- ui 層: 画面の Composable、画面ごとの ViewModel・UiState。Composable は Repository に直接触らない。
- data 層: Room（Entity・DAO・Database）と MemoRepository。
- （案 C）rules: 純粋な Kotlin と java.time だけ。何にも依存しない。（案 B）domain 層: UseCase。
- アプリの組み立て: MemoApplication、AppContainer、MainActivity。
- 依存の向きは ui → (rules／domain) → data。逆向きは禁止。data は ui を知らない。ViewModel は Context を持たない。文字列は strings.xml の ID（@StringRes の Int）で UiState に入れる。

### 2-3. パッケージの分け方
おすすめは「上は層、ui の中は画面ごと」。モジュールは :app だけ。`<パッケージ>` はひな形で決まる。
- `<パッケージ>/`: MainActivity、MemoApplication、AppContainer
- `data/`: Memo（Entity）、MemoDao、MemoDatabase、MemoRepository
- `rules/`: MemoRules（案 C。案 B なら `domain/`、案 A ならなし）
- `ui/navigation/`: 画面のキーと NavDisplay をまとめた Composable
- `ui/list/`、`ui/edit/`、`ui/trash/`: 各画面の Screen と ViewModel（UiState は ViewModel と同じファイル）
- `ui/common/`: 一覧画面とゴミ箱画面で共通の 1 行の表示、日時の書式
- `ui/theme/`: ひな形のまま

選ばなかった候補: 層ごとだけ、機能ごとだけ。

### 2-4. データの形
- エンティティ `Memo`（テーブル `memos`）: id: Long（自動採番）、body: String（本文）、updatedAt: Long（更新日時、エポックからのミリ秒）、deletedAt: Long?（削除日時。null ならゴミ箱に入っていない）。列名は snake_case。作成日時は持たない。
- ゴミ箱に入っていることは `deletedAt` が null かどうかで表す（`isDeleted` と両方持つと食い違うおそれがある）。
- 日時は Long（ミリ秒）。型の変換を書かずに済む。書式は `yyyy/MM/dd HH:mm`（端末のタイムゾーン）で、ui/common でだけ文字列にする。
- DB とアプリ内のモデルは分けない（項目が 4 つで形が同じ）。形がずれたら分ける、と docs/architecture.md に書く。
- DAO の並び順は id を 2 番目の条件にする（例: `ORDER BY updated_at DESC, id DESC`）。
- 破壊的なマイグレーションは使わない。スキーマの書き出しはプロジェクトの作成で入れる。

### 2-5. MemoRepository の操作と名前
| 用語 | 関数 | すること |
|---|---|---|
| 一覧 | observeMemos(): Flow<List<Memo>> | ゴミ箱にないメモを更新日時の新しい順に |
| ゴミ箱 | observeTrash(): Flow<List<Memo>> | ゴミ箱のメモを削除日時の新しい順に |
| 編集画面で開く | getMemo(id): Memo? | |
| 作成 | create(body) | 更新日時に今の時刻 |
| 編集の保存 | update(id, body) | 更新日時に今の時刻 |
| 削除 | moveToTrash(id) | 削除日時に今の時刻 |
| 復元 | restore(id) | 削除日時を null に。更新日時は変えない |
| 自動削除 | purgeExpired() | 境目より前に削除したメモを DB から消す |
| 破棄 | （Repository にはない） | EditViewModel の中だけ |

コードでは「delete」を使わない（用語の「削除」と DB から消すことを取り違えないため）。

### 2-6. 3 つの画面の UiState と操作の流れ
共通: ViewModel は `StateFlow<XxxUiState>` を公開し、画面は `collectAsStateWithLifecycle` で受け取る。画面は Route（ViewModel を受け取る）と Screen（UiState とラムダだけ）に分ける。一度だけ起きること（閉じる、メッセージ）は UiState の値で表す。Channel・SharedFlow は使わない。

- 一覧画面 `MemoListUiState(memos, userMessage: Int?)`: ＋ → 作成の編集画面。メモを押す → その編集画面。横スワイプ → moveToTrash（確認なし）。「⋮」→ ゴミ箱画面。0 件・読み込み中は何も出さない。
- 編集画面 `MemoEditUiState`: isNew、isLoading、body、originalBody、isDiscardDialogVisible、isClosed、userMessage。計算で canSave（MemoRules）、hasUnsavedChanges。
  - 開く: 作成は空の本文でキーボードを出す。編集は getMemo、見つからなければ閉じる。
  - 保存: canSave のときだけ押せる。成功で閉じる。失敗で userMessage を出して残る。
  - 戻る（← とシステムの戻る）: 変更があれば確認（破棄する／編集を続ける）。なければ閉じる。
  - 削除: 編集なら moveToTrash して閉じる。作成のときと、変更があるときは 7 で聞く。
- ゴミ箱画面 `TrashUiState(memos, userMessage: Int?)`: 横スワイプ → restore。戻る → 一覧画面。空なら何も出さない。

### 2-7. 画面遷移（Navigation 3）
- キー: `@Serializable` + `NavKey`。`MemoListKey`、`MemoEditKey(memoId: Long?)`（null は作成）、`TrashKey`。
- `rememberNavBackStack(MemoListKey)` と `NavDisplay`（デコレーターは `rememberSaveableStateHolderNavEntryDecorator()` と `rememberViewModelStoreNavEntryDecorator()`、`entryProvider { entry<...> { } }`）。ViewModel は画面ごとに作られ、閉じると消える。
- 画面はバックスタックに触らず、「開く」「閉じる」のラムダを受け取るだけ。並びを変えるのは `ui/navigation` の 1 か所。
- 画面を移るボタンには `dropUnlessResumed`（2 度押しで画面が重なるのを防ぐ）。
- ViewModel は entry の中で `viewModel { ... }` で作る。AppContainer は MainActivity から引数で渡す。CompositionLocal は使わない。
- NavController・NavHost は使わない。
- 実装のときに確かめる: 編集画面でシステムの戻るを横取りする書き方。

### 2-8. 7日の自動削除と Clock
- `java.time.Clock` を使う（minSdk 29 でそのまま使え、テストで Clock.fixed／offset が使える）。
- AppContainer が `Clock.systemDefaultZone()` を作り、MemoRepository（案 B なら UseCase）に渡す。ViewModel と MemoRules は Clock を持たない。
- 7日は削除日時から 7×24 時間で数える。
- 呼ぶ場所の候補: Application.onCreate／MainActivity.onStart／MemoListViewModel の init。おすすめは **MainActivity.onStart**（前面に出るたび。何度呼んでも結果は同じ）。

### 2-9. 失敗の扱い
- Repository は例外を投げたまま。ViewModel が書き込み（保存・削除・復元）を try/catch で囲み、失敗したら userMessage を入れ、画面は Snackbar で出す。CancellationException は投げ直す。
- 保存に失敗したら編集画面に残り、本文を失わない。読み込みの失敗は Flow の catch で userMessage。自動削除の失敗は何も出さない。
- 選ばなかった候補: 何もしない、Result 型を全体で使う（重い）。

### 2-10. 層ごとのテスト
- MemoRules（案 C）: JUnit4。空白だけの本文、7日の境目（ちょうど 7 日、その 1 ミリ秒前）。
- MemoRepository: JUnit4 + coroutines-test、偽物の DAO と Clock.fixed。日時の付き方、復元で更新日時が変わらない、purgeExpired の境目、空の本文を保存しない。
- ViewModel: coroutines-test（Dispatchers.Main を差し替え）。EditViewModel の保存可否、破棄の確認、保存で閉じる、失敗で残る。一覧・ゴミ箱は Flow のとおりか。
- DAO の SQL: 端末で動かすテストを少し（inMemoryDatabaseBuilder）。並び順、ゴミ箱のメモが一覧に出ない、自動削除の境目。
- Composable と画面遷移: 最初の版は自動テストなし。端末で確かめる。
- MemoRepository はインターフェースにしない。

### 2-11. 依存性注入
AppContainer（MemoDatabase、MemoRepository、Clock）を MemoApplication が持つ。MainActivity が取り出し、画面遷移の Composable に引数で渡す。

### 2-12. 必要になる部品（版は書かない。入れるのはプロジェクトの作成）
- Room 3: room3-runtime、room3-compiler（KSP）
- SQLite のドライバー: AndroidSQLiteDriver（sqlite-framework）がおすすめ
- Navigation 3: navigation3-runtime、navigation3-ui
- lifecycle-viewmodel-navigation3、lifecycle-viewmodel-compose、lifecycle-runtime-compose
- kotlinx-serialization（プラグインと core）: rememberNavBackStack のキーに要る。通信用ではない（tech-stack 2-13 とは目的が違う）

## 3. 結果を書くファイル
- **docs/architecture.md（新規）**: 2-1〜2-12 を「決めたこと／理由／選ばなかった候補」で。調べた日、開発者の決定、パッケージの図、名前の対応表、画面ごとの流れ、確かめきれていない点、情報源。実装のコードは書かない。
- **.claude/rules/（新規 3 ファイル、各 40 行くらい、版の番号なし、最後に「理由は docs/architecture.md」）**
  1. `architecture.md`（paths: `app/src/main/**/*.kt`）: 層と依存、パッケージ、決まりの置き場所、UiState、一度だけのことは状態で、Route と Screen、ViewModel は Context を持たない、名前の対応表、delete を使わない、失敗の扱い、Clock の渡し方。
  2. `new-apis.md`（paths: `app/src/main/**/*.kt`、`app/build.gradle.kts`、`gradle/libs.versions.toml`）: Room 3 と Navigation 3 の今の書き方と使わないもの。書く前に公式ドキュメントを確かめる。
  3. `testing.md`（paths: `app/src/test/**/*.kt`、`app/src/androidTest/**/*.kt`）: 2-10、偽物の DAO と Clock.fixed、Dispatchers.Main の差し替え、テスト名は日本語。
- **CLAUDE.md**: 「5.」の ToDo を 2〜3 行の案内に。「4.」に `docs/architecture.md` の行。決定によって「2.」を 1 行直す。増やすのは 5 行くらいまで。
- **docs/tech-stack.md**: 2-1 の決定による 2-5・2-13 の直し。質問 2〜4 を承認したら 2-3・2-4 に部品を 1 行ずつ。

## 4. この作業の範囲

### やること
1. 開発者が 2 のおすすめを承認するか変えるかを決め、7 の質問に答える。
2. implementer が docs/architecture.md を作る。
3. implementer が .claude/rules/ の 3 ファイルを作る。
4. implementer が CLAUDE.md の 4・5（決定によって 2）を直す。
5. implementer が決定によって docs/tech-stack.md の 2-5・2-13（と 2-3・2-4）を直す。

### やらないこと
- アプリのコード、Gradle の設定、ひな形づくり、部品を入れること（次の「プロジェクトの作成」）
- CLAUDE.md の 3・9 の書き換え
- docs/product.md の変更（必要なら別の小さな作業として確かめる）
- docs/plans/2026-12-13-tech-stack.md の変更
- 版の番号を決めること
- 作りかけの本文をプロセスの終了後も残すこと

### 変えるファイル
- 新規: docs/architecture.md、.claude/rules/architecture.md、.claude/rules/new-apis.md、.claude/rules/testing.md
- 変更: CLAUDE.md（4・5。決定によって 2）
- 変更（決定による）: docs/tech-stack.md
- この計画ファイル（状態を統括が更新する）

### 完了条件（verifier が確かめる）
1. docs/architecture.md に 2-1〜2-12 の全項目があり、各項目に「決めたこと／理由／選ばなかった候補」がある。開発者の決定と食い違っていない。
2. ドメイン層の扱いが 1 つにそろっている（`grep -n "ドメイン層" CLAUDE.md docs/tech-stack.md docs/architecture.md .claude/rules/*.md` が決まった案と矛盾しない）。
3. .claude/rules/ の 3 ファイルに YAML の `paths:` があり、3 のパターンになっている。
4. .claude/rules/ の各ファイルが 50 行以下で、版の番号を含まない（`grep -nE "[0-9]+\.[0-9]+\.[0-9]+"` で該当なし）。
5. .claude/rules/architecture.md の名前の対応表と決まりの置き場所が docs/architecture.md と同じ。
6. new-apis.md に Room 3 の決まり（`androidx.room3`、setDriver、`@ColumnTypeConverter`、suspend か Flow、使わないもの）と Navigation 3 の決まり（NavKey と @Serializable、rememberNavBackStack、NavDisplay、デコレーター 2 つ、NavController・NavHost を使わない）がある。
7. CLAUDE.md「5.」から ToDo が消え、docs/architecture.md と .claude/rules/ を案内している。「4.」に docs/architecture.md の行がある。
8. CLAUDE.md の増えた行が 5 行くらいまで。1・3・6〜9 が変わっていない。
9. docs/product.md と docs/plans/2026-12-13-tech-stack.md が変わっていない。変わったファイルが「変えるファイル」の中だけ。
10. 用語が product.md「7.」と CLAUDE.md「8.」に合っている（「削除」はゴミ箱へ移すことだけ。DB から消すことは「自動削除」。「破棄」「復元」「更新日時」「削除日時」をそのまま使う）。
11. docs/architecture.md に調べた日（2026-12-13）と情報源の URL（Navigation 3、Room 3、アーキテクチャガイドを少なくとも 1 つずつ）がある。
12. 「作らないもの」とぶつかる設計がない（例: Memo に title がない）。

## 5. 確かめきれていない点
- 編集画面でシステムの戻るを横取りする書き方（実装のとき）
- room3-runtime が sqlite-framework を自動で連れてくるか（プロジェクトの作成のとき）
- Room 3 を端末なしの JVM テストで動かせるか（今は動かせない前提）
- CI で端末のテストまで回すか（プロジェクトの作成で決める。最初は回さない見込み）

## 6. 公式ドキュメントで確かめた今の API（2026-12-13）
- Room 3: 安定版 3.0.3（3.1.0 はアルファ）。パッケージ `androidx.room3`、KSP 必須。SupportSQLite はなく setDriver が必須。DAO は suspend か Flow。`@TypeConverter` → `@ColumnTypeConverter`。LiveData・RxJava は別の部品に移った。トランザクションは `withWriteTransaction`。例: `Room.databaseBuilder<AppDatabase>(context, "name").setDriver(AndroidSQLiteDriver()).build()`。
- Navigation 3: 安定版 1.2.2（2026-12-02）。`rememberNavBackStack` には NavKey と @Serializable が要る。NavDisplay に backStack、onBack、entryDecorators、entryProvider。ViewModel を画面ごとにするには `rememberViewModelStoreNavEntryDecorator()` と `rememberSaveableStateHolderNavEntryDecorator()`。`rememberSceneSetupNavEntryDecorator` は公開 API から外れた。1.1 から SceneStrategy は List で渡す。
- アーキテクチャガイド: ドメイン層は任意。素通しの UseCase は得るものの少ない複雑さ。一度だけのことは UiState で表す。画面を移るボタンには dropUnlessResumed。

## 7. 開発者に聞くこと

### 必ず答えてほしいこと
1. ドメイン層: 案 A／B／C のどれにするか（おすすめ C）
2. kotlinx-serialization を足してよいか（おすすめ: 足す）
3. lifecycle-viewmodel-navigation3 などの lifecycle の部品を足してよいか（おすすめ: 足す）
4. SQLite のドライバー: AndroidSQLiteDriver（おすすめ）か BundledSQLiteDriver か

### おすすめのままでよければ承認だけでよいこと
5. Clock は java.time.Clock
6. 「アプリを開いたとき」は前面に出るたび（MainActivity.onStart）
7. 7日は削除日時から 7×24 時間
8. 空白や改行だけの本文も空として保存しない。保存する本文は前後の空白を削らない
9. 本文を変えずに保存を押したら書き込まずに戻る（更新日時は変わらない）。復元では更新日時を変えない
10. 編集画面の削除: 作成のときは何も保存せず確認なしで戻る（別案: 削除を出さない／押せなくする）。保存していない変更があるときは、保存してある本文のままゴミ箱へ入れ、変更は確認なしで捨てる
11. 作りかけの本文はプロセスが終わったら残さない（最初の版）
12. 失敗は Snackbar で出して画面に残る。テスト名は日本語

## 8. 情報源（2026-12-13 に確認）
- Navigation 3 の基本: https://developer.android.com/guide/navigation/navigation-3/basics
- Navigation 3 の状態の保存と ViewModel の範囲: https://developer.android.com/guide/navigation/navigation-3/save-state
- Navigation 3 のリリースノート: https://developer.android.com/jetpack/androidx/releases/navigation3
- Room 3 のリリースノート: https://developer.android.com/jetpack/androidx/releases/room3
- Room のガイド: https://developer.android.com/training/data-storage/room
- SQLite のドライバー: https://developer.android.com/kotlin/multiplatform/sqlite
- ドメイン層: https://developer.android.com/topic/architecture/domain-layer
- UI のイベント: https://developer.android.com/topic/architecture/ui-layer/events
- Kotlin の Clock: https://kotlinlang.org/api/core/kotlin-stdlib/kotlin.time/-clock/ ／ https://blog.jetbrains.com/kotlin/2025/12/kotlin-2-3-0-released/
- 戻るの横取りの話し合い（参考だけ）: https://slack-chats.kotlinlang.org/t/29836865/i-ve-tested-navigation-3-and-found-an-issue-with-the-back-na
- Claude Code の .claude/rules と paths: https://code.claude.com/docs/en/memory
- 今回は開いていない（載せるなら書く前に確かめる）: https://developer.android.com/topic/architecture/ui-layer 、https://developer.android.com/training/dependency-injection/manual
