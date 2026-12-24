#!/bin/bash
# Builds BarunRemote.app (Apple silicon, ad-hoc signed). Run from the repository root.
# Tools: Rust 1.81, Flutter 3.44.9, vcpkg 9e593bb, flutter_rust_bridge codegen 1.80.1
# (see the upstream RustDesk build guide in README.md for the bridge generation step).
set -euo pipefail
export BARUN_APP=BarunRemote MACOSX_DEPLOYMENT_TARGET=12.3
python3 ./build.py --flutter --hwcodec --unix-file-copy-paste --screencapturekit
OUT=flutter/build/macos/Build/Products/Release/BarunRemote.app
# Replace the builder's home directory in embedded paths (same length, so offsets stay).
python3 - "$OUT" "$HOME" <<'PY'
import os, sys
app, home = sys.argv[1], sys.argv[2].encode()
repl = os.path.dirname(home) + b"/" + b"builder123456789012345678901234"[:len(os.path.basename(home))]
for root, _, files in os.walk(app):
    for name in files:
        path = os.path.join(root, name)
        if os.path.islink(path):
            continue
        data = open(path, "rb").read()
        if home in data:
            open(path, "r+b").write(data.replace(home, repl))
PY
codesign --force --deep --sign - --preserve-metadata=entitlements "$OUT"
echo "Built $OUT"
