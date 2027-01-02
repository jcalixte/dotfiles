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
| `isocast/` | streaming: the transition key's script (Linux) |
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

The isocast scenes and the stinger transition live in their own repo, [apoena-cast](https://git.apoena.dev/julien/apoena-cast). Clone it to `~/jclab/apoena-cast` and run its `./install`.

### Transition and scene keys

The keys of the Work Louder pad, which niri binds to `isocast/take`, `isocast/studio`, `isocast/cover` and `isocast/mute`:

| | 1 | 2 | 3 | 4 |
|---|---|---|---|---|
| Row 1 | knob | Cover (Shift+F19) | Mute Mic (Shift+F18) | knob |
| Row 2 | Intro (F13) | Pomodoro (F14) | Pomodoro Camera (Shift+F14) | Outro (F15) |
| Row 3 | Screen (F16) | Screen + Camera (F17) | Camera + Chat (F18) | Camera (F19) |
| Row 4 | pad lights | Studio Mode (Shift+F24) | Transition (F24) | pad layer |

The scene keys go straight to their scene; in Studio Mode they only put it in the preview, and Transition puts it on air. Cover cuts to the blank Cover scene and mutes the mic; pressed again, it goes back to the scene before and unmutes. Leave it with Cover and not a scene key or Transition, which would keep the mic muted until you press Mute Mic. Mute Mic turns isocast's mic off or on and shows a notification; it does nothing on the Cover scene. Don't use isocast's own cover (`isocast cover`, or the button in the app): on niri, scenes with the screen then stay black until `isocast restart`. The Studio Mode key turns it on or off. Presses that would change the scene on air are ignored until the transition has finished, or when the scene is already on air.

The pad stores its own keymap; to edit it in [VIA](https://usevia.app) from a Chromium browser, allow access first, then replug the pad:

```sh
sudo install -m644 udev/70-worklouder.rules /etc/udev/rules.d/
sudo udevadm control --reload-rules
```

## Private config

`zsh/private.zsh` is gitignored and sourced if present: put tokens and work-only settings there.

## CI

`.github/workflows/ci.yml` runs shellcheck and `zsh -n` on the shell files.

## Licence

[MIT](LICENSE): reuse anything, keep the copyright notice. It doesn't cover other people's work, which stays under its authors' terms:

- the submodules (`dotbot`, `zsh/plugins/`)
- `skills/tldraw-offline`, installed by tldraw Desktop
- `skills/systematic-debugging`, adapted from [superpowers](https://github.com/obra/superpowers) ([MIT](skills/systematic-debugging/LICENSE), Jesse Vincent)
- `skills/ai-writing-tropes`, adapted from [tropes.fyi](https://tropes.fyi)
