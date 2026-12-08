# コーディング規約

## 層とパッケージ
`app/src/main/java/<パッケージ>/` の下を、次のように分ける ( 理由は [docs/work/adr/T001_layering.md](../work/adr/T001_layering.md) )。

```
domain/          業務ルール。android.* と androidx.* を import しない
  <名前>.kt          データの型と、そのルール ( 作れない値を型で防ぐ )
  <名前>Repository.kt  保存先のインターフェース ( Room を知らない )
data/            保存の実装。domain のインターフェースを実装する
  local/           Room の Entity・DAO・Database
  Room<名前>Repository.kt
ui/
  theme/           Compose のテーマ
  <画面>/          画面ごとの Route・Screen・ViewModel・UiState
  navigation/      画面遷移
<アプリ名>Application.kt  依存を組み立てる ( 手書きの DI )
```

- 依存の向きは `ui → domain ← data`。`ui` から `data` を直接使わない → Repository のインターフェースを通す
- 業務ルール ( 入力の判定など ) は ViewModel や Composable に書かない → `domain/` に書く
- テストは `app/src/test/` の下の、テスト対象と同じパッケージに置く。`domain/` のテストは素の JUnit で書く ( Robolectric を使わない )

## 画面 ( Compose )
- 単一方向データフロー：ViewModel は画面の状態を1つの `UiState` ( data class ) にまとめて `StateFlow` で公開し、利用者の操作は ViewModel の関数 ( `onSaveClick()` など ) で受け取る。Composable から状態を直接書き換えない
- Composable 側では `collectAsStateWithLifecycle()` で集める ( `collectAsState()` は使わない )
- Composable は状態を受け取るだけの「Screen」と、ViewModel につなぐ「Route」に分ける ( 状態の引き上げ ) → Screen を ViewModel なしでテスト・プレビューできるようにする
- 新しく作る Screen・UI 部品には `@Preview` を付ける
- 画面の文字列は `res/values/strings.xml` に書く ( コードに日本語を直書きしない )

## テスト
- テスト名は日本語で「〇〇すると△△になる」と書く
- 受け入れ条件を確かめるテストには、仕様 ( `docs/app/requirements/spec.md` ) の番号をコメントで付ける ( 例：`// F2-3` )
- 番号で検索するときは、機能ごとなら `F1-` ( ハイフンまで含めて `F11-` に当たらないようにする )、1件なら `F1-1\b` ( 末尾を区切って `F1-10` に当たらないようにする ) と書く。`F1` だけで検索しない

## 書式
- 整形は ktlint ( 設定は `.editorconfig` ) に従う。理由は [docs/work/adr/T001_ktlint.md](../work/adr/T001_ktlint.md)
- コードのコメントと画面の文言 ( `strings.xml` ) の文章は、[write-rules/common.md](write-rules/common.md) の「文章の書き方」に従う
- 本番コードに `!!` を使わない → `?:` や `requireNotNull` で理由を書く
- 文字コードは UTF-8、作業ツリーの改行は CRLF ( `.editorconfig`・`.gitattributes` に従う )。`gradlew`・`*.sh` は LF、`*.ps1` は BOM 付き。`*.ps1` を書き換えたら BOM が残っているか確かめる ( 理由は [docs/work/adr/T001_encoding.md](../work/adr/T001_encoding.md) )

## 禁止事項 ( 代わりのやり方 )
- 仕様にない機能を足す → 必要だと思ったら提案して、仕様 ( `docs/app/requirements/spec.md` ) の更新から始める
- 失敗を握りつぶす `catch (e: Exception) {}` → 画面にエラーを出すか、呼び出し元に返す
- `GlobalScope` を使う → `viewModelScope` を使う
- `allowMainThreadQueries()` を使う → DAO を `suspend` か `Flow` にする
