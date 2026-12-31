# Local patched build

This branch (`local/patches`) is upstream `main` plus a few local commits. The app is built
locally from it; the built-in updater is not used.

## Local commits

- Delay the system mute by 250 ms so the start sound is not clipped.
- Show and copy buttons for the API key of a custom model.
- Response time in ms after a successful connection test.
- The updater is never started in a build made from source (meant for upstream, issue #829).
- A custom enhancement endpoint that rejects temperature 0.3 gets the request again with the
  default temperature (meant for upstream, issue #927).
- The notification panel is sized by AppKit only. With SwiftUI at its root the app could abort
  while showing a notification, as it did on the first "Press Esc again to cancel" hint
  (meant for upstream, pull request #1159).
- A transcription server that answers with an error and no text gets a readable message,
  with the share of the upload that had gone out when the answer came before its end
  (meant for upstream, pull request #1183).
- A custom transcription model can send recordings as AAC instead of WAV: "Compress Audio"
  in its editor, off by default. Long recordings get about 7 times smaller. The AAC encoder
  no longer fails at the end of its input (meant for upstream, pull request #1184).
- Microphone audio is converted to 16 kHz with a filter and without gaps between blocks
  (meant for upstream, pull request #1192).
- Canceling a recording or a file import also stops its AI request (meant for upstream,
  pull request #1194).
- A streaming connection that stalls no longer hangs on "Transcribing": the recording goes to
  batch transcription after 10 seconds, and a cancel works at once (meant for upstream,
  pull request #1195).
- Resume Delay is counted once when both muting and pausing are on (meant for upstream,
  pull request #1191).
- Enhancement timeouts longer than a minute (meant for upstream, pull request #1193).
- "mm" after a number is no longer removed as a filler word (meant for upstream,
  pull request #1189).
- Quotes and line breaks survive the History CSV export (meant for upstream, pull request #1188).
- This folder: build script and notes.

`git log --oneline origin/main..local/patches` lists them.

## Updating to a new upstream release

1. `git fetch origin --tags`
2. `git rebase <new tag or commit>` — replays the local commits on top of it.
3. `local/build.sh` — builds `.local-build/Build/Products/Release/VoiceInk.app`.
4. Quit VoiceInk and back up its data before the first launch of the new build:
   - `defaults export com.prakashjoshipax.VoiceInk <file>`
   - the folder `~/Library/Application Support/com.prakashjoshipax.VoiceInk`
   - the current `/Applications/VoiceInk.app`
5. Replace `/Applications/VoiceInk.app` with the new build.
6. `tccutil reset All com.prakashjoshipax.VoiceInk`, then grant the permissions again:
   an ad-hoc signature changes with every build, so the old grants no longer match.
   For the same reason the keychain asks for the login password once per stored API key.
   Click "Always Allow" each time. "Allow", which is also what Return does, lasts for one
   request, and the question comes back on every dictation.
7. Tag what is installed and publish the branch:
   - `git tag -a installed/<date> -m "<version>, upstream <commit>"`
   - `git push --force-with-lease fork local/patches`
   - `git push fork installed/<date>`

The official build must not replace this one: the local commits would be gone. The updater is
switched off in the build itself, so "Check for Updates" is disabled in the app.

## Requirements

- Xcode with Swift 6.2 or newer.
- The Metal Toolchain component: `xcodebuild -downloadComponent MetalToolchain`.
- `whisper.xcframework` in `~/VoiceInk-Dependencies`; `make whisper` builds it.

## Remotes

- `origin` — upstream, `Beingpax/VoiceInk`.
- `fork` — the fork that holds this branch and the `installed/*` tags.
