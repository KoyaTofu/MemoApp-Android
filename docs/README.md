# 各書類の説明

各書類が、何のためにあり、どこに何を置くかを説明する。
まず「何のための書類か」で3つに分け、その下に書類を置く。

## 1. 書類の3つの分類

| 分類 | 何のための書類か | 主に読む人 |
|---|---|---|
| `app` 製品の書類 | アプリそのものを説明する ( 何を作るか・どう作るか・どう確かめるか ) | 開発者・各担当 |
| `work` 作業の書類 | 作業の予定・進み具合・経緯を残す | 開発者・進行役 |
| `guide` 作り方の書類 | 書類やコードの作り方と、作業のルールを示す | 書く人 ( AI の各担当 ) |

- 用語集 ( `glossary.md` ) は3つに共通なので、どの分類にも入れない

## 2. 書類の立ち位置 ( マインドマップ )

```mermaid
%%{init: {'theme': 'default'}}%%
mindmap
  root((docs 書類))
    app 製品の書類
      requirements 何を作るか
        overview.md どんなアプリか
        concept.md 誰のため・何のため
        scenarios.md ユーザーシナリオ
        spec.md 機能と受け入れ条件
        mockups 動作イメージ
      design どう作るか
        screen-flow.md 画面遷移と共通の部品
        screens 画面の設計書 S番号
        features 機能の設計書 F番号
      test-design どう確かめるか
        scenario-test.md シナリオテスト設計
        integration-test.md 結合テスト設計
    work 作業の書類
      tasks.md 作業一覧
      progress.md 作業進捗
      plans 作業前の取り決め
      adr 作業中の判断
      reports 作業後の報告
    guide 作り方の書類
      write-rules 書類ごとの記載ルール
      templates ひな形
      coding.md コーディング規約
      work-safety.md 作業の安全のルール
      cloud-setup.md クラウドの検証環境の準備
      check-failures.md check が失敗したときの扱い
    glossary.md 用語集
```

## 3. フォルダー構成

`docs/` から下の階層を示す。

| 第一階層 | 第二階層 | 第三階層 | 主目的 ( 確認したいこと ) |
|---|---|---|---|
| `README.md` | — | — | 各書類がどこにあるか |
| `glossary.md` | — | — | この言葉は何を指すか |
| `app/` | — | — | アプリが何を・どう作り・どう確かめるか |
| | `requirements/` | — | 何を作るか |
| | | `overview.md` | このアプリは全体としてどんなものか |
| | | `concept.md` | 誰のため・何のためのアプリか |
| | | `scenarios.md` | アプリは具体的にどう使われるか |
| | | `spec.md` | この機能は何をするか。受け入れ条件は何か |
| | | `mockups/<S番号>_<名前>.svg` | 操作すると画面はどう動くか |
| | `design/` | — | どう作るか |
| | | `screen-flow.md` | 画面はどうつながっているか |
| | | `screens/<S番号>_<名前>.md` | この画面には何 ( どの機能 ) が載っているか |
| | | `features/<F番号>_<名前>.md` | この機能はどう作る設計か。単体テストで何を確かめるか |
| | `test-design/` | — | どう確かめるか |
| | | `scenario-test.md` | ユーザーシナリオどおりにアプリを使えるか |
| | | `integration-test.md` | 機能同士のつなぎ目は正しく動くか |
| `work/` | — | — | 何の作業がどう進んでいるか |
| | `tasks.md` | — | どんな作業があるか |
| | `progress.md` | — | 今どこまで進んだか |
| | `plans/` | `<T番号>_<名前>.md` | この作業で何をするか・しないか。何を確認すれば終わりか |
| | `adr/` | `<T番号>_<判断の名前>.md` | なぜこの判断にしたか。他にどんな案があったか |
| | `reports/` | `<T番号>_<名前>.md` | この作業は計画どおりに終わったか。承認はいつ得たか |
| `guide/` | — | — | 書く人が何を・どう書くか |
| | `write-rules/` | `common.md` と、`docs/` と同じ階層のファイル | この書類は誰が書き、各節に何を書けばよいか |
| | `templates/` | `<書類の種類>.md` | この種類の書類は、どの見出しで書き始めればよいか |
| | `coding.md` | — | コードはどう書けばよいか |
| | `work-safety.md` | — | 作業で何に気をつければよいか |
| | `cloud-setup.md` | — | クラウドで検証するには何を整えればよいか |
| | `check-failures.md` | — | check が失敗したら、自分で直すか報告するか |

