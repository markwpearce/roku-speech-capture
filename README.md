# roku-speech-capture

Hear what a Roku's Audio Guide (screen reader) says without listening: record the device's
HDMI audio through a USB capture card while pressing keys, then transcribe it on-device with
macOS 26's `SpeechAnalyzer` (no Siri/Dictation needed, no audio leaves the Mac).

## Setup

- A USB HDMI capture card between the Roku and the TV (shows up as an avfoundation audio
  device, e.g. "USB3 Digital Audio"). List devices with
  `ffmpeg -f avfoundation -list_devices true -i ""`.
- `ffmpeg`, and [`rokubot`](https://www.npmjs.com/package/rokubot) for key presses.
- Audio Guide on, on the Roku.
- `./build.sh` (the first transcription downloads Apple's speech model).

## Use

```bash
export ROKU_HOST=... ROKU_PASSWORD=... ROKUBOT=/path/to/node_modules/.bin/rokubot
./listen.sh down right down          # one transcript for the whole sequence
./listen.sh -g 4 -t 5 -o run.wav down # longer gaps, keep the recording
```

Transcripts are one run-on string per call; to tell which key said what, call it once per key.
Short clips can come back empty or a word off ("Dar" for "Bar"); keep a `-o` copy to replay.

### Using a microphone instead

No capture card? Point `-d` at any mic (`-d "MacBook Pro Microphone"` or its index from the
device list). Your terminal app needs microphone permission (System Settings > Privacy &
Security > Microphone), otherwise you just get `(no speech)`. Accuracy drops with room noise
and distance, and anything said in the room gets transcribed too.

## Checking it works

`./test/selftest.sh` speaks a known phrase with `say` and transcribes it, no Roku needed. Run
it locally; CI only runs `shellcheck`, since the speech model won't install on GitHub's macOS
runners.

## Versions

Releases are git tags (`v0.1.0`, ...) with notes in [CHANGELOG.md](CHANGELOG.md);
`./listen.sh -v` prints the version you have. To cut one: bump `VERSION`, add a changelog
entry, merge, then `git tag v$(cat VERSION) && git push --tags` (CI makes the GitHub release).

## With coding agents

See [AGENTS.md](AGENTS.md) (also loaded by Claude Code via `CLAUDE.md`) for the setup checks and
usage tips an agent needs to drive `listen.sh` while working on a Roku channel.

## Notes

- Record at the card's native format. Capturing straight to 16 kHz mono lost the speech.
- `SFSpeechRecognizer` (the older API) refuses to run when Siri and Dictation are disabled, as
  on managed Macs. `SpeechAnalyzer` doesn't need them.

## License

MIT
