# MemoApp 技術スタック

- 調べた日: 2026-12-13
- 決めた経緯: `docs/plans/2026-12-13-tech-stack.md`（開発者が 2026-12-13 に承認）
- 版の番号について: この文書に出てくる版の番号は「2026-12-13 時点で確認した版」で、参考として書いている。実際に使う版は、プロジェクトを作るときに `libs.versions.toml` で決める。版の番号は `libs.versions.toml` にだけ書く。

## 選ぶときの方針
- 1人が使う、画面が3つの小さなアプリなので、入れるものは最小限にする。
- AI が実装するので、Google の公式ガイドが勧めていて、資料が多く、決まった書き方があるものを選ぶ。
- 保守しやすいように、Google 公式（androidx）の安定版を基本にし、外部ライブラリは増やさない。

## 2-1. 言語
- 決めたこと: Kotlin
- 理由: 公式が第一に勧めている。Jetpack Compose と Room 3 は Kotlin が前提。
- 選ばなかった候補:
  - Java: Compose と Room 3 が Kotlin を前提にしていて使えない、または使いにくい。

## 2-2. UI
- 決めたこと: Jetpack Compose + Material 3。Compose のライブラリの版は Compose BOM で合わせる。
- 理由: 新しいアプリに公式が勧めている。画面で使う部品がそろっている。
  - 一覧画面・ゴミ箱画面の横スワイプ（削除・復元）: SwipeToDismissBox
  - 編集画面の破棄の確認: AlertDialog
  - 一覧画面の「⋮」メニュー: DropdownMenu
- 選ばなかった候補:
  - XML の View: 新しいアプリには公式が Compose を勧めている。今の資料も Compose が中心。

## 2-3. 画面遷移
- 決めたこと: Navigation 3
- 理由: 2025年11月に安定版になり、公式が移行を勧めている。前の画面の並び（バックスタック）を自分で持つリストとして扱うので、一覧画面・編集画面・ゴミ箱画面の3つなら分かりやすい。
- 使う部品: navigation3-runtime、navigation3-ui に、lifecycle-viewmodel-navigation3、lifecycle-viewmodel-compose、lifecycle-runtime-compose と kotlinx-serialization（画面のキーの保存に使う。通信のためではない）を足す（`docs/architecture.md` の 11）。
- 選ばなかった候補:
  - Navigation Compose 2.x: 公式は Navigation 3 への移行を勧めている。これから作るなら移行の手間が要らない Navigation 3 にする。
  - 自分で画面を切り替える: 戻る操作や画面の状態の保存を自分で書くことになり、決まった書き方から外れる。

## 2-4. データ保存
- 決めたこと: Room 3.0（端末の中だけに保存する）
- 理由: 更新日時・削除日時の新しい順の並び、ゴミ箱に入っているかの区別、削除から7日たったメモの一括の自動削除が、SQL で素直に書ける。新しく作るので、移行の要らない 3.0 にする。
- 使う部品: room3-runtime、room3-compiler（KSP）、SQLite のドライバーは AndroidSQLiteDriver（端末に入っている SQLite を使う）（`docs/architecture.md` の 11）。
- 選ばなかった候補:
  - Room 2.8: 今から使うと、いずれ 3.0 への移行が要る。
  - DataStore やファイルに保存: 並び替えや、条件をつけた削除を自分で書くことになる。

## 2-5. 設計の型
- 決めたこと: 公式推奨の最小構成
  - 画面ごとに ViewModel と UiState（StateFlow で渡す）
  - データは MemoRepository 1つ
  - ドメイン層（UseCase）は作らない
  - 決まり（本文が空なら保存しない、自動削除の境目など）は、純粋な関数として MemoRules 1か所にまとめる。MemoRules が 500 行を超えそうになったら UseCase を置く形に移る
