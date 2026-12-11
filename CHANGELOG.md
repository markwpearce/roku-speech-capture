# Changelog

## Unreleased

## 0.1.0

- `listen.sh`: record a Roku's Audio Guide while pressing keys and transcribe it on-device
- Works with a microphone as well as an HDMI capture card (`-d`)
- `listen.sh -v` prints the version
- `test/selftest.sh` checks the transcriber without a Roku; CI runs it with `shellcheck`
- `AGENTS.md` guide for coding agents
