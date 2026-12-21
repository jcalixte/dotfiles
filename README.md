# dotfiles

Shell, git, editor, terminal and window-manager config for Arch Linux (niri) and macOS, plus Claude Code settings and skills. Linked into place by [dotbot](https://github.com/anishathalye/dotbot).

## New machine

```sh
git clone --recurse-submodules git@github.com:jcalixte/dotfiles ~/.dotfiles
cd ~/.dotfiles

# Arch
sudo pacman -S --needed - < <(grep -v '^#' packages/arch.txt)
paru -S --needed - < <(grep -v '^#' packages/aur.txt)

# macOS
brew bundle --file packages/Brewfile

./install
chsh -s "$(command -v zsh)"
```

`./install` is idempotent: rerun it after pulling. It updates the submodules, links every file listed in `install.conf.yaml` and removes dead links in `~`.

## Layout

| Path | What |
|---|---|
| `zshrc`, `zsh/` | zsh, no framework. `core.zsh` holds history, completion and key bindings, `git.zsh` the git aliases, `linux.zsh` / `macos.zsh` the per-OS parts |
| `zsh/plugins/` | submodules: spaceship prompt, zsh-autosuggestions, zsh-autopair |
| `gitconfig`, `git/` | git; `git/linux.gitconfig` or `git/macos.gitconfig` is linked as `~/.config/git/platform.gitconfig` and included |
| `ssh/config` | ssh hosts |
| `claude/`, `skills/` | Claude Code settings, status line and skills, linked into `~/.claude` |
| `zed/`, `ghostty/` | editor and terminal |
| `niri/`, `vicinae/`, `kanata/`, `environment.d/` | Linux desktop: window manager, launcher, keyboard remapping |
| `hammerspoon/`, `rectangle/` | macOS window management |
| `packages/` | package lists for pacman, the AUR and Homebrew |

## Per-OS config

Shared files stay OS-neutral. What differs lives in a per-OS file:

- dotbot links it only on the right OS (an `if: uname` guard in `install.conf.yaml`), as with `ghostty/linux.ghostty` and `git/*.gitconfig`
- or zsh sources it at startup (`zsh/linux.zsh`, `zsh/macos.zsh`).

Rectangle's plist is imported with `defaults import` instead of linked, since macOS replaces a symlinked plist with a plain file.

## Private config

`zsh/private.zsh` is gitignored and sourced if present: put tokens and work-only settings there.

## CI

`.github/workflows/ci.yml` runs shellcheck and `zsh -n` on the shell files, then runs `./install` in an empty `$HOME` on Ubuntu and macOS and fails if an interactive zsh prints anything on stderr.
