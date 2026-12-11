#!/bin/bash
# Checks the transcriber without a Roku: speaks a known phrase with `say`, transcribes it.
set -euo pipefail
here="$(cd "$(dirname "$0")/.." && pwd)"
[ -x "$here/bin/transcribe" ] || "$here/build.sh" >&2
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
phrase="Settings menu, button, three of eight"
say -o "$tmp/phrase.wav" --data-format=LEI16@22050 "$phrase"
got="$("$here/bin/transcribe" "$tmp/phrase.wav" 2>"$tmp/err")" || { cat "$tmp/err" >&2; echo "FAIL: $got" >&2; exit 1; }
echo "said: $phrase"
echo "got:  $got"
norm() { tr '[:upper:]' '[:lower:]' | tr -cd 'a-z0-9 '; }
missing=""
for word in settings menu button; do
  echo "$got" | norm | grep -qw "$word" || missing="$missing $word"
done
[ -z "$missing" ] || { echo "FAIL: missing$missing" >&2; exit 1; }
echo "PASS"
