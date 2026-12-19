# Local patched build

This branch (`local/patches`) is upstream `main` plus a few local commits. The app is built
locally from it; the built-in updater is not used.

## Local commits

- Delay the system mute by 250 ms so the start sound is not clipped.
- Show and copy buttons for the API key of a custom model.
- Response time in ms after a successful connection test.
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
7. Tag what is installed and publish the branch:
   - `git tag -a installed/<date> -m "<version>, upstream <commit>"`
   - `git push --force-with-lease fork local/patches`
   - `git push fork installed/<date>`

Do not use "Install Update" in the app: the official build replaces this one and the local
commits are gone. Automatic update checks are switched off for the same reason.

## Requirements

- Xcode with Swift 6.2 or newer.
- The Metal Toolchain component: `xcodebuild -downloadComponent MetalToolchain`.
- `whisper.xcframework` in `~/VoiceInk-Dependencies`; `make whisper` builds it.

## Remotes

- `origin` — upstream, `Beingpax/VoiceInk`.
- `fork` — the fork that holds this branch and the `installed/*` tags.
