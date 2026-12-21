# Debian/Ubuntu: stop /etc/zsh/zshrc from running its own compinit, zsh/core.zsh does it
skip_global_compinit=1

# Toolchains whose installers add themselves here (rustup, Vite+)
[[ -f $HOME/.cargo/env ]] && . $HOME/.cargo/env
[[ -f $HOME/.vite-plus/env ]] && . $HOME/.vite-plus/env
