# Handover: finish the oh-my-zsh migration on macOS

For a Claude Code session on the Mac, in `~/.dotfiles`. Delete this file in the last commit.

## What changed (on Linux, 2026-12-21)

- oh-my-zsh is gone. `zshrc` sources `zsh/core.zsh` (history, completion, key bindings, ported from omz `lib/`), `zsh/git.zsh` (about 50 omz git aliases, same names) and three submodules in `zsh/plugins/`: spaceship-prompt, zsh-autosuggestions, zsh-autopair. PATH is deduped with `typeset -U path`.
- `./install` now updates every submodule, and every link creates its parent folders.
- `gitconfig` no longer has macOS paths. They moved to `git/macos.gitconfig`, linked as `~/.config/git/platform.gitconfig` and included from `gitconfig`.
- `packages/Brewfile` was written from what the config references, **without access to brew**. It is unverified.
- CI: `.github/workflows/ci.yml` (shellcheck, `zsh -n`, install into an empty `$HOME` on Ubuntu and macOS).

The Linux history was only two days old, so it said nothing useful about which omz aliases are used. The Mac history is the real data.

## Tasks

### 1. Pull and install

```sh
git pull --recurse-submodules
./install
```

Check:
- `readlink ~/.config/git/platform.gitconfig` points to `git/macos.gitconfig`
- `printf 'protocol=https\nhost=git.apoena.dev\n\n' | git credential fill | grep -c '^password='` prints `1`. Never print the credential itself.
- `git config --get-all safe.directory` lists the dotbot paths. Find out whether they are still needed: run `git -C ~/.dotfiles/dotbot status` with them removed. If it works, drop the `[safe]` section from `git/macos.gitconfig`.

### 2. The new shell

Open a new terminal tab (not `source ~/.zshrc` over an omz shell). Check:
- the spaceship prompt appears with git status, and nothing is printed on stderr
- arrow-up searches history by prefix, Tab opens the completion menu, autosuggestions appear
- startup time: `for i in 1 2 3; do /usr/bin/time zsh -i -c exit; done`

### 3. History scan (main task)

`~/.oh-my-zsh` is still on the Mac: use it as the reference for what omz defined.

Every frequent first word in the history that no longer resolves in the new shell is a candidate:

```zsh
sed 's/^: [0-9]*:[0-9]*;//' ~/.zsh_history | awk '{print $1}' | sort | uniq -c | sort -rn | head -150 > /tmp/top-words
while read n w; do
  [[ $(zsh -i -c "whence -w -- ${(q)w}" 2>/dev/null) == *": none" ]] && echo "$n $w"
done < /tmp/top-words
```

For each word in that list, look up where omz defined it:
- `grep -rn "alias $w=" ~/.oh-my-zsh/plugins/git ~/.oh-my-zsh/lib`
- plugin functions such as `extract`, `take`, `encode64`

Then sort each word into one of three groups:
- **Used and from omz** (say 3+ uses): add it to `zsh/git.zsh` (git aliases) or `zsh/core.zsh` (everything else, for example `ll`, `la`, `l` and `md` from omz `lib/directories.zsh`), with the omz definition.
- **A tool no longer installed, or a typo:** ignore it.
- **Unclear:** list it for the user and don't add it.

Show the user the list of additions before committing.

### 4. Reconcile the Brewfile

Compare `packages/Brewfile` with `brew leaves --installed-on-request` and `brew list --cask`:
- add what's installed and used by this config or daily work, and ask about the rest rather than dumping everything
- check the names that were guessed: `oven-sh/bun/bun`, `zulu@17`, `gcloud-cli`, `font-meslo-lg-nerd-font`
- find where `/opt/homebrew/bin/gt` (Gitea CLI) comes from, and add its tap and formula
- `brew bundle check --file packages/Brewfile` must pass

### 5. Clean up

- Once the shell has been used for a while with no missing alias: `rm -rf ~/.oh-my-zsh`.
- Delete this file.
- Commit as small conventional commits, without Co-authored-by lines.
- Push once the user says so; CI must pass on both OSes.
