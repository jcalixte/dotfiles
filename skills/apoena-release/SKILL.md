---
name: apoena-release
description: Use when the user wants to release, ship, deploy or tag a new version of one of their Android Store Apps (a repo with `.gitea/workflows/release.yml` triggered on `v*` tags). Commits and pushes pending work, picks the next semver version from the conventional commits since the last tag, tags and pushes it, watches the Gitea Actions run, checks the signed APK landed on the Gitea release, confirms the workflow pinned the version in the Store's `apps.yaml` and the Store (store.apoena.dev) lists it (pinning by hand, retrying or unblocking the Store rebuild on Coolify), then deletes the App's Gitea releases older than the last five and checks the server disk usage.
---

<what-to-do>

Ship one **Release** of a Store App. A Release is an annotated git tag `vX.Y.Z` pushed to git.apoena.dev; the repo's release workflow builds the signed APK, attaches it to a Gitea release, then pins that version in the Store's `apps.yaml` as `store-bot`; that commit fires the Store's push webhook (a cached build, ~40 s). The Store lists only the pinned Release of each App, and old Gitea releases are deleted (the server disk is small). Report each check's outcome as you go; never claim a step passed without seeing it.

`$TEA_TOKEN` and `$COOLIFY_API_TOKEN` come from `~/.dotfiles/zsh/private.zsh`. If one is missing, tell the user to `source` it; don't hunt for tokens on disk.

## Step 1 — Commit and push pending work

If `git status --porcelain` lists changes or `git fetch -q && git status -sb` shows `main` ahead of origin, commit them as conventional microcommits and push. Use the `gcp` skill if it is in the skill list; else commit by hand (one commit per change, docs apart, no `Co-Authored-By` trailer). Those commit messages feed the version bump in Step 3, so they matter. Skip this step when the tree is clean and `main` is pushed.

## Step 2 — Preconditions

Stop and tell the user if any fails:

- `.gitea/workflows/release.yml` exists and triggers on `tags: ["v*"]`.
- Its last step runs `pin-release.mjs` (`grep -q pin-release.mjs .gitea/workflows/release.yml`). An older workflow calls Coolify with `force=true` and a Coolify token that is gone: replace that step with the one in `apoena-android-app/templates/release.yml` (App ID in place of `{{APP_ID}}`), commit `ci(release): pin the Release in the Store's apps.yaml` and push before you tag.
- On `main`, working tree clean, and `main` is pushed (`git fetch -q && git status -sb` shows no ahead/behind). If `main` is behind origin, stop: don't pull or rebase on the user's behalf.
- There are commits since the last tag (`git describe --tags --abbrev=0`). Nothing new → nothing to release.
- Unit tests pass: `./gradlew -q :app:testDebugUnitTest`.

## Step 3 — Pick the version (semver)

```bash
git fetch --tags -q
LAST=$(git tag --sort=-v:refname | grep -E '^v[0-9]+\.[0-9]+\.[0-9]+$' | head -1)
git log --format='%s%n%b' "$LAST"..HEAD
```

Bump from the conventional commits since `$LAST`:

| Commits contain | Bump |
|---|---|
| `!` after the type (`feat!:`) or a `BREAKING CHANGE:` footer | major |
| any `feat` | minor (reset patch) |
| only `fix`, `perf`, `refactor`, `chore`, `docs`, … | patch |

Bump from the highest tag, not from `git describe`: another session can push a tag at any time, so always fetch tags first. The same rule applies below 1.0 (a `feat` on `v0.1.4` gives `v0.2.0`). If the user named a version, use theirs. Minor and patch must stay below 100, because `versionCode = X*10000 + Y*100 + Z`. Show the commit list and the chosen version in one line, then proceed.

## Step 4 — Tag and push

```bash
git tag -a "vX.Y.Z" -m "vX.Y.Z"
git push origin "vX.Y.Z"
```

Never move, delete or re-push an existing tag: a published version is final. To fix a bad release, ship the next patch.

## Step 5 — Watch the release workflow

Owner/repo comes from `git remote get-url origin` (`ssh://git.apoena.dev:22222/<owner>/<repo>.git`). Watch the run with `gt`, the Gitea CLI. It authenticates from `GITEA_TOKEN` + `GITEA_CLI_HOST`, which the Paseo container sets; elsewhere start each gt command with `export GITEA_TOKEN="${GITEA_TOKEN:-$TEA_TOKEN}" GITEA_CLI_HOST=https://git.apoena.dev`. Build time depends on the App (about 3 minutes). Never quote a fixed figure: tell the user the time this App's last runs took (the second command in item 1).

**Never block on it.** A foreground Bash loop of several minutes gets cut off when the session ends, and its outcome is lost. Instead:

