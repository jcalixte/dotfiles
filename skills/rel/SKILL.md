---
name: rel
description: Use when the user types `/rel` in a Store App repo — commit and push pending work with `/gcp`, then release the next version to the Store (store.apoena.dev). `/rel X.Y.Z` (or `patch`, `minor`, `major`) forces the version; `/rel simple` passes `simple` to `/gcp`.
---

1. Run the `gcp` skill on any pending work (pass `simple` through if given). Skip when `git status --porcelain` is empty and `main` is not ahead of origin.
2. Then run the `apoena-release` skill from its Step 2 (Step 1 is what `/gcp` just did). A version argument (`X.Y.Z`, `patch`, `minor`, `major`) overrides its semver pick. With no argument, take its pick without asking.

If the repo has no `.gitea/workflows/release.yml` but has `Package.swift` and `Resources/Info.plist`, it is a macOS App: do step 1 only, then tell the user to run `just publish patch` (or the bump) on the Mac. This container cannot sign or notarize.
