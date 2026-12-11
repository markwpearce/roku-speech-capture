# roku-speech-capture

Hear what a Roku's Audio Guide (screen reader) says without listening: record the device's
HDMI audio through a USB capture card while pressing keys, then transcribe it on-device with
macOS 26's `SpeechAnalyzer` (no Siri/Dictation needed, no audio leaves the Mac).

## Install

Needs macOS 26+ and the Xcode command line tools (`xcode-select --install`).

```bash
brew install ffmpeg
npm install -g rokubot        # sends the key presses
git clone --branch v0.1.0 https://github.com/markwpearce/roku-speech-capture.git
cd roku-speech-capture
./build.sh                    # builds bin/transcribe
./test/selftest.sh            # first run downloads Apple's speech model, then should print PASS
```

Use the latest tag from [Releases](https://github.com/markwpearce/roku-speech-capture/releases)
in place of `v0.1.0`. To run it from anywhere, symlink it onto your `PATH`:
`ln -s "$PWD/listen.sh" /opt/homebrew/bin/roku-listen`. To update, `git fetch --tags`, check out
the new tag, and run `./build.sh` again.

Then:

- Connect a USB HDMI capture card between the Roku and the TV. It shows up as an audio device,
  e.g. "USB3 Digital Audio"; list devices with `ffmpeg -f avfoundation -list_devices true -i ""`.
  A microphone works too (see below).
- Turn on Audio Guide on the Roku.
- Enable developer mode on the Roku; `rokubot` uses its host and dev password.

## Use

```bash
export ROKU_HOST=... ROKU_PASSWORD=...   # ROKUBOT=/path/to/rokubot if it isn't on PATH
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

Releases are tagged `vX.Y.Z` with notes from [CHANGELOG.md](CHANGELOG.md); `./listen.sh -v`
prints the version you have.

To release: add lines under `## Unreleased` in the changelog as things change, then from an
up-to-date `main` run `scripts/release.sh patch` (or `minor`, `major`, `X.Y.Z`). It bumps
`VERSION`, moves the changelog entries under the new version and opens a release PR. Merging that
PR tags the version and publishes the GitHub release.

## With coding agents

See [AGENTS.md](AGENTS.md) (also loaded by Claude Code via `CLAUDE.md`) for the setup checks and
usage tips an agent needs to drive `listen.sh` while working on a Roku channel.

To use it from your channel's repo, install it as above and tell your agent about it, e.g. in
that repo's `CLAUDE.md` or `AGENTS.md`:

```markdown
To hear what the Roku's Audio Guide says, run `~/roku-speech-capture/listen.sh <key>...`
(see ~/roku-speech-capture/AGENTS.md for setup checks and tips).
```

## Notes

- Record at the card's native format. Capturing straight to 16 kHz mono lost the speech.
- `SFSpeechRecognizer` (the older API) refuses to run when Siri and Dictation are disabled, as
  on managed Macs. `SpeechAnalyzer` doesn't need them.

## License

MIT
