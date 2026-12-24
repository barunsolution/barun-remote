# Builds the portable BarunRemote.exe (x64). Run from the repository root.
# Tools: Rust 1.75 (msvc), Flutter 3.24.5 with the RustDesk engine, LLVM 15.0.6,
# vcpkg 9e593bb, flutter_rust_bridge codegen 1.80.1.
python .\build.py --portable --flutter --skip-portable-pack --hwcodec --vram
$stage = Join-Path $PWD 'stage'
if (Test-Path $stage) { Remove-Item -Recurse -Force $stage }
Copy-Item -Recurse flutter\build\windows\x64\runner\Release $stage
Rename-Item "$stage\rustdesk.exe" BarunRemote.exe
$res = Get-ChildItem -Recurse -Filter Runner.res flutter\build | Select-Object -First 1
if ($res) { Copy-Item $res.FullName libs\portable\Runner.res -Force }
Push-Location libs\portable
python .\generate.py -f $stage -o . -e "$stage\BarunRemote.exe"
Pop-Location
Copy-Item target\release\rustdesk-portable-packer.exe BarunRemote.exe -Force
