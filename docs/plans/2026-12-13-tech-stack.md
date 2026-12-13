# 計画: MemoApp の技術選定

- 状態: 検証済み（2026-12-13）
- 作成: planner（2026-12-13）。統括が保存した。
- 版の番号は、2026-12-13 に公式ページで確かめたもの。

## 1. 目的
docs/product.md の最初の版（F1〜F5、3つの画面、端末内だけで保存、7日で自動削除）を作るために、使う技術を決める。項目ごとに候補とおすすめを示し、開発者が承認して決める。決めた結果は、AI（Claude）が毎回迷わずに実装できる形で残す。

選ぶときの方針:
- 1人が使う、画面が3つの小さなアプリなので、入れるものは最小限にする。
- AI が実装するので、Google の公式ガイドが勧めていて、資料が多く、決まった書き方があるものを選ぶ。
- 保守しやすいように、Google 公式（androidx）の安定版を基本にし、外部ライブラリは増やさない。

## 2. 決める項目と、候補・おすすめ

| # | 項目 | 候補 | おすすめ | 理由 |
|---|---|---|---|---|
| 2-1 | 言語 | Kotlin / Java | **Kotlin** | 公式が第一に勧めている。Compose と Room 3 は Kotlin が前提 |
| 2-2 | UI | Jetpack Compose + Material 3 / XML の View | **Compose + Material 3**（版は Compose BOM で合わせる） | 新しいアプリに公式が勧めている。横スワイプ（SwipeToDismissBox）、確認（AlertDialog）、「⋮」メニュー（DropdownMenu）がそろっている |
| 2-3 | 画面遷移 | Navigation 3 / Navigation Compose 2.x / 自分で切り替える | **Navigation 3** | 2025年11月に安定版。公式が移行を勧めている。前の画面の並びをリストとして持つので、3画面なら分かりやすい |
| 2-4 | データ保存 | Room 3.0 / Room 2.8 / DataStore やファイル | **Room 3.0** | 並び順、ゴミ箱の区別、7日たったものの一括削除が SQL で素直に書ける。新しく作るなら移行の要らない 3.0 |
| 2-5 | 設計の型 | 公式推奨の最小構成 / MVI 系ライブラリ / ViewModel なし | **公式推奨の最小構成** | 画面ごとに ViewModel と UiState（StateFlow）、データは MemoRepository 1つ。ドメイン層は作らない |
| 2-6 | 依存性注入 | 手動 DI / Hilt / Koin | **手動 DI**（AppContainer 1つ） | 渡すものはデータベース、Repository、時計（Clock）だけ。Hilt は版の組み合わせの縛りが増える |
| 2-7 | 非同期処理 | コルーチン + Flow / RxJava / LiveData | **コルーチン + Flow** | Room 3 の前提 |
| 2-8 | SDK の版 | minSdk: 24 / 26 / 端末に合わせて高め | **compileSdk・targetSdk 37。minSdk は開発者の端末に合わせて高め（26 以上）** | 本人の端末だけで使うので、古い版の確認を省ける |
| 2-9 | ビルドの設定 | Kotlin DSL / Groovy DSL、1モジュール / 複数 | **Kotlin DSL、version catalog、:app だけ、AGP 9 系の最新安定版、KSP** | 小さなアプリに複数モジュールは不要。版は libs.versions.toml にだけ書く |
| 2-10 | テストの道具 | JUnit4 + coroutines-test / + Robolectric・Turbine / JUnit5 | **JUnit4 + kotlinx-coroutines-test** | 決まり（7日、並び順、空は保存しない）を端末なしで確かめる。現在時刻は Clock で差し替える。端末で動かすテストは少しだけ |
| 2-11 | lint・整形 | Android Lint だけ / + ktlint / + detekt | **Android Lint + ktlint** | AI が書いたコードの見た目を自動でそろえる。detekt 2.0 はまだアルファ |
| 2-12 | 7日の自動削除 | A: 開いたときに消す / B: A + WorkManager で毎日 / C: AlarmManager | **A** | 利用者はアプリを通してしか見ないので、見え方は同じ。裏で動く仕組みが要らず、テストも簡単 |
| 2-14 | 自動バックアップ | 切る / そのまま | **切る** | product.md の「端末が変わったときの引き継ぎ」を作らない方針に合わせる |

