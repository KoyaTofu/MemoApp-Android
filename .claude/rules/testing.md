---
paths:
  - "app/src/test/**/*.kt"
  - "app/src/androidTest/**/*.kt"
---
# テストの決まり

## 道具
- JUnit4 + kotlinx-coroutines-test。Robolectric・Turbine・モックのライブラリは足さない。
- テスト名は日本語で、何を確かめるかを文で書く（例: バッククォートで囲んだ関数名）。

## 層ごとに確かめること
- MemoRules（`app/src/test`）: JUnit4 だけで。自動削除の境目など、決まりの関数。
- MemoRepository（`app/src/test`）: 偽物の DAO と `Clock.fixed` を使う。日時の付き方、自動削除の境目、空の本文を保存しないこと。
- ViewModel（`app/src/test`）: Dispatchers.Main をテスト用のものに差し替え、終わったら戻す。偽物の DAO と本物の MemoRepository を組み合わせる。保存の失敗で画面に残ることなど。
- DAO の SQL（`app/src/androidTest`）: `inMemoryDatabaseBuilder` で端末で動かす。少しだけ。並び順、ゴミ箱のメモが一覧画面に出ないこと、自動削除の境目。
- Composable と画面遷移: 最初の版は自動テストを書かない。端末で確かめる。

## 書き方
- 今の時刻は `java.time.Clock` で差し替える。`Clock.fixed` で固定し、日がたった状態は `Clock.offset` か別の固定の時刻で作る。`System.currentTimeMillis()` を直接使わない。
- 偽物の DAO は MemoDao インターフェースを実装し、メモをリストで持つ。Flow を返す関数は、中身が変わったら新しいリストを流す。
- MemoRepository はインターフェースにしない。テストでは本物を偽物の DAO と組み合わせる。
- 境目は「ちょうど」と「その 1 ミリ秒前」の両方を確かめる。
- 一度だけ起きること（閉じる、メッセージ）は UiState の値で確かめる。
- 用語は docs/product.md「7. 用語」に合わせる。「削除」はゴミ箱へ移すこと、DB から消すことは「自動削除」。

理由は docs/architecture.md
