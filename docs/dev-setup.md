# 開発の準備

開発者の PC（Windows）で、実機を Android Studio につなぐための手順と注意。

## 1. 実機を Wi-Fi デバッグでつなぐ
USB でつながらないときも、Wi-Fi デバッグで同じように実行・デバッグできる（Android 11 以上）。

### 最初の一回（ペア設定）
1. PC とスマホを、同じ Wi-Fi の**プライマリのネットワーク**につなぐ。ゲスト用や別の帯のネットワークだと、ペア設定が `protocol fault` などで失敗する。
2. スマホで「設定 → 開発者向けオプション → ワイヤレス デバッグ」をオンにする。
3. 「ペア設定コードによるデバイスのペア設定」を開き、表示された IP アドレス・ポート・6 桁のコードを使う。
4. PC で（**PowerShell**）:

   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" pair <IPアドレス>:<ペア用のポート>
   ```

   コードを聞かれたら 6 桁のコードを入れる。

Android Studio の「Pair Devices Using Wi-Fi」（QR コード）でもよい。

### 毎回の接続
1. 「ワイヤレス デバッグ」の画面に出ている「IP アドレスとポート」（ペア用とは別のポート）を見る。
2. PC で（**PowerShell**）:

   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" connect <IPアドレス>:<接続用のポート>
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" devices
   ```

   `devices` に端末が `device` と出れば、Android Studio の実行先に出る。

## 2. 注意
- 接続用のポートは、スマホの再起動やワイヤレス デバッグのオン・オフで変わる。つながらないときは、画面のポートを見直して `connect` し直す。
- `adb` は PATH に入っていないので、上のように完全なパスで呼ぶ。`&` と `$env:` は PowerShell の書き方で、コマンド プロンプト（cmd）では動かない。cmd を開いてしまったときは、先に `powershell` と打つ。
- A73（OPPO）は、2026-12 の時点で USB では PC に認識されない（ケーブルと PC は別のスマホで問題なし。原因は未解決）。Wi-Fi デバッグを使う。