1. Find the run ID once, right after the tag push. `-c` resolves the tag in the local clone and keeps only runs of its commit:

   ```bash
   gt run list -R $OWNER/$REPO -c vX.Y.Z -e push -L 1 --json id,status,started_at
   ```

   If it prints an error or `[]`, wait a few seconds for Gitea to queue the run and try once more; still nothing → stop and check the tag push.

   Then read how long the last runs took and quote that as the expected time:

   ```bash
   gt run list -R $OWNER/$REPO -L 6 -s completed --json id,conclusion,started_at,completed_at \
     --jq '.[] | "\(.id) \(.conclusion) \((.completed_at|fromdate) - (.started_at|fromdate))s"'
   ```

2. Wait for it with `gt run watch`, as a **background** Bash command (`run_in_background: true`, `timeout` 1800000). It exits by itself when the run completes, polls on through an outage of up to 5 minutes, and the harness brings you back. Don't write a `while true; sleep` loop or a Monitor for this:

   ```bash
   gt run watch <id> -R $OWNER/$REPO --timeout 25m > /tmp/run-<id>.log 2>&1; echo "exit=$?"
   ```

   Keep working (or end the turn) while it runs. The exit code is the outcome: `0` success, `5` the run failed, `3` it passed 25 minutes (stuck: link the run and stop), `1` gt itself failed (start it again once). On failure, print the failed steps and their log once:

   ```bash
   gt run view <id> -R $OWNER/$REPO --log-failed > /tmp/run-<id>-failed.log 2>&1; grep -m1 -B2 -A20 -i error /tmp/run-<id>-failed.log
   ```

The Gitea API calls below use `curl` with `$TEA_TOKEN`:

```bash
G=https://git.apoena.dev/api/v1; H="Authorization: token $TEA_TOKEN"
```

`success` → go on. `failure` → name the failed step (from `--log-failed`), link `https://git.apoena.dev/$OWNER/$REPO/actions/runs/<id>` and stop. The usual causes are a compile error or a missing App key secret. Only exception: when the one failed step is "Pin the Release in the Store", the release itself is fine: confirm the APK below, then pin by hand in Step 6. Don't re-run the job: `POST /releases` on an existing tag returns 409. A 401 there means `STORE_GITEA_TOKEN` is missing or revoked (see `apoena-android-app` to make a new one).

Then confirm the APK is attached:

```bash
curl -fsS -H "$H" "$G/repos/$OWNER/$REPO/releases/tags/vX.Y.Z" | jq -r '.html_url, .assets[].name'
```

The APK lands before the last step ("Pin the Release in the Store"), so an attached APK alone doesn't mean the run is done.

## Step 6 — Confirm the Store lists it

The app ID is `applicationId` in `app/build.gradle.kts`. The workflow's last step commits `version: vX.Y.Z` to the Store's `apps.yaml`; the Store rebuild takes about 40 s after the run ends.

```bash
curl -fsS https://store.apoena.dev/fdroid/repo/index-v2.json \
  | jq -c --arg id "$APP_ID" '.packages[$id].versions | to_entries | map(.value.manifest.versionName)'
```

Done when it prints `["X.Y.Z"]` and the APK downloads: the Store build keeps only the pinned APK of each App, so the old version goes away.

```bash
APK=$(curl -fsS https://store.apoena.dev/fdroid/repo/index-v2.json \
  | jq -r --arg id "$APP_ID" '.packages[$id].versions[].file.name')
curl -fsSL -o /dev/null -w '%{http_code} %{num_redirects} %{url_effective}\n' "https://store.apoena.dev/fdroid/repo$APK"
```

It must end in `200`. Since the Store's ADR 0009, the APK path answers with one redirect to `git.apoena.dev/<owner>/<repo>/releases/download/vX.Y.Z/…`; before it, `0` redirects and a `store.apoena.dev` URL. A 404 after a redirect means the Gitea release the Store serves is gone: stop and tell the user, since phones cannot install the App.

If the new version isn't there, check whether the Store fell back first. Since the Store's ADR 0008, a pinned Release that fails to download or validate no longer fails the build: the Store keeps serving the previous version and lists the App in `store.json` (a missing `stale` field means nothing is stale):

```bash
curl -fsS https://store.apoena.dev/fdroid/store.json | jq -c --arg id "$APP_ID" '(.stale // [])[] | select(.id == $id)'
```

If it prints the App, show its `reason` and stop: the Release itself is broken (wrong APK name, package id or versionName, or a bad signature), and a rebuild does not help. Fix forward with a new Release. Skip Step 7, so the release the Store still serves is kept.