- 理由: 画面が3つ、データがメモだけなので、これで足りる。公式ガイドの形なので、AI が迷わない。決まりを1か所にまとめると、AI が決まりを足すときに置き場所がぶれず、端末なしで確かめやすい。500 行の条件は、1 ファイルが大きすぎると、ファイル全体を読んでから作業するのが難しくなるため（詳しくは `docs/architecture.md` の 1）。
- 選ばなかった候補:
  - MVI 系のライブラリ: 外部ライブラリが増え、このアプリの大きさには重い。
  - ViewModel を使わない: 画面の向きが変わったときなどに状態が消えやすく、公式の形から外れる。

## 2-6. 依存性注入
- 決めたこと: 手動 DI（AppContainer 1つ）
- 理由: 渡すものはデータベース、MemoRepository、時計（Clock）だけで、手で書いても短い。
- 選ばなかった候補:
  - Hilt: 版の組み合わせ（Kotlin、KSP、AGP）の縛りが増える。このアプリの大きさでは利点が小さい。
  - Koin: 外部ライブラリが増える。

## 2-7. 非同期処理
- 決めたこと: コルーチン + Flow
- 理由: Room 3 の前提。一覧画面・ゴミ箱画面は Flow でデータの変化を受け取る。
- 選ばなかった候補:
  - RxJava: 外部ライブラリが増え、Room 3 の前提と合わない。
  - LiveData: Compose と Room 3 では、コルーチン + Flow が今の標準。

## 2-8. SDK の版
- 決めたこと: compileSdk・targetSdk は 37。minSdk は 29。
- 理由: minSdk は、開発者の端末が Android 10（API 29）なので、それに合わせる。本人の端末だけで使うので、もっと古い版での確認を省ける。compileSdk・targetSdk は、2026-12-13 時点の最新（Android 17）に合わせる。
- 選ばなかった候補:
  - minSdk 24 / 26: 使う端末がないので、古い版に合わせる手間だけが増える。

## 2-9. ビルドの設定
- 決めたこと:
  - Gradle の設定は Kotlin DSL で書く
  - 版は version catalog（`libs.versions.toml`）にだけ書く
  - モジュールは `:app` だけ
  - AGP は 9 系の最新安定版
  - Room のコード生成には KSP を使う
  - アプリの入れ方: デバッグ版だけで始める。Android Studio から USB 接続で入れる（Android 10 は無線デバッグが使えない）。リリース版と署名の鍵は作らない。必要になったら足す。
- 理由: 小さなアプリに複数のモジュールは要らない。版を1か所にまとめると、上げるときに迷わない。利用者は開発者本人だけなので、配布用のリリース版は今は要らない。
- 選ばなかった候補:
  - Groovy DSL: 今の公式の資料とひな形は Kotlin DSL が中心。
  - 複数モジュール: 画面3つのアプリでは、分けても利点が小さい。
  - 署名つきのリリース版: 今は配布しないので要らない。

## 2-10. テストの道具
- 決めたこと: JUnit4 + kotlinx-coroutines-test
- 理由: 決まり（削除から7日で自動削除、更新日時・削除日時の新しい順、本文が空のメモは保存しない）を、端末なしで確かめる。現在時刻は Clock で差し替えて、7日たった状態を作る。端末で動かすテストは少しだけにする。
- 選ばなかった候補:
  - JUnit4 に Robolectric・Turbine を足す: 最初は要らない。必要になったら足す。
  - JUnit5: Android の公式の資料とひな形は JUnit4 が中心で、設定が増える。

## 2-11. lint・整形
- 決めたこと: Android Lint + ktlint
- 理由: AI が書いたコードの見た目を自動でそろえる。
- ktlint が AGP 9 で動かなければ、そのとき開発者に相談して、Android Lint だけで始める。
- 選ばなかった候補:
  - Android Lint だけ: 書き方の見た目がそろわない。
  - detekt を足す: detekt 2.0 は 2026-12-13 時点でまだアルファ。

