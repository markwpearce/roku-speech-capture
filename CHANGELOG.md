# Changelog

## Unreleased

## 0.1.0

- `listen.sh`: record a Roku's Audio Guide while pressing keys and transcribe it on-device
- Works with a microphone as well as an HDMI capture card (`-d`)
- `listen.sh -v` prints the version
- `test/selftest.sh` checks the transcriber without a Roku; CI runs `shellcheck`
- `transcribe` reserves the en-US speech locale and says so when on-device transcription isn't available
- `AGENTS.md` guide for coding agents
- Install instructions; `listen.sh` can be symlinked onto `PATH`
- `scripts/release.sh` opens a release PR; merging it tags and publishes the release
