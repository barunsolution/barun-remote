# Builds the portable BarunRemote.exe (x64). Run from the repository root.
# Tools: Rust 1.75 (msvc), Flutter 3.24.5 with the RustDesk engine, LLVM 15.0.6,
# vcpkg 9e593bb, flutter_rust_bridge codegen 1.80.1.
$ErrorActionPreference = 'Stop'

# The released Windows build uses Flutter 3.24.5; a few files were changed for the newer
# Flutter used on macOS, so put their Windows versions back first.
if (-not (Select-String -Quiet -SimpleMatch 'google_fonts: ^6.2.1' flutter\pubspec.yaml)) {
    git apply barun\windows.patch
    if ($LASTEXITCODE) { throw 'barun\windows.patch does not apply' }
}

python .\build.py --portable --flutter --skip-portable-pack --hwcodec --vram
if ($LASTEXITCODE) { throw 'build failed' }
$stage = Join-Path $PWD 'stage'
if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
Copy-Item -Recurse flutter\build\windows\x64\runner\Release $stage
Rename-Item "$stage\rustdesk.exe" BarunRemote.exe

# Replace the builder's profile folder name in embedded paths (same length, so offsets stay).
$old = Split-Path $env:USERPROFILE -Leaf
$new = ('builder' + '0' * $old.Length).Substring(0, $old.Length)
$latin = [Text.Encoding]::GetEncoding(28591)
function Wide($s) { ($s.ToCharArray() | ForEach-Object { [regex]::Escape([string]$_) + '\x00' }) -join '' }
$pat8  = '(?i)(Users[\\/]{1,2})' + [regex]::Escape($old)
$pat16 = '(?i)(' + (Wide 'Users') + '(?:[\\/]\x00){1,2})' + (Wide $old)
$rep8  = '${1}' + $new
$rep16 = '${1}' + (($new.ToCharArray() | ForEach-Object { "$_`0" }) -join '')
function Clean($path) {
    $s = $latin.GetString([IO.File]::ReadAllBytes($path))
    if ([regex]::IsMatch($s, $pat8) -or [regex]::IsMatch($s, $pat16)) {
        $s = [regex]::Replace([regex]::Replace($s, $pat8, $rep8), $pat16, $rep16)
        [IO.File]::WriteAllBytes($path, $latin.GetBytes($s))
    }
}
Get-ChildItem -Recurse -File $stage | ForEach-Object { Clean $_.FullName }

$res = Get-ChildItem -Recurse -Filter Runner.res flutter\build | Select-Object -First 1
if ($res) { Copy-Item $res.FullName libs\portable\Runner.res -Force }
Push-Location libs\portable
python .\generate.py -f $stage -o . -e "$stage\BarunRemote.exe"
if ($LASTEXITCODE) { throw 'pack failed' }
Pop-Location
Copy-Item target\release\rustdesk-portable-packer.exe BarunRemote.exe -Force
Clean (Join-Path $PWD 'BarunRemote.exe')
