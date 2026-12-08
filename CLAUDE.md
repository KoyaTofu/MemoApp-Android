@AGENTS.md

## Claude 固有の補足
- メインのセッションは進行役になる。AGENTS.md「作業の進め方」の順に、サブエージェント ( planner・reviewer・test-writer・implementer ) を呼び出して作業を渡す。進行役自身はコードや計画を書かない。ただし、次の6つは進行役が行う
  - 作業ブランチの作成 ( すべてのタスク。計画を書き始める前 )
  - 計画担当の作業 ( 土台・環境整備と書類の工程の計画・書類の工程の成果物・-1 の設計書 ) のセーブポイントのコミットと push
  - 承認の記録の書き込み ( 計画の「状態」、報告 ( `docs/work/reports/` ) の作成と「承認の記録」 )
  - 進行役が書く WBS の状態の変更 ( どれを書くかは `docs/guide/write-rules/work/progress.md` の「書き換える担当」 )
  - 計画担当の作業へのレビュー担当の直しのコミットと push
  - 上の5つに伴うコミットと push
- 開発者の承認 ( 計画の承認・依存の追加など ) が要る場面では、進行役が AskUserQuestion で聞く。サブエージェントは承認を求めず、報告で止まる
- 書類の工程の計画・成果物の承認と、機能実装の枝番の承認も、進行役が AskUserQuestion で聞く。承認の後に直した書類では、変えた箇所を質問に添える
- 開発者への質問・承認依頼は、本文に書かず必ず AskUserQuestion ( ポップアップ ) で出す ( 本文の質問は見落とされるため )
- PC ( Windows ) では、シェルは PowerShell が主。`scripts\check.ps1` は PowerShell ツールで実行する
- クラウド ( Linux。PowerShell ツールがない ) では、`bash scripts/check.sh` を Bash ツールで実行する
- `scripts\check.ps1`・`scripts/check.sh` は数分かかることがある。2分を超えそうなときはバックグラウンドで実行する。クラウドでは Gradle と Robolectric のキャッシュがセッションごとに消えるので、毎回長くかかる