### 2-13. 要らないと判断したもの
- ネットワーク・JSON・画像読み込みのライブラリ（通信しない）
- DataStore（設定の項目がない）
- Paging（個人のメモの件数なら全件表示で足りる）
- 複数モジュール、ドメイン層、Hilt（上の理由）
- 多言語対応（文字列は strings.xml にまとめるが、日本語だけ）
- クラッシュ報告・利用状況の収集（利用者は1人）
- （CI は開発者の決定で使うことになった → 「6. 開発者の決定」）

### 注意点
- Navigation 3 と Room 3 は新しいので、AI が古い書き方をしやすい。Room 3 は名前が変わっている（例: @TypeConverter → @ColumnTypeConverter）。実装の前に公式ドキュメントで今の API を確かめ、決まりは .claude/rules に書く。
- ktlint を Gradle に組み込む方法と、AGP 9 で動くかは確かめきれていない。プロジェクトを作るときに確かめる。
- Android Studio の最新版は資料どうしで食い違っていた。作るときに開発者の Android Studio で確かめる。
- この作業の環境（Linux）には Android SDK がない見込み。ビルドやテストが通るかは、プロジェクトを作る作業で、開発者の Windows 機で確かめることになりそう。

## 3. 決めた結果をどこに書くか
- **CLAUDE.md「2. 技術スタック」**: 1項目1行、15行くらいまで。版の番号は書かない。最後に docs/tech-stack.md への案内を1行。
- **docs/tech-stack.md（新規）**: 項目ごとに、決めたこと、理由、選ばなかった候補とその理由、調べた日、情報源の URL。AI が古い書き方をしやすい点も書く。
- **CLAUDE.md「3. よく使うコマンド」**: 今回は書かない。プロジェクトを作る作業で、動くと確かめてから書く。
- CLAUDE.md の 4・5、.claude/rules/: 次の作業で扱う。

## 4. この作業の範囲

### やること
1. 開発者が、2 のおすすめを承認するか、変えるかを決める（6 の質問に答える）。
2. implementer が、承認された内容で docs/tech-stack.md を作る。
3. implementer が、CLAUDE.md の「2. 技術スタック」の ToDo を、短い一覧に置き換える。

### やらないこと
- Android プロジェクトのひな形づくり（次の作業）
- CLAUDE.md の 3・4・5・9 の書き換え、.claude/rules/ の作成
- ライブラリの版の確定（プロジェクトを作るときの最新安定版で決める）
- docs/product.md の変更（必要になったら、別の小さな作業として開発者に確かめる）

### 変えるファイル
- CLAUDE.md（「2. 技術スタック」だけ）
- docs/tech-stack.md（新規）
- docs/plans/2026-12-13-tech-stack.md（この計画。状態を統括が更新する）

### 完了条件（verifier が確かめる）
1. docs/tech-stack.md に 2-1〜2-14 の全項目があり、各項目に「決めたこと／理由／選ばなかった候補」がある。内容が開発者の承認したとおりである。
2. docs/tech-stack.md に、調べた日（2026-12-13）と情報源の URL がある。
3. CLAUDE.md「2. 技術スタック」から ToDo が消え、docs/tech-stack.md と食い違いがなく、版の番号がなく、15行くらいまでで、docs/tech-stack.md への案内がある。
4. CLAUDE.md の 2 以外の章と docs/product.md が変わっていない（git diff で確かめる）。
5. 用語が docs/product.md の「7. 用語」と合っている。
6. 「作らないもの」（同期、アカウント、引き継ぎなど）とぶつかる技術を採用していない。

