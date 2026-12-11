#!/bin/bash
# Records what a Roku says (via an HDMI capture card) while pressing keys, then transcribes it on-device.
#
# Usage: listen.sh [-d device] [-g gap] [-t tail] [-o out.wav] <key> [key...]
#        listen.sh -v
#   -d  avfoundation audio device index or name (default: "USB3 Digital Audio"); a mic works too
#   -v  print the version
#   -g  seconds between key presses (default 3)
#   -t  seconds to keep recording after the last key (default 4)
#   -o  keep the recording at this path
#   keys are rokubot keys (up/down/left/right/select/back/...); "wait" just pauses one gap
# Needs ROKU_HOST/ROKU_PASSWORD in the environment and ROKUBOT pointing at a rokubot binary
# (default: rokubot on PATH).
set -euo pipefail
here="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
device="USB3 Digital Audio"; gap=3; tail=4; out=""
while getopts "d:g:t:o:v" opt; do
  case $opt in
    d) device="$OPTARG" ;; g) gap="$OPTARG" ;; t) tail="$OPTARG" ;; o) out="$OPTARG" ;;
    v) cat "$here/VERSION"; exit 0 ;;
    *) exit 2 ;;
  esac
done
shift $((OPTIND - 1))
[ $# -gt 0 ] || { echo "usage: listen.sh [-d device] [-g gap] [-t tail] [-o out.wav] <key> [key...]" >&2; exit 2; }
rokubot="${ROKUBOT:-rokubot}"
[ -x "$here/bin/transcribe" ] || "$here/build.sh" >&2

tmp="$(mktemp -d)"
trap 'kill "$rec" 2>/dev/null || true; rm -rf "$tmp"' EXIT
# Native format (48 kHz stereo); downmixing at capture time loses the speech
ffmpeg -hide_banner -loglevel error -y -f avfoundation -i ":$device" "$tmp/raw.wav" &
rec=$!
sleep 1
for key in "$@"; do
  if [ "$key" != "wait" ]; then "$rokubot" press "$key" --delay 0.1 >/dev/null 2>&1; fi
  sleep "$gap"
done
sleep "$tail"
kill -INT "$rec"; wait "$rec" 2>/dev/null || true
ffmpeg -hide_banner -loglevel error -y -i "$tmp/raw.wav" -af "loudnorm=I=-16:TP=-1.5" "$tmp/norm.wav"
[ -n "$out" ] && cp "$tmp/norm.wav" "$out"
"$here/bin/transcribe" "$tmp/norm.wav" 2>/dev/null
