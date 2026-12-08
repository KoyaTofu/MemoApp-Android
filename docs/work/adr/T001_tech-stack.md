# ADR T001_tech-stack: 技術スタック

- 状態：承認済み ( テンプレートから引き継いだ判断 )
- 日付：YYYY-MM-DD ( プロジェクトを作った日 )

## 背景
自分で使う小さな Android アプリを、AI と一緒に作る。テンプレートから始めるので、既定の技術を決めておく。アプリに合わなければ、新しい ADR で変える。

## 決定
- UI：Jetpack Compose + Material3 ( XML レイアウトは使わない )
- 保存：Room ( 端末内 )
- 画面遷移・状態：Navigation Compose、ViewModel + StateFlow
- DI：ライブラリを使わず手書き ( `Application` で Repository を作り、ViewModel のファクトリーに渡す )
- テスト：JUnit4 + Robolectric ( PC 上で画面のテストまで動かす )
- minSdk 29 / compileSdk・targetSdk 37
- ライブラリの版は `gradle/libs.versions.toml` だけで管理する

## 検討した他の案
| 案 | 良い点 | 選ばなかった理由 |
|---|---|---|
| Hilt | 大きくなっても依存の管理が楽 | 小さなアプリには仕組みが重い。注釈やモジュールの管理が増え、ビルドも遅くなる |
| DataStore / ファイル保存 | 依存が少ない | 一覧の並べ替えや1件の更新・削除は Room のほうが素直 ( 設定値だけなら DataStore でよい ) |
| XML レイアウト | ネット上の解説が多い | 新しく作るなら Compose が標準。テストも書きやすい |
| 実機・エミュレーターでの UI テスト | 本物の環境で確かめられる | 遅く、AI が1コマンドで回せない。手での確認はシナリオテストで行う |

## 結果
- 依存が少なく、AI が `scripts\check.ps1` 1つで lint とテストを回せる
- Robolectric を SDK 36 で動かすため、テストに Java 21 が必要
- Room・Navigation Compose は、テンプレートにはまだ入っていない。土台の製造で入れる ( 依存の追加は開発者の承認が必要 )
- minSdk は対象の端末に合わせて見直す
- 画面やデータが増えて手書きの DI がつらくなったら、Hilt の導入を新しい ADR で検討する
