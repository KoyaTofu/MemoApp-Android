# Android lint・ktlint・単体テストをまとめて実行する ( AGENTS.md「コマンド」 )
# 使い方: powershell -ExecutionPolicy Bypass -File scripts\check.ps1 [追加の Gradle 引数]
#
# - Robolectric ( SDK 36 ) は Java 21 が必要。JAVA_HOME → Android Studio 同梱の JBR の順に、使える Java 21 以上を探す
#   - Android Studio は更新のときに「Android Studio1」などの別のフォルダーに入ることがあるため、
#     「Android Studio*」のフォルダーをすべて候補にする
#   - 更新の消し残しで中身が欠けた JBR を避けるため、java.exe だけでなく lib\jvm.cfg と release の版も確かめる
# - ANDROID_HOME が未設定なら既定の SDK の場所を使う
$ErrorActionPreference = "Stop"

# JDK のフォルダーが、中身がそろった Java 21 以上なら $true を返す
function Test-Java21 {
    param([string]$JavaHome)
    if (-not $JavaHome) { return $false }
    foreach ($file in @("bin\java.exe", "lib\jvm.cfg", "release")) {
        if (-not (Test-Path -LiteralPath (Join-Path $JavaHome $file))) { return $false }
    }
    $release = Get-Content -LiteralPath (Join-Path $JavaHome "release") -Raw
    if ($release -notmatch 'JAVA_VERSION="(\d+)') { return $false }
    return ([int]$Matches[1] -ge 21)
}

$candidates = @()
if ($env:JAVA_HOME) { $candidates += $env:JAVA_HOME }
$studioRoot = Join-Path $env:ProgramFiles "Android"
if (Test-Path -LiteralPath $studioRoot) {
    $candidates += Get-ChildItem -LiteralPath $studioRoot -Directory -Filter "Android Studio*" |
        Sort-Object Name |
        ForEach-Object { Join-Path $_.FullName "jbr" }
}

$javaHome = $candidates | Where-Object { Test-Java21 $_ } | Select-Object -First 1
if (-not $javaHome) {
    $tried = if ($candidates) { $candidates -join "、" } else { "( 候補なし )" }
    throw "使える Java 21 以上が見つかりません。探した場所：$tried。Android Studio を入れ直すか、JAVA_HOME に Java 21 以上を設定してください"
}
$env:JAVA_HOME = $javaHome
if (-not $env:ANDROID_HOME) { $env:ANDROID_HOME = "$env:LOCALAPPDATA\Android\Sdk" }

Write-Host "使う Java ( JAVA_HOME )：$env:JAVA_HOME"
Write-Host "使う Android SDK ( ANDROID_HOME )：$env:ANDROID_HOME"

Set-Location (Split-Path $PSScriptRoot -Parent)
& .\gradlew.bat check @args
exit $LASTEXITCODE
