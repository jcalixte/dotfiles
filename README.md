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
| `zsh/plugins/` | submodules: spaceship prompt, zsh-autosuggestions, zsh-autopair, fzf-git.sh |
| `gitconfig`, `git/` | git; `git/linux.gitconfig` or `git/macos.gitconfig` is linked as `~/.config/git/platform.gitconfig` and included |
| `ssh/config` | ssh hosts |
| `claude/`, `skills/` | Claude Code settings, status line and skills, linked into `~/.claude` |
| `zed/`, `ghostty/` | editor and terminal |
| `niri/`, `vicinae/`, `kanata/`, `environment.d/` | Linux desktop: window manager, launcher, keyboard remapping |
| `isocast/` | streaming: toucan stinger transition, a snapshot of the scenes and the transition key's script (Linux) |
| `udev/` | device access rules, copied by hand (Linux) |
| `hammerspoon/`, `rectangle/` | macOS window management |
| `pam/` | Howdy face unlock for `sudo` and Pond's lockscreen (Linux) |
| `packages/` | package lists for pacman, the AUR and Homebrew |

## Per-OS config

Shared files stay OS-neutral. What differs lives in a per-OS file:

- dotbot links it only on the right OS (an `if: uname` guard in `install.conf.yaml`), as with `ghostty/linux.ghostty` and `git/*.gitconfig`
- or zsh sources it at startup (`zsh/linux.zsh`, `zsh/macos.zsh`).

Rectangle's plist is imported with `defaults import` instead of linked, since macOS replaces a symlinked plist with a plain file.

## Face unlock (Linux)

Howdy uses the webcam's infrared sensor to unlock `sudo` and Pond's lockscreen, with the password as fallback. Login at boot keeps the password, since gnome-keyring unlocks with it. After `./install` and installing `howdy`:

```sh
sudo pam/install   # copies pam/pond-lock, adds Howdy to /etc/pam.d/sudo, points Howdy at the IR camera
sudo howdy add     # once per pose or lighting; three or four models match reliably
```

The PAM files are copied, not linked: `/etc/pam.d` must stay root-owned. `niri/cfg/misc.kdl` sets `POND_PAM_SERVICE`, so the lockscreen uses `pond-lock`. Claude Code denies `sudo` in `claude/settings.json`, since Howdy would otherwise approve an agent's `sudo` while you sit at the desk.

## Streaming scenes (Linux)

isocast rewrites its live collection after every change, so `isocast/collection.toml` is a snapshot, not a link. After `./install`:

```sh
isocast collection import --switch ~/.dotfiles/isocast/collection.toml   # restore
isocast collection export > ~/.dotfiles/isocast/collection.toml          # update the snapshot
```

The snapshot names the camera and holds absolute paths to the stinger under `/home/apoena`. `isocast/toucan-stinger/render.py` regenerates the video from the toucan in the `apoena` website repo.

### Transition key

A key on the Work Louder pad sends F13, which niri binds to `isocast/take`: isocast's Transition button, ignoring presses until the transition has finished. The pad stores its own keymap; to edit it in [VIA](https://usevia.app) from a Chromium browser, allow access first, then replug the pad:

```sh
sudo install -m644 udev/70-worklouder.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
```

## Private config

`zsh/private.zsh` is gitignored and sourced if present: put tokens and work-only settings there.

## CI

`.github/workflows/ci.yml` runs shellcheck and `zsh -n` on the shell files.
