# Agent guide

This repo lets a coding agent (Claude Code, Codex, etc.) hear what a Roku's Audio Guide says
while it develops or tests a channel: press keys, get back a text transcript of the speech.

## Before running anything

Check these and tell the user what's missing rather than guessing:

- macOS 26+ (`sw_vers`), Xcode command line tools (`swiftc`), and `ffmpeg`.
- `ROKU_HOST` and `ROKU_PASSWORD` set, and `ROKUBOT` pointing at a `rokubot` binary (or
  `rokubot` on `PATH`).
- An audio input: a USB HDMI capture card (best) or a microphone near the TV. List devices
  with `ffmpeg -f avfoundation -list_devices true -i ""` and pass the name or index with `-d`
  if it isn't "USB3 Digital Audio". With a mic, the terminal needs microphone permission;
  without it every run returns `(no speech)`, so check that before blaming the channel.
- `./test/selftest.sh` passes (checks the transcriber without the Roku).
- Audio Guide turned on, on the Roku (Settings > Accessibility, or press `*` four times).

## Using it

```bash
./listen.sh down            # press one key, print what was said
./listen.sh -o run.wav down # also keep the audio, so a person can check a doubtful result
```

- One call per key when you need to know which key produced which speech; a multi-key call
  returns one run-on transcript.
- `(no speech)` or a near-miss word usually means the clip was short or the speech started
  late. Retry with a bigger `-g`/`-t` before concluding the channel is silent.
- Keys are `rokubot` key names (`up`, `down`, `left`, `right`, `select`, `back`, `home`, ...);
  `wait` pauses one gap without pressing.
- Each run takes roughly `1 + gap*keys + tail` seconds of real time plus transcription.

## Changing it

- `src/transcribe.swift` is the transcriber; rebuild with `./build.sh` (`listen.sh` builds it
  on first use). The first transcription downloads Apple's speech model.
- Keep capture at the card's native format; downmixing during capture lost the speech.
- Stay on `SpeechAnalyzer`. `SFSpeechRecognizer` fails on Macs with Siri/Dictation disabled.
- Run `./test/selftest.sh` (local only) and `shellcheck *.sh test/*.sh scripts/*.sh` (CI runs this), then verify with a
  real `./listen.sh` run against a Roku.
- User-facing changes: add a line under `## Unreleased` in `CHANGELOG.md`.
- Releasing is `scripts/release.sh <patch|minor|major>` from `main`; only do it when the user asks.