## 2-12. 7日の自動削除
- 決めたこと: 案 A（アプリが前面に出るたびに、削除から7日たったメモをゴミ箱から消す）。WorkManager は使わない。
- 理由: 利用者はアプリを通してしかメモを見ないので、見え方は同じになる。裏で動く仕組みが要らず、テストも簡単。
- 選ばなかった候補:
  - 案 B（案 A に加えて、WorkManager で毎日消す）: アプリを開かなくても消えるが、見え方は変わらないのに仕組みが増える。
  - 案 C（AlarmManager）: 同じく仕組みが増え、正確な時刻に動かす権限などの扱いも要る。

## 2-13. 要らないと判断したもの
- ネットワーク・JSON・画像読み込みのライブラリ: 通信しない（同期・共有・アカウントは作らない）。
- DataStore: 設定の項目がない。
- Paging: 個人のメモの件数なら、全件を一覧画面に出せば足りる。
- 複数モジュール、ドメイン層（UseCase）、Hilt: 2-5・2-6・2-9 の理由。
- 多言語対応: 文字列は strings.xml にまとめるが、日本語だけ。
- クラッシュ報告・利用状況の収集: 利用者は1人。

## 2-14. 自動バックアップ
- 決めたこと: Android の自動バックアップを切る。
- 理由: `docs/product.md` の「6. 作らないもの」にある「端末が変わったときのメモの引き継ぎ」を作らない方針に合わせる。
- 選ばなかった候補:
  - そのままにする（自動バックアップを使う）: 機種変更などでメモが引き継がれることがあり、作らないものと食い違う。

## CI
- 決めたこと: GitHub Actions を使う。プルリクエストのたびに、ビルド・テスト・lint を回す。作るのは「プロジェクトの作成」の作業。
- 理由: AI が書いた変更を、マージの前に自動で確かめられる。
- 選ばなかった候補:
  - CI を使わない: 確かめるのが開発者の手元だけになり、確かめ忘れが起きやすい。

## AI が古い書き方をしやすい点
Navigation 3 と Room 3 は新しいので、AI（Claude）は前の版の書き方をしやすい。実装の前に公式ドキュメントで今の API を確かめ、決まりは `.claude/rules/` に書く。
- Room 3: 前の版から名前が変わっているものがある（例: `@TypeConverter` → `@ColumnTypeConverter`）。Room 2.x の書き方をそのまま使わない。Room 3 はコルーチン + Flow が前提。
- Navigation 3: Navigation Compose 2.x とは API が違う。前の画面の並び（バックスタック）を自分で持つリストとして扱う。2.x の NavController・NavHost の書き方をそのまま使わない。

## 確かめきれていない点
- ktlint を Gradle に組み込む方法と、AGP 9 で動くか。プロジェクトを作るときに確かめる（動かなければ 2-11 のとおり開発者に相談する）。
- Android Studio の最新版: 資料どうしで食い違っていた。プロジェクトを作るときに、開発者の Android Studio で確かめる。
- ビルドとテストが通るか: この作業の環境（Linux）には Android SDK がない見込み。プロジェクトを作る作業で、開発者の Windows 機で確かめる。

## 2026-12-13 時点で確認した版（参考）
実際に使う版は、プロジェクトを作るときに `libs.versions.toml` で決める。
- compileSdk・targetSdk: 37（Android 17）
- AGP: 9.5（9 系）
- Kotlin: 2.4.20
- Room: 3.0
- Navigation 3: 安定版（2025年11月から）
- detekt: 2.0 はアルファ（使わない）

## 情報源（2026-12-13 に確認）
- AGP 9.5 リリースノート: https://developer.android.com/build/releases/gradle-plugin
- AGP 9.0 リリースノート: https://developer.android.com/build/releases/agp-9-0-0-release-notes
- Android 17 の公開: https://developer.android.com/blog/posts/android-17-is-here
- Play の targetSdk 要件: https://developer.android.com/google/play/requirements/target-sdk ／ https://support.google.com/googleplay/android-developer/answer/11926878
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