If it prints nothing, check the pin: `curl -fsS https://git.apoena.dev/api/v1/repos/julien/store/raw/apps.yaml | grep -A3 "id: $APP_ID"`. No `version: vX.Y.Z` there means the pin step did not write it: read its log. If it says the App is pinned higher, the Store is right as it is. Otherwise add the line by hand in `~/projects/store` (`git pull --rebase` first), commit `chore(apps): pin $APP_ID vX.Y.Z` and push. With the pin in place, find the Store's latest Coolify deployment (Store app UUID `urzae6uwh0lzk352gqvuug6n`):

```bash
API=https://platform.apoena.dev/api/v1; AUTH="Authorization: Bearer $COOLIFY_API_TOKEN"
curl -fsS -H "$AUTH" "$API/deployments/applications/urzae6uwh0lzk352gqvuug6n?take=2" | jq -c '.deployments[] | {deployment_uuid, status, created_at}'
```

- `queued` behind an older `in_progress` deployment: Coolify runs one deployment at a time. If the older one's last log line is `Gracefully shutting down build container` and it has not moved for 10 minutes, it is stuck (its new container is already live). Cancel it with `curl -fsS -X POST -H "$AUTH" "$API/deployments/<old uuid>/cancel"`; yours then starts.

- `in_progress` / `queued`: run `~/.claude/skills/apoena-coolify-deploy/wait-deploy.sh urzae6uwh0lzk352gqvuug6n <deployment uuid>` as a background Bash command (`run_in_background: true`, `timeout` 900000). It sleeps once for the Store's usual deploy time (median of its last deploys, about 1 minute), then checks every 15 s, and exits 0 on `finished`, 1 on `failed`/`cancelled*` (printing the last 15 log lines), 2 when still running past twice the usual time (at least 10 min). On exit 0, re-check the index.
- `failed` on a transient Coolify error (e.g. `container name ... is already in use`): trigger one rebuild with `curl -fsS -X POST -H "$AUTH" "$API/deploy?uuid=urzae6uwh0lzk352gqvuug6n&force=false"` (no image exists for a failed commit, so Coolify builds it, with cache), watch the new deployment the same way, then re-check the index. A rebuild only regenerates the Repo from `apps.yaml`, so it is safe to repeat.
- Fails for any other reason, or fails again: show the log lines and stop. The Gitea release is still fine. Skip Step 7: the older releases stay until the Store lists the new one.

## Step 7 — Keep the last five releases, check the disk

Only after the Store index lists the new version and the App is not stale (Step 6).

1. Keep this App's five newest releases that have an APK (the new tag is one of them) and delete the others. A release with no APK (a failed run) goes too. Never delete the release the Store serves: phones download its APK from Gitea (ADR 0009), and a Store rebuild needs it. Keep every git tag: `DELETE /releases/{id}` removes the release and its APK, not the tag.

   ```bash
   SERVED=v$(curl -fsS https://store.apoena.dev/fdroid/repo/index-v2.json \
     | jq -r --arg id "$APP_ID" '.packages[$id].versions[].manifest.versionName')
   curl -fsS -H "$H" "$G/repos/$OWNER/$REPO/releases?limit=50" \
     | jq -r --arg served "$SERVED" '(map(select(any(.assets[]; .name | endswith(".apk")))) | sort_by(.created_at) | reverse | .[:5] | map(.id)) as $keep
         | .[] | select(.tag_name != $served) | select(.id as $i | $keep | index($i) | not) | "\(.id) \(.tag_name)"'
   # for each id: curl -fsS -X DELETE -H "$H" "$G/repos/$OWNER/$REPO/releases/<id>"   (204 = deleted)
   ```

   Then list the releases again: at most five remain, each with its APK, and `vX.Y.Z` is the newest.

2. Check the server disk (read-only). Don't run a cleanup here: Coolify runs a forced Docker cleanup every night at midnight, and a cleanup removes the unused images and the build cache of every app on the server, so each app's next deploy builds without cache. The last cleanup run on the server (UUID `adnwww057yrh5a1b1nfo5o26`) gives the disk usage; the API returns a bare array:

   ```bash
   curl -fsS -H "$AUTH" "$API/servers/adnwww057yrh5a1b1nfo5o26/docker-cleanup/executions" \
     | jq -r '.[0] | "\(.created_at) \(.message)"'
   ```

   The message reads `Disk usage before: N%, Disk usage after: M%`. If N or M is 90 or more, warn the user and give the time of that run. They decide whether to run a manual cleanup (`POST $API/servers/<uuid>/docker-cleanup/run`) or look on the server (`du`): about 83% of the disk is data that Docker cleanup cannot free.

## Step 8 — Report

One short summary: version and why (the bump rule that applied), release URL, APK name, whether the Store index lists it and the APK downloads (or, if the App is stale, the reason from `store.json`), how many old releases were deleted, and the disk usage from the last cleanup run (with a warning at 90% or more). Mention that Neo Store picks it up on its next repo sync (pull to refresh).

</what-to-do>
