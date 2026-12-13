---
name: apoena-macos-app
description: Use when the user wants to create a new native macOS app in Swift for their Homebrew tap (jcalixte/homebrew-tap) and the Apoena Store, to publish a Swift/SwiftUI Mac app as a brew cask, or to ship the next version of one (Cran, CmdTab, Apoena Store and their siblings). Covers the SwiftPM layout, Developer ID signing, notarization, the GitHub release zip, the cask bump and the tap icon the Apoena Store reads.
---

<what-to-do>

Bootstrap one macOS **App** for the tap. The rules come from Cran, CmdTab and the Apoena Store, which share this exact shape; read `~/projects/cran` (or `git.apoena.dev/julien/cmd-tab`) when something here is unclear.

**Where the work runs.** This container is Linux: no Swift, no `codesign`, no notarization. Scaffold, icon, repos and the tap icon are done here. Building, signing and every publish run **on the user's Mac**. Never claim the app builds before the user (or GitHub CI) has built it.

A GUI `.app` ships as a **cask**, never a formula. Formulas in the tap (`tinyimg`, `printboard`) are command-line tools built from source; this skill does not cover those.

## Rules every App follows

- SwiftPM, no Xcode project: `<Exe>Core` (pure, tested) + `<Exe>` (executable, SwiftUI/AppKit) + `<Exe>CoreTests`, tools 6.0, language mode 5, macOS 14 (`depends_on macos: :sonoma`).
- Names, all derived from one kebab **token** (`focus-timer`):
  | What | Value |
  |---|---|
  | Cask token, Gitea repo, GitHub repo | `focus-timer` |
  | Display name, bundle `"<Name>.app"` | `Focus Timer` (spaces allowed, so quote every path) |
  | Executable, zip `<Exe>-X.Y.Z.zip` | `FocusTimer` |
  | Bundle id | `dev.apoena.focustimer`. Never changes after the first release: TCC grants and prefs are bound to it |
- The `.app` is assembled by `scripts/build.sh` from `swift build`, `Resources/Info.plist` and `Resources/AppIcon.icns`.
- The version lives in `Resources/Info.plist` (`CFBundleShortVersionString`, `CFBundleVersion` +1 per release). Only `publish.sh` bumps it, and the tag `vX.Y.Z` matches it.
- Releases are signed with the **Developer ID Application** certificate in the Mac's keychain, notarized with the keychain profile `starkit-notary` (one per Apple account, shared by every App), stapled, then zipped with `ditto`.
- **Gitea is origin, GitHub hosts releases and CI.** `origin` fetches from `git.apoena.dev` and pushes to both. The cask downloads from `github.com/jcalixte/<token>/releases`, and the Apoena Store reads release notes from the GitHub Releases API. Both repos are public.
- The App shows its version: the window variant through the standard About panel (app menu), the menu-bar variant through a version line and an "About" item. Both read `Info.plist` via `AppInfo.current`.
- The Apoena Store lists every cask in the tap and shows `homebrew-tap/icons/<token>.png` (512 × 512) on its card. Without that file the card falls back to a generic symbol.

## Step 1 — Inputs

Ask one at a time, showing the default:

