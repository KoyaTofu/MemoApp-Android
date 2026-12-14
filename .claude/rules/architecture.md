---
paths:
  - "app/src/main/**/*.kt"
---
# 設計の決まり

## 層と依存の向き
- ui（Composable・ViewModel・UiState）、data（Room と MemoRepository）、rules（MemoRules）、アプリの組み立て（MemoApplication・AppContainer・MainActivity）。
- 依存は ui → data、ui → rules、data → rules だけ。逆向きは禁止。rules は純粋な Kotlin と java.time だけを使う。
- アプリの組み立て（MemoApplication・AppContainer・MainActivity）は、ui・data・rules のどれを使ってもよい。ui のうち `ui/navigation` だけは、AppContainer を引数で受け取ってよい。
- Composable は MemoRepository に直接触らない。ViewModel は Context を持たない。
- 画面に出す文字列は strings.xml の ID（`@StringRes` の Int）で UiState に入れる。

## パッケージ（モジュールは :app だけ）
- 直下: MainActivity、MemoApplication、AppContainer
- `data/`: Memo（Entity）、MemoDao、MemoDatabase、MemoRepository
- `rules/`: MemoRules
- `ui/navigation/`: 画面のキーと NavDisplay。バックスタックの並びを変えるのはここだけ
- `ui/list/`・`ui/edit/`・`ui/trash/`: 各画面の Route・Screen・ViewModel（UiState は ViewModel と同じファイル）
- `ui/common/`: 一覧画面とゴミ箱画面で共通の 1 行の表示、日時の書式
- `ui/theme/`: ひな形のまま

## 決まりの置き場所
- このアプリの決まり（自動削除までの期間、保存できる本文かの判定、自動削除の境目の計算など）は `rules/MemoRules.kt` に純粋な関数として書く。今の時刻は引数で受け取る。
- UseCase（ドメイン層）は作らない。並び順と絞り込みは DAO の SQL に置き、docs/product.md の 5 を指すコメントを付ける。
- MemoRules が 500 行を超えそうになったら、書き足さずに止めて開発者に確認する（案 B の UseCase に移る。1 ファイルが大きすぎると全体を読んでから作業するのが難しくなるため）。

## 画面の作り
- ViewModel は `StateFlow<XxxUiState>` を公開し、画面は `collectAsStateWithLifecycle` で受け取る。
- Route（ViewModel を受け取る）と Screen（UiState とラムダだけ）に分ける。
- 一度だけ起きること（閉じる、メッセージ）は UiState の値で表す。Channel・SharedFlow は使わない。
- 画面はバックスタックに触らず、「開く」「閉じる」のラムダを受け取る。

## データと時刻
- Memo は id・body・updatedAt・deletedAt（null ならゴミ箱にない）。日時は Long（ミリ秒）。タイトルや isDeleted は足さない。
- Clock は `java.time.Clock`。AppContainer が作り MemoRepository に渡す。ViewModel と MemoRules は Clock を持たない。
- 自動削除は MainActivity.onStart から MemoRepository を通して行う。

## 失敗の扱い
- MemoRepository は例外をそのまま投げる。ViewModel が書き込み（保存・削除・復元）を try/catch で囲み、UiState にメッセージを入れ、画面は Snackbar で出して残る。CancellationException は投げ直す。
- 読み込みの失敗は Flow の catch。自動削除の失敗は何も出さない。

## 名前の付け方
- docs/product.md「7. 用語」に合わせ、1 つの用語に 1 つの英語を使い続ける（ゴミ箱は trash、メモは Memo）。
- 操作（関数など）の名前に「delete」を使わない（「削除」はゴミ箱へ移すこと、DB から消すことは「自動削除」で、取り違えないため）。削除日時の `deletedAt` はそのまま使う。

理由は docs/architecture.md
