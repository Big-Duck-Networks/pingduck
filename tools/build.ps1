# Local release builds with the same build number CI uses: the git commit
# count. Stamps pingduck_app/pubspec.yaml and app_version.dart, builds, then
# puts both files back so the stamp is never committed.
#
#   powershell -File tools\build.ps1 apk         # build\app\outputs\flutter-apk\app-release.apk
#   powershell -File tools\build.ps1 appbundle   # unsigned unless the upload key is configured
#   powershell -File tools\build.ps1 windows     # build\windows\x64\runner\Release\PingDuck.exe
#   powershell -File tools\build.ps1 installer   # installer\windows\Output\PingDuckSetup.exe
#
# The version name (1.0.0) is edited by hand in pubspec.yaml; the build
# number there is a placeholder and is never bumped by hand.
param(
  [ValidateSet('apk', 'appbundle', 'windows', 'installer')]
  [string]$Target = 'apk',
  [ValidateSet('dev', 'prod')]
  [string]$Flavor = 'dev'
)
$ErrorActionPreference = 'Stop'
$repo = Split-Path $PSScriptRoot -Parent
$app = Join-Path $repo 'pingduck_app'
$stamped = @('pingduck_app/pubspec.yaml', 'pingduck_app/lib/core/constants/app_version.dart')

function Invoke-Checked([string]$what, [scriptblock]$cmd) {
  & $cmd
  if ($LASTEXITCODE -ne 0) { throw "$what failed (exit $LASTEXITCODE)" }
}

$dirty = git -C $repo status --porcelain -- $stamped
if ($dirty) { throw "Commit or discard changes to $($stamped -join ', ') first; this script restores them." }

Push-Location $app
try {
  Invoke-Checked 'stamping the build number' { dart run tools/build_number_gen.dart --git }
  $full = ((Select-String -Path pubspec.yaml -Pattern '^version:\s*(.+)$').Matches[0].Groups[1].Value).Trim()
  $version, $build = $full -split '\+'
  Write-Output "Building $Target $version ($build) [flavor: $Flavor]"

  if ($Flavor -eq 'dev') {
    $devEnv = Join-Path $app 'env\dev.json'
    if (-not (Test-Path $devEnv)) {
      throw 'Missing pingduck_app\env\dev.json. Copy pingduck_app\env\dev.json.example to pingduck_app\env\dev.json and set your dev DuckStack URL and key.'
    }
    $defineArgs = @('--dart-define-from-file=env/dev.json')
  } else {
    $defineArgs = if (Test-Path '.env') { @('--dart-define-from-file=.env') } else { @() }
  }
  switch ($Target) {
    'apk' { Invoke-Checked 'flutter build apk' { flutter build apk --release --flavor $Flavor @defineArgs } }
    'appbundle' { Invoke-Checked 'flutter build appbundle' { flutter build appbundle --release --flavor prod @defineArgs } }
    { $_ -in 'windows', 'installer' } { Invoke-Checked 'flutter build windows' { flutter build windows --release @defineArgs } }
  }

  if ($Target -eq 'installer') {
    if (-not (Get-Command cmake -ErrorAction SilentlyContinue)) {
      $cmakeDir = @(
        'C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin',
        'C:\Program Files\Microsoft Visual Studio\2022\BuildTools\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin',
        'C:\Program Files\CMake\bin'
      ) | Where-Object { Test-Path (Join-Path $_ 'cmake.exe') } | Select-Object -First 1
      if ($cmakeDir) {
        $env:PATH = "$cmakeDir;$env:PATH"
      }
    }
    if (-not $env:CMAKE_GENERATOR) {
      $env:CMAKE_GENERATOR = 'Visual Studio 17 2022'
    }
    Invoke-Checked 'cargo build' { cargo build --release --locked -p pingduck-agent --manifest-path (Join-Path $repo 'agent\Cargo.toml') }
    $iscc = @(
      (Join-Path ${env:ProgramFiles(x86)} 'Inno Setup 6\ISCC.exe'),
      (Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe')
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
    if (-not $iscc) { throw 'Inno Setup 6 not found (winget install JRSoftware.InnoSetup).' }
    Invoke-Checked 'Inno Setup' { & $iscc /Q "/DAppVersion=$version" "/DAppBuild=$build" (Join-Path $repo 'installer\windows\pingduck.iss') }
    Write-Output "Built $(Join-Path $repo 'installer\windows\Output\PingDuckSetup.exe')"
  }
} finally {
  Pop-Location
  git -C $repo checkout -- $stamped
}
