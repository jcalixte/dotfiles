---
name: autoship
description: Use when the user types `/autoship`, or asks that from now on every finished request in this session be committed, pushed and (when relevant) released without asking. Stays on for the rest of the session; `/autoship off` stops it, `/autoship simple` passes `simple` to `/gcp`.
---

# Autoship

Invoking this skill is the user's standing authorization, for the rest of this session, to commit, push and release without asking. It overrides any default to ask before committing or to branch off `main` first: push to the current branch.

It covers every later request in the session, not only the one in progress, and survives context summaries: the `Autoship:` line ending each reply keeps it visible. On `/autoship off`, stop shipping and reply `Autoship off.`; `/autoship` turns it back on. When first invoked, reply `Autoship on.` and ship any pending work this session already made.

## After each request

When a request is done, ship it before writing the final reply:

1. **Verify.** Run the narrowest check that proves the change works (typecheck, the relevant test, a build, a `curl`). For a change no command covers (docs, prose, config comments), re-read the diff instead. If a check fails, fix it or stop: ship nothing.
2. **Commit and push.** Run the `gcp` skill (with `simple` if it was given: one commit, still only this session's files). Stage only files this session changed, by explicit path. A file that also holds changes this session did not make stays unstaged: commit the rest and ask about that file.
3. **Release** when the commits since the last tag (or since the first commit, if there is no tag) include a `feat`, `fix` or `perf`. `docs`, `chore`, `test`, `refactor`, `style` and `ci` alone never release. The release step depends on the repo:

   | Repo | Release step |
   |---|---|
   | `.gitea/workflows/release.yml` (Store App) | Run the `rel` skill from its step 2 (the push is done), taking its semver pick without asking. |
   | `Package.swift` + `Resources/Info.plist` (macOS App) | Cannot sign here. Tell the user to run `just publish <bump>` on the Mac. |
   | Repo's CLAUDE.md/README documents a release process | Follow it. |
   | Anything else (Coolify app, dotfiles, docs, infra) | None. The push is the release (Coolify deploys on push). |

4. **Report.** End every reply, shipped or not, with one line:
   - `Autoship: shipped <commit subjects> → <branch>, <version | no release (<reason>)>`
   - `Autoship: not shipped (<reason>)`, e.g. no file changes, waiting on your answer, typecheck failed, push rejected.

## Do not ship when

- The request changed no files (a question, a review, research).
- You are asking the user something before the work is finished. Ship once it is.
- Verification failed. Say which check and leave the work uncommitted.
- The diff would commit a secret (`.env`, credentials, tokens, `settings.local.json`). Leave it out and warn.

## Never

- `--no-verify`, force-push, amending a pushed commit, or rewriting history.
- `git add -A`, `git add .` or `git commit -a`.
- Co-authoring trailers or "Generated with" lines.
- Fixing a rejected push by rebasing or merging on your own: keep the local commits, report the rejection and ask.
