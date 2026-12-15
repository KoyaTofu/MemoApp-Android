# 計画: プロジェクトの作成（ひな形を整える）

- 状態: 検証済み（2026-12-15。verifier 2 回目で合格。CI と開発者の確認は PR のあと）
- 作成: メインエージェント（2026-12-15）
- もとにするもの: 開発者が push したひな形（ブランチ `project-template`、コミット 590e712）、docs/tech-stack.md、docs/architecture.md

## 1. 目的
Android Studio のひな形を、技術選定（docs/tech-stack.md）とアーキテクチャ（docs/architecture.md）の決定に合わせて整え、ビルド・テスト・lint が手元と GitHub Actions で毎回同じように回る状態にする。アプリの機能（メモの画面や保存）はまだ作らない。

## 2. ひな形の今の状態（読んで分かったこと）
- AGP 9.5.3、Gradle 9.6.0、compileSdk・targetSdk 37、minSdk 29、パッケージ `com.koyatofu.memoapp`。決定どおり。
- Kotlin（Compose Compiler プラグイン）2.2.10、Compose BOM 2026.02.01、core-ktx 1.10.1、lifecycle 2.6.1、activity-compose 1.8.0 など、部品の版が古い。
- Gradle を動かす JDK を 25 に指定し、手元にないときは foojay から取ってくる設定（`gradle/gradle-daemon-jvm.properties`）。Android Studio 同梱の JDK は 21。
- 自動バックアップが有効（`android:allowBackup="true"`）。決定は「切る」。
- リリース版で R8（コードの縮小）が有効。決定は「デバッグ版だけ。R8 は最初は使わない」。
- `gradlew` に実行の権限が付いていない（Windows から commit したため）。Linux の CI で動かない。
- ktlint、CI、使う部品（Room 3、Navigation 3 など）はまだ入っていない。

## 3. やること
1. **部品の版を最新の安定版にする**: libs.versions.toml の版を、作業する日の最新の安定版（alpha・beta・rc を除く）にする。調べ方は Google Maven と Maven Central の maven-metadata.xml。調べた版と日付は、この計画の「8. 作業の記録」に書く。
2. **使う部品を入れる**（docs/architecture.md の 11 のとおり）: Room 3（runtime、compiler を KSP で）、SQLite のドライバー（必要なら sqlite-framework）、Navigation 3（runtime、ui）、lifecycle-viewmodel-navigation3、lifecycle-viewmodel-compose、lifecycle-runtime-compose、kotlinx-serialization（プラグインと core）、kotlinx-coroutines-test（テスト用）、KSP プラグイン。まだコードでは使わないが、組み合わせでビルドが通ることを先に確かめる。
3. **Gradle を動かす JDK を 21 にする**: Android Studio 同梱の JDK と、CI と、この作業環境で同じ版にそろえ、ダウンロードを要らなくする。
4. **自動バックアップを切る**: `android:allowBackup="false"` にする。Android 12 以降の端末間の移行も止めるため、`data_extraction_rules.xml` でクラウドのバックアップと端末間の移行の両方を除外する。使わなくなった `backup_rules.xml` は消す。
5. **R8 を使わない形にする**: リリース版の `optimization` の設定と `keepRules/rules.keep` を消す。
6. **ktlint を入れる**: Gradle から `ktlint` の確認と整形ができるようにする。組み込み方（Spotless か ktlint-gradle）は、AGP 9 と Gradle の configuration cache で動くほうを選ぶ。整形の決まりは `.editorconfig` に書く（流儀は 7 の質問 2。Composable の関数名を大文字で始めてよいようにする）。
7. **`gradlew` に実行の権限を付ける**（`git update-index --chmod=+x gradlew`）。
8. **GitHub Actions を作る**（`.github/workflows/ci.yml`）: PR のたびと main への push で、ktlint の確認・Android Lint・単体テスト・デバッグ版のビルドを回す。JDK は 21。
9. **CLAUDE.md「3. よく使うコマンド」を埋める**: 手元で動くと確かめたコマンドだけを書く（Windows の PowerShell と Linux の両方）。
10. **実機の接続の手順を書き残す**: `docs/dev-setup.md`（新規）に、Wi-Fi デバッグの手順と注意（PC とスマホを同じプライマリのネットワークに、ポートは再起動で変わる）、PowerShell で adb を呼ぶ書き方を書く。CLAUDE.md の「4. フォルダ構成」には足さない（Best practices の「ファイル配置を書き足さない」）。
11. **この作業環境で確かめる**: コンテナに Android SDK を入れ（SinMemo と同じ手順。リポジトリには入れない）、9 のコマンドを全部走らせる。

