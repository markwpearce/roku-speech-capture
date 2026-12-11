#!/bin/bash
# Builds bin/transcribe (on-device SpeechAnalyzer, macOS 26+)
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p bin
swiftc -O -parse-as-library src/transcribe.swift -o bin/transcribe \
  -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __info_plist -Xlinker src/Info.plist
echo "built bin/transcribe"
