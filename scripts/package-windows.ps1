# Windows Release 混淆构建与发布打包。
#
# 程序防逆向措施（Flutter 官方能力）：
#   1. AOT 全量代码混淆：--obfuscate，类名/函数名等标识符被重命名；
#   2. 符号外置：--split-debug-info=build\symbols，符号仅保留在本地，禁止随包发布；
#   3. 发布包白名单：只含 exe / dll / data，不含源码、PDB、符号文件、文档与测试。
#
# 用法：
#   powershell -ExecutionPolicy Bypass -File scripts\package-windows.ps1
#   powershell -ExecutionPolicy Bypass -File scripts\package-windows.ps1 -SkipBuild
param(
    [switch]$SkipBuild,
    [switch]$KeepStaging
)

$ErrorActionPreference = 'Stop'

$repoRoot = Split-Path -Parent $PSScriptRoot
$appDir = Join-Path $repoRoot 'app'
$flutter = Join-Path $repoRoot '.tools\flutter\bin\flutter.bat'
$releaseDir = Join-Path $appDir 'build\windows\x64\runner\Release'
$symbolsDir = Join-Path $appDir 'build\symbols'
$distRoot = Join-Path $repoRoot 'release'

# 从 pubspec.yaml 读取版本（version: 1.0.0-beta+1 -> 1.0.0-beta）。
$pubspec = Get-Content (Join-Path $appDir 'pubspec.yaml') |
    Where-Object { $_ -match '^version:\s*' } |
    Select-Object -First 1
$version = ($pubspec -replace '^version:\s*', '').Split('+')[0].Trim()
if (-not $version) { throw 'Cannot read version from app/pubspec.yaml' }

if (-not $SkipBuild) {
    Write-Host "Building obfuscated Windows release (pushpush $version)..."
    Push-Location $appDir
    try {
        & $flutter build windows --release --obfuscate --split-debug-info=build\symbols
        if ($LASTEXITCODE -ne 0) { throw 'flutter build windows failed' }
    } finally {
        Pop-Location
    }
}

if (-not (Test-Path $releaseDir)) { throw "Release folder not found: $releaseDir" }
if (-not (Test-Path (Join-Path $releaseDir 'pushpush.exe'))) {
    throw 'Missing pushpush.exe in Release folder'
}

$pkgName = "pushpush-$version-win-x64"
$pkgDir = Join-Path $distRoot $pkgName
$zipPath = Join-Path $distRoot "$pkgName.zip"

if (Test-Path $pkgDir) { Remove-Item $pkgDir -Recurse -Force }
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
New-Item -ItemType Directory -Path $pkgDir -Force | Out-Null

Write-Host 'Staging runtime files (exe / dll / data only)...'
Copy-Item -Path (Join-Path $releaseDir '*.exe') -Destination $pkgDir -Force
Copy-Item -Path (Join-Path $releaseDir '*.dll') -Destination $pkgDir -Force
Copy-Item -Path (Join-Path $releaseDir 'data') -Destination $pkgDir -Recurse -Force

# 二次保险：即使将来 Release 目录混入说明文件或调试符号，也不会进入发布包。
$forbidden = Get-ChildItem -Path $pkgDir -Recurse -File |
    Where-Object { $_.Name -match '^(README|PROJECT_GUIDE|spec|tasks)(\..*)?$' -or $_.Extension -in '.pdb', '.symbols' }
if ($forbidden) { throw "Unexpected files in package: $($forbidden.FullName -join ', ')" }

Write-Host 'Creating release archive...'
Compress-Archive -Path $pkgDir -DestinationPath $zipPath -CompressionLevel Optimal -Force

Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
try {
    $leaked = $zip.Entries | Where-Object {
        $_.FullName -match '(^|/)(README|PROJECT_GUIDE|spec|tasks)(\..*)?$' -or
        $_.FullName -match '\.(pdb|symbols|dart)$'
    }
    if ($leaked) { throw "Archive contains non-runtime files: $($leaked.FullName -join ', ')" }
} finally {
    $zip.Dispose()
}

if (-not $KeepStaging) { Remove-Item $pkgDir -Recurse -Force }

$hash = (Get-FileHash -Algorithm SHA256 -Path $zipPath).Hash
$sizeMb = [math]::Round((Get-Item $zipPath).Length / 1MB, 1)

Write-Host ''
Write-Host '================ pushpush release ================'
Write-Host "Version    : $version"
Write-Host "Archive    : $zipPath ($sizeMb MB)"
Write-Host "SHA256     : $hash"
Write-Host "Protection : Dart AOT obfuscation (--obfuscate) + external symbols"
if (Test-Path $symbolsDir) {
    Write-Host "Symbols    : $symbolsDir (keep local, never publish)"
}
Write-Host '=================================================='
Write-Host 'The archive itself is not password-protected; the binary is obfuscated.'