## 5. 開発者に聞くこと
1. 使っている端末の Android の版（minSdk を決める）
2. Room 3.0 と 2.8 のどちらにするか（おすすめ 3.0）
3. 7日の自動削除は、開いたときに消えていれば十分か（案 A）、開かなくても消えていてほしいか（案 B）
4. 自動バックアップを切ってよいか
5. アプリの入れ方: デバッグ版を Android Studio から入れるだけでよいか、署名つきのリリース版も作りたいか
6. lint・整形: ktlint まで入れるか、最初は Android Lint だけにするか
7. CI（GitHub Actions）を使うか
8. （次の作業）プロジェクトを Android Studio の「Empty Activity」ひな形で作ってから AI が直すか、AI がファイルを全部書くか
9. 「3. よく使うコマンド」は、プロジェクトを作る作業で、動くと確かめてから書く、でよいか

## 6. 開発者の決定（2026-12-13）
2 のおすすめを承認。5 の質問への答えは次のとおり。これが 2 の表より優先する。

1. minSdk: **29**（開発者の端末が Android 10）。compileSdk・targetSdk は 37。
2. データ保存: **Room 3.0**
3. 7日の自動削除: **案 A**（アプリを開いたときに消す。WorkManager は使わない）
4. 自動バックアップ: **切る**
5. アプリの入れ方: **デバッグ版だけ**で始める（USB 接続。Android 10 は無線デバッグが使えない）。リリース版・署名の鍵は作らない。必要になったら足す。
6. lint・整形: **Android Lint + ktlint**。ktlint が AGP 9 で動かなければ、そのとき開発者に相談して Android Lint だけで始める。
7. CI: **GitHub Actions を使う**。PR のたびにビルド・テスト・lint を回す。作るのは「プロジェクトの作成」の作業。
8. プロジェクトの作り方（次の作業）: **開発者が Android Studio のひな形で作り、AI が直す**。
9. 「3. よく使うコマンド」: プロジェクトの作成の作業で、動くと確かめてから書く。

## 7. 情報源（2026-12-13 に確認）
- AGP 9.5 リリースノート: https://developer.android.com/build/releases/gradle-plugin
- AGP 9.0 リリースノート: https://developer.android.com/build/releases/agp-9-0-0-release-notes
- Android 17 の公開: https://developer.android.com/blog/posts/android-17-is-here
- Play の targetSdk 要件: https://developer.android.com/google/play/requirements/target-sdk / https://support.google.com/googleplay/android-developer/answer/11926878
- Kotlin 2.4.0: https://blog.jetbrains.com/kotlin/2026/06/kotlin-2-4-0-released/ ／ 2.4.20: https://kotlinlang.org/docs/whatsnew2420.html
- Compose BOM: https://developer.android.com/develop/ui/compose/bom
- Compose Material 3: https://developer.android.com/jetpack/androidx/releases/compose-material3
- Navigation 3 安定版: https://android-developers.googleblog.com/2025/11/jetpack-navigation-3-is-stable.html ／ https://developer.android.com/jetpack/androidx/releases/navigation3
- Room 3.0: https://developer.android.com/jetpack/androidx/releases/room3 ／ https://android-developers.googleblog.com/2026/03/room-30-modernizing-room.html
- Room 2.x: https://developer.android.com/jetpack/androidx/releases/room
- WorkManager: https://developer.android.com/jetpack/androidx/releases/work
- Dagger/Hilt: https://github.com/google/dagger/releases ／ https://developer.android.com/jetpack/androidx/releases/hilt
- Koin: https://insert-koin.io/docs/support/releases
- detekt 2.0: https://detekt.dev/changelog-2.0.0/ ／ https://detekt.dev/docs/introduction/migration
- Android Studio と AGP: https://developer.android.com/studio/releases ／ https://developer.android.com/build/releases/about-agp