1. **Token**, in kebab-case.
2. **Display name**. Default: the token in Title Case. Letters, digits, spaces.
3. **Executable**. Default: the display name without spaces, in PascalCase.
4. **Bundle id**. Default: `dev.apoena.<token without dashes>`.
5. **Kind**: `window` (Dock icon, one main window) or `menubar` (`LSUIElement`, a `MenuBarExtra`). For menubar, an SF Symbol name for the status item.
6. **Cask desc**, at most 80 characters. brew audit rejects a leading article, a trailing period, and the app's own name in it. The script checks all three.
7. **Icon**: a Tabler outline icon name (https://tabler.io/icons). Propose two or three that fit.
8. **Icon colour** `RRGGBB` for the glyph on the light tile. Default `4E7586` (the CmdTab / Apoena Store teal). It needs 3:1 on the tile; the script refuses lighter ones.
9. **Project dir**. Default `~/projects/<token>`.

## Step 2 — Scaffold and icon (here)

```bash
bash ~/.claude/skills/apoena-macos-app/scripts/scaffold.sh --dir <dir> --token <token> \
  --name "<Display Name>" --executable <Exe> --bundle-id <id> --desc "<desc>" \
  --kind window|menubar [--sf-symbol <name>]
git -C ~/projects/homebrew-tap pull --ff-only
bash ~/.claude/skills/apoena-macos-app/scripts/make-icon.sh --icon <tabler> --color <RRGGBB> \
  --project <dir> --token <token>
```

`scaffold.sh` writes Package.swift, Info.plist (version `0.0.0`), the App entry, `AppInfo` with its test, `justfile`, `scripts/{build,release,publish,setup-signing,icon,install}.sh`, `.github/workflows/ci.yml`, `packaging/<token>.rb`, README, MIT LICENSE, `.gitignore` and `.swift-format`. `make-icon.sh` writes `Resources/AppIcon.svg` and `.icns` and `homebrew-tap/icons/<token>.png` (`--tap <dir>` for another checkout). Show the user the PNG (Read it) before the first commit, which apoena-gitea-repo makes in Step 3. Rerun `make-icon.sh` whenever the icon or colour changes, so the App and the Store card never drift. Then build the first real screen of what the user asked for in the App and Core targets. Keep testable logic in Core.

Run `bash -n scripts/*.sh` after any edit to the scripts. Swift cannot be compiled here.

## Step 3 — Repos

`$TEA_TOKEN` comes from `~/.dotfiles/zsh/private.zsh`. If it is missing, tell the user to `source` it; don't hunt for tokens on disk.

1. Gitea: run the **apoena-gitea-repo** skill (public, SSH port 22222, first commit and push). It creates `origin`.
2. GitHub: `gh repo create jcalixte/<token> --public --description "<desc>"`.
3. Make `origin` push to both, then push:
   ```bash
   git remote set-url --add --push origin ssh://git@git.apoena.dev:22222/julien/<token>.git
   git remote set-url --add --push origin git@github.com:jcalixte/<token>.git
   git push origin main   # git remote -v: one fetch line, two push lines
   ```
4. Turn Gitea Actions off for the repo. Gitea runs `.github/workflows` when there is no `.gitea/workflows`, and its Linux runner has no `macos-15`, so every push would leave a cancelled run:
   `curl -fsS -X PATCH -H "Authorization: token $TEA_TOKEN" -H "Content-Type: application/json" -d '{"has_actions":false}' https://git.apoena.dev/api/v1/repos/julien/<token>`

## Step 4 — Tap

In `~/projects/homebrew-tap`, commit `icons/<token>.png` as `icons: add <token>`, add a bullet for the App under "What it ships" in the README (`docs: add <token>`), and push. The bullet follows the others: `- **[<Name>](https://github.com/jcalixte/<token>)** (cask) — <desc, lowercased first letter>.`, plus one sentence on any permission or setup it needs. Don't add `Casks/<token>.rb` by hand. The first publish copies `packaging/<token>.rb` there with the real version and sha256. Until then the App is not in the tap and the Apoena Store does not list it.

## Step 5 — Hand off to the Mac

Give the user this block to run on the Mac. A fresh clone does not carry the push URLs, so set them again:

```sh
cd ~/projects && git clone ssh://git@git.apoena.dev:22222/julien/<token>.git && cd <token>
git remote set-url --add --push origin ssh://git@git.apoena.dev:22222/julien/<token>.git
git remote set-url --add --push origin git@github.com:jcalixte/<token>.git
just test && just run          # builds "build/<Name>.app" and opens it
just publish 0.1.0             # notarize, tag, GitHub release, Casks/<token>.rb in the tap
```

Prerequisites on the Mac, all one-time and shared with the other Apps: Xcode 16+, `just`, `gh` logged in as `jcalixte`, `~/projects/homebrew-tap` cloned (or `APP_TAP` set), the Developer ID Application certificate in the login keychain, and the `starkit-notary` profile (`release.sh` prints the `notarytool store-credentials` command if it is missing). Without a Developer ID, `scripts/setup-signing.sh` gives a stable self-signed identity for local builds only. Notarization refuses it.

If notarization outlives the wait, `xcrun notarytool info <id> --keychain-profile starkit-notary`, then `just ship 0.1.0` once Apple says Accepted. Never rebuild for that: the ticket belongs to the signature already in `build/`.

## Step 6 — Verify the first release

From here once the user says the publish finished:

```bash
gh release view v0.1.0 --repo jcalixte/<token> --json assets -q '.assets[].name'   # <Exe>-0.1.0.zip
gh run list --repo jcalixte/<token> --limit 3                                     # CI green on macos-15
git -C ~/projects/homebrew-tap pull --ff-only && grep -E 'version|sha256' ~/projects/homebrew-tap/Casks/<token>.rb
```

Then on the Mac: `brew update && brew install --cask jcalixte/tap/<token>`, and the Apoena Store lists the App after a refresh (⌘R).

## Next releases

On the Mac, in the App repo: `just publish patch` (or `minor`, `major`, `X.Y.Z`). It refuses a dirty tree, a tree off `main` or behind `origin/main`, and an existing tag. Release notes default to the `feat`/`fix`/`perf`/`refactor` subjects since the last tag, so write conventional commits. The `apoena-release` skill is for the Android Store only. Do not use it here.

</what-to-do>

<supporting-info>

## Cask conventions

- `uninstall quit: "<bundle id>"`: a running bundle cannot be replaced cleanly. Add `login_item: "<Name>"` once the App registers itself as a login item. The Apoena Store's own cask omits `quit` on purpose (quitting it would kill the brew process upgrading it).
- `depends_on formula: [...]` for CLI tools the App shells out to, with a comment saying why.
- `caveats` for permissions (Accessibility, Screen Recording) and anything to do by hand after install. Screen Recording takes effect only after a relaunch, so say so.
- `zap trash:` covers `~/Library/Caches/<id>` and `~/Library/Preferences/<id>.plist`. Never zap data the user wrote.
- No `verified:` on `url`: the tap dropped it as deprecated.

## Signing and TCC

TCC (Accessibility, Screen Recording) grants are bound to the signature's designated requirement. That is why `build.sh` signs with the same identity every time and passes `--identifier <bundle id>`, and why an ad-hoc signature loses grants at every rebuild. After an identity change: `tccutil reset ScreenCapture <bundle id>` (or `Accessibility`) and grant again.

## Why GitHub for releases

Casks already point at GitHub release URLs, the Apoena Store reads GitHub's Releases API (with ETag caching) for the skipped-versions notes, and GitHub's `macos-15` runners are free for public repos. A self-hosted Mac runner on Gitea would need the MacBook awake. See the Apoena Store plan (Artefact `3plbzsy`, decisions D4 and D6).

</supporting-info>