### 補足
- **番号の付け方：** 3種類の番号で書類を結び付ける

  | 番号 | 何の番号か | 付ける書類 | 例 |
  |---|---|---|---|
  | S番号 | 画面 | `mockups/`・`screens/` | `S1_item-list.md` |
  | F番号 | 機能 ( 受け入れ条件は F1-1 など ) | `spec.md`・`features/`・テストのコメント | `F1_item-list.md` |
  | T番号 | 作業 ( タスク ) | `tasks.md`・`progress.md`・`plans/`・`adr/`・`reports/` | `T010_item-list.md` |

  - 番号を付けると、名前が似ていても何の書類か分かる ( 例：画面 `S1_item-list.md` と機能 `F1_item-list.md` )
- **`work-safety.md` の名前：** 製品のセキュリティ ( アプリの安全 ) と紛れないよう、「作業の安全」と分かる名前にする
- **設計書を画面と機能に分ける理由：** 「画面を作る」作業と「機能を実装する」作業を分けるためである。
  - 画面の設計書は、画面の構成と、載せる機能の F番号だけを持つ。機能の中身は機能の設計書にある
  - 画面 A の機能 X を変えるときは、機能 X の設計書だけを直す。画面の設計書は変わらないので、影響の範囲が小さい
- **plans・adr・reports の T番号：** 3つは T番号で結び付くが、ファイルの数は違う
  - plans と reports は、タスクごとに1つ
  - adr は、1つのタスクでも判断が複数あれば複数のファイルになる。1つにまとめると大きくなるため、判断ごとに分ける。共通なのは T番号だけである
- **`docs/` の外の書類：** `AGENTS.md`・`CLAUDE.md`・`.claude/agents/` は AI のルールの入口である。場所はツールが決めている。詳しい内容 ( コーディング規約・書類ごとの記載ルールなど ) は `guide/` にある

## 4. guide 作り方の書類の中身

| 書類 | 持つもの |
|---|---|
| `write-rules/` | 書類の種類ごとの記載ルール ( 目的・書く人と変えてよい人・各節に書くこと・確かめ方 )。`docs/` と同じ階層に置き、書類に共通の決まり ( 文章の書き方・番号の付け方・ひな形の使い方など ) は `common.md` に置く |
| `templates/` | 見出しと各節の1行の手がかりだけのひな形 |
| `coding.md` | コーディング規約 |
| `work-safety.md` | 作業の安全のルール ( 秘密情報・公開リポジトリ・事前に確認が必要な操作 ) |
| `cloud-setup.md` | クラウドの検証環境の準備 ( ネットワークの許可・セットアップスクリプト・SDK ) |
| `check-failures.md` | `scripts\check.ps1` が失敗したときの扱い ( 自分で直してよいもの・直さずに報告するもの ) |

## 5. 書類のつながり

### 5.1 app 製品の書類 ( S番号と F番号でつながる )

