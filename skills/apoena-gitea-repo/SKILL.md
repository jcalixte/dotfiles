---
name: apoena-gitea-repo
description: Use when a local project needs a Gitea repo (public by default) on git.apoena.dev and a first push — creates it with `gt` (the Gitea CLI), wires the SSH remote on port 22222, and commits. Covers the token-scope error that makes `gt repo create` fail, that push-to-create is disabled server-side, and why deployed repos must stay public. Called by apoena-new, or on its own for an existing directory.
---

<what-to-do>

## Inputs

- **App name** (kebab-case) — the repo name.
- **Project dir** — must already contain the code to push.
- **Description** — defaults to `<app-name>.apoena.dev`.
- **Visibility** — defaults to **public**. See [Visibility](#visibility) before choosing private.

## Prerequisite — gt and its token

`gt` is the official Gitea CLI (`gitea/cli`, which replaced `tea`). `gt --version` must work; if not, `brew install gitea-cli` (or `curl -fsSL https://gitea.com/gitea/cli/raw/branch/main/scripts/install.sh | sh`).

gt authenticates from the environment: `GITEA_TOKEN` is the PAT and `GITEA_CLI_HOST` the instance. The Paseo container sets both. Elsewhere, start every Bash command that calls gt with:

```bash
export GITEA_TOKEN="${GITEA_TOKEN:-$TEA_TOKEN}" GITEA_CLI_HOST=https://git.apoena.dev
```

Shell state does not carry over between Bash calls, so repeat it each time. Check with `gt auth status`: it must list `https://git.apoena.dev` with source `environment`. No `gt auth login` is needed: `GITEA_TOKEN` takes precedence over any stored login.

## Create + push

```bash
git init -b main
git add -A
git status --short    # sanity-check node_modules/dist are NOT staged before committing
git commit -m "chore: initial scaffold"
export GITEA_TOKEN="${GITEA_TOKEN:-$TEA_TOKEN}" GITEA_CLI_HOST=https://git.apoena.dev
gt repo create <app-name> --description "<app-name>.apoena.dev"
# private instead: add --private (see Visibility)
git remote add origin ssh://git@git.apoena.dev:22222/julien/<app-name>.git
git push -u origin main
```

The repo is created under the token's user (`julien`); `--org` is only for organizations. Add `--dry-run` to see the request without sending it.

**Do not add `Co-authored-by` to the commit** (per `~/CLAUDE.md`).

## Visibility

`gt repo create --private` works, given a token that is allowed to create repos at all.

**Default to public, and keep it public whenever the app will be deployed.** `apoena-coolify-deploy` clones over HTTPS with no credentials and no deploy key, so a private repo fails at the git-clone step of the first deploy. Private is only safe for a repo that stays off Coolify.

When called from **apoena-new**, the answer is always public — that chain ends in a Coolify deploy. Standalone, ask if it is not obvious.

## Failure modes

`gt repo create` fails in two distinguishable ways. Match the message before reacting.

**`this endpoint is not available for public-only tokens`**
The PAT in `$GITEA_TOKEN` cannot create repositories. Nothing you pass on the command line fixes it.

Read this one carefully: "public-only" describes the *token*, not the repo's visibility. It is **not** telling you the repo must be public — the call fails identically with and without `--private`. Do not respond by dropping `--private`, and do not ask the user to choose a visibility; the question is moot until the token is fixed.

`GITEA_TOKEN` takes precedence over any stored gt login, so the token itself is wrong. Gitea's token form has a **"Public only" checkbox separate from the scope checkboxes**; while it is ticked Gitea rejects `POST /user/repos` outright, and granting `write:repository` changes nothing. Ask the user for a new PAT from `https://git.apoena.dev/user/settings/applications` with **"Public only" unchecked**, `write:repository` and `read:user` granted, to put in `TEA_TOKEN`, then re-run the command above.

**The repo already exists**
Ask the user whether to push to the existing one or pick a new name.

### Push-to-create is not a fallback

`ENABLE_PUSH_CREATE_USER` is off on this Gitea, so pushing to a URL for a repo that does not exist fails with `Push to create is not enabled for users.` The repo must exist before `git push`. If repo creation is blocked on token scope, the only route is the user creating it in the web UI (`https://git.apoena.dev/repo/create?name=<app-name>`, no README or .gitignore) and you pushing into it after.

## Hand back

Report the visibility you created it with, and both URLs:

- Browse / clone (HTTPS, what Coolify uses): `https://git.apoena.dev/julien/<app-name>` — sanity-check with `git ls-remote https://git.apoena.dev/julien/<app-name>.git refs/heads/main`.
- Push remote (SSH): `ssh://git@git.apoena.dev:22222/julien/<app-name>.git`.

</what-to-do>

<supporting-info>

The Gitea PAT is also available as the env var **`$TEA_TOKEN`**, exported from `~/.dotfiles/zsh/private.zsh` — that's what downstream webhook creation uses. Do NOT parse gt's config or keyring or search the filesystem for a token; the sandbox blocks credential hunting and the env var is authoritative.

</supporting-info>