## 4. やらないこと
- アプリの機能（メモ、画面、DB、画面遷移）のコード。MemoApplication・AppContainer なども作らない（画面の詳細と実装の作業で作る）。
- ひな形の `MainActivity`（Hello Android）とサンプルのテスト（`ExampleUnitTest`、`ExampleInstrumentedTest`）の書き換え。テストの仕組みが動くことの確かめに使い、実装の作業で置き換える。
- アプリのアイコン、テーマの色。
- リリース版・署名の鍵。
- フックによる決まりの強制。
- docs/product.md、docs/architecture.md の変更。

## 5. 変えるファイル
- 変更: `gradle/libs.versions.toml`、`build.gradle.kts`、`app/build.gradle.kts`、`gradle/gradle-daemon-jvm.properties`、`app/src/main/AndroidManifest.xml`、`app/src/main/res/xml/data_extraction_rules.xml`、`CLAUDE.md`（3 章だけ）、`gradlew`（権限だけ）
- 削除: `app/src/main/res/xml/backup_rules.xml`、`app/src/main/keepRules/rules.keep`
- 新規: `.editorconfig`、`.github/workflows/ci.yml`、`docs/dev-setup.md`
- 必要なら: `settings.gradle.kts`（プラグインの取得先）、`gradle/wrapper/*`（Gradle の版を上げる場合）
- この計画ファイル

## 6. 完了条件
1. この作業環境で、CLAUDE.md「3.」に書いたコマンド（ktlint の確認、`lintDebug`、`testDebugUnitTest`、`assembleDebug`）が、すべて終了コード 0 で終わる。
2. PR で GitHub Actions が動き、すべての手順が成功する（PR のチェックが緑）。
3. libs.versions.toml の各版が、「8. 作業の記録」に書いた日の最新の安定版である（maven-metadata.xml と照らす）。版の番号は libs.versions.toml にだけあり、`app/build.gradle.kts` などに直接書かれていない。
4. 3 の 2 の部品がすべて libs.versions.toml に定義され、`app/build.gradle.kts` から使われている。Room は `androidx.room3`、KAPT を使っていない。
5. マニフェストが `android:allowBackup="false"`。`data_extraction_rules.xml` が cloud-backup と device-transfer の両方を除外している。`backup_rules.xml` がない。
6. `app/build.gradle.kts` に `optimization` の設定がなく、`keepRules` のフォルダがない。
7. `git ls-files -s gradlew` の権限が `100755`。
8. 負のケース: わざと整形を崩した Kotlin のファイルで、ktlint の確認が失敗する（確かめたら元に戻す）。
9. CLAUDE.md の差分が「3.」の中だけ。docs/product.md、docs/architecture.md、docs/tech-stack.md、`.claude/` が変わっていない。
10. `.idea/`、`local.properties`、`build/` がリポジトリに入っていない。
11. 開発者の確認（PR のあと、開発者が行う）: Android Studio で同期と「Make Project」が通り、A73 で起動して「Hello Android!」が出る。

## 7. 開発者に確かめること
1. **部品を今まとめて入れてよいか**: まだコードで使わない部品（Room 3、Navigation 3 など）を、この作業で入れる。おすすめは入れる（新しい部品どうしの組み合わせでビルドが通るかを、機能を作る前に確かめられる）。
2. **ktlint の整形の流儀**: `android_studio`（Android Studio の整形と同じ。おすすめ）か、`ktlint_official`（ktlint の推奨。少し厳しい）か。
3. **Android Studio の版と「Make Project」**: Rabbit 3 に更新したか、「Make Project」が通ったか（ひな形のときの結果）。