```mermaid
erDiagram
  OVERVIEW ||--|{ FEATURE : "概念を機能に具体化する"
  CONCEPT ||--|{ SCENARIO : "具体化する"
  SCENARIO }|--|{ FEATURE : "使う機能"
  FEATURE ||--|{ AC : "受け入れ条件 F1-x"
  MOCKUP }|--|{ FEATURE : "動作イメージを示す"
  SCREEN_FLOW ||--|{ SCREEN : "遷移でつなぐ"
  MOCKUP ||--|| SCREEN : "S番号で1対1"
  SCREEN }|--|{ FEATURE_DESIGN : "載せる機能を F番号で参照"
  FEATURE ||--|| FEATURE_DESIGN : "F番号で1対1"
  SCENARIO ||--|{ SCENARIO_TEST : "確かめる"
  FEATURE }|--|{ INTEGRATION_TEST : "機能間の連動を確かめる"
  FEATURE_DESIGN ||--|{ UNIT_TEST : "単体テスト設計の節"
  AC ||--|{ UNIT_TEST : "確かめる テストのコメント // F1-x"
```

| 名前 | 実体 |
|---|---|
| OVERVIEW | `overview.md` |
| CONCEPT | `concept.md` |
| SCENARIO | `scenarios.md` の1シナリオ |
| FEATURE | `spec.md` の1機能 ( F番号 ) |
| AC | 受け入れ条件 ( F1-1 など ) |
| MOCKUP | `mockups/<S番号>_<名前>.svg` の1枚 |
| SCREEN_FLOW | `screen-flow.md` |
| SCREEN | 画面の設計書 ( `screens/S1_item-list.md` など ) |
| FEATURE_DESIGN | 機能の設計書 ( `features/F1_item-list.md` など ) |
| SCENARIO_TEST | シナリオテストの1項目 |
| INTEGRATION_TEST | 結合テストの1項目 |
| UNIT_TEST | 単体テストの1項目 ( とテストのコード ) |

### 5.2 work 作業の書類 ( T番号でつながる )

```mermaid
erDiagram
  TASK ||--|{ PROGRESS : "T番号機能実装は -1〜-3 の3行"
  TASK ||--o| PLAN : "作業前1つ"
  TASK ||--o{ ADR : "作業中の判断判断ごとに1つ"
  TASK ||--o| REPORT : "作業後1つ"
  TASK ||--o{ APP_DOC : "作る・直す"
  TASK |o--o| FEATURE : "機能実装は T010 = F1 など"
  WRITE_RULE ||--|{ APP_DOC : "書き方を決める書類の種類ごと"
  WRITE_RULE ||--|{ PLAN : "書き方を決める書類の種類ごと"
  WRITE_RULE ||--o| TEMPLATE : "コピーするひな形を示す"
```

- `WRITE_RULE` は `guide/write-rules/` の記載ルール、`TEMPLATE` は `guide/templates/` のひな形。どちらも書類の種類ごとにある ( 数が増える書類も、種類ごとに1つ )
- 製品の書類は S番号と F番号で、作業の書類は T番号でつながる
- 2つは、機能実装のタスクでだけ結び付く ( 例：T010 ↔ F1 )
- 書類の工程の成果物 ( `concept.md` など ) は製品の書類である。それを作るのが作業 ( タスク ) である

## 6. 3つのテストの違い

| テスト | 確かめること | 例 | 設計の置き場 |
|---|---|---|---|
| 単体テスト | 1つの機能の中の部品が、単独で正しく動く | 空の入力は保存できない ( F2-3 ) | 機能の設計書の「単体テスト設計」 |
| 結合テスト | 機能間の連動：ある機能の結果が、別の機能に正しく伝わる | 作成 ( F2 ) したデータが一覧 ( F1 ) に出る。削除 ( F4 ) したデータが一覧 ( F1 ) から消える | `integration-test.md` |
| シナリオテスト | 利用者の使い方の流れどおりに、アプリが使える | 起動 → 作る → 直す → 消す、を通して行える | `scenario-test.md` |

- 単体テストは、1つの機能の中だけを見る。ほかの機能とのつながりは確かめない
- 結合テストは、機能と機能のつなぎ目を見る
- シナリオテストは、つなぎ目ではなく「利用者の目的が果たせるか」を見る