## 開発者の決定（2026-12-15）
1. 部品はまとめて入れる。
2. ktlint の流儀は `ktlint_official`。
3. Android Studio は最新。ひな形はビルドでき、A73 で「Hello Android!」が出た（2026-12-14）。

## 8. 作業の記録
### 版（2026-12-15 に maven-metadata.xml で調べた最新の安定版）
| 部品 | 版 |
|---|---|
| AGP | 9.5.3 |
| Gradle（wrapper） | 9.9.4（9.6.0 から上げた。sha256 を wrapper に書いた） |
| Kotlin（Compose Compiler・serialization プラグイン） | 2.5.0 |
| KSP | 2.3.15 |
| core-ktx | 1.19.1 |
| activity-compose | 1.13.0 |
| lifecycle（runtime-ktx・runtime-compose・viewmodel-compose・viewmodel-navigation3） | 2.11.1 |
| Compose BOM | 2026.12.00 |
| Room 3（room3-runtime・room3-compiler） | 3.0.3 |
| sqlite-framework | 2.7.1 |
| Navigation 3（runtime・ui） | 1.2.2 |
| kotlinx-serialization-core | 1.13.0 |
| kotlinx-coroutines-test | 1.11.0 |
| JUnit4 | 4.13.2 |
| androidx.test.ext:junit | 1.3.0 |
| espresso-core | 3.7.0 |
| Spotless（ktlint の組み込み） | 8.12.0 |
| ktlint | 1.8.0 |

GitHub Actions: actions/checkout v7、actions/setup-java v6（temurin 21）、gradle/actions/setup-gradle v6、actions/upload-artifact v7（2026-12-15 の最新のメジャー版）。

### 計画から外れた点・作業中に決めたこと
1. **compileSdk を 37.2 にした**（`release(37) { minorApiLevel = 2 }`）。Compose BOM 2026.12.00 の部品が「compileSdk 37.1 以上」を求め、37.0 ではビルドが止まった（checkDebugAarMetadata）。API 37 の小改訂で、targetSdk 37・minSdk 29 は変えていない。37.2 は今の安定版の最新。
2. **ひな形のコードを ktlint で整形した**（`spotlessApply`）。`MainActivity.kt`、`ui/theme/*.kt`、`app/build.gradle.kts` など。動きは変えていない。サンプルのテスト 2 つは、ktlint_official が `import org.junit.Assert.*`（ワイルドカード）を禁じるので、`assertEquals` を名指しする import に直した。テストの中身は変えていない。
3. 組み込み方は **Spotless** を選んだ（AGP 9・Gradle 9.9.4 の configuration cache で動いた）。ktlint の確認のコマンドは `spotlessCheck`。
4. **settings.gradle.kts の foojay（JDK を自動で取ってくるプラグイン）を外した**。3 の 3（JDK のダウンロードを要らなくする）と、完了条件 3（版の番号は libs.versions.toml にだけ）に合わせるため。verifier の 1 回目の検証で見つかった。JDK 21 は Android Studio・CI・この作業環境のどれにもある。
5. Android Lint の警告（エラーではない）が 9 件残る。ひな形の使っていない色 7 件（UnusedResources）、Activity の label の重複 1 件（RedundantLabel）、Android 11 以下向けの `fullBackupContent` がない 1 件（DataExtractionRules）。最後のものは、`allowBackup="false"` が Android 11 以下でバックアップをすべて止めるので、計画どおり `backup_rules.xml` は作らない。前の 2 つはひな形の後片付けとして、実装の作業で扱う。

### この作業環境での確認（2026-12-15）
- `./gradlew spotlessCheck lintDebug testDebugUnitTest assembleDebug`: 終了コード 0（BUILD SUCCESSFUL、単体テスト 1 件成功、`app-debug.apk` ができた）。
- `./gradlew spotlessApply`: 終了コード 0（整形済みなので差分なし）。
- Windows の `.\gradlew.bat` は、この作業環境では動かせない。開発者の確認（完了条件 11）のときに PowerShell で 1 回走らせてもらう。
- 負のケース: `MainActivity.kt` の末尾に `fun  broken( ) {val x=1}` を足すと `spotlessCheck` が終了コード 1（format violations）。元に戻すと 0。
