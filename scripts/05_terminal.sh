#!/usr/bin/env bash
# =============================================================================
# Script: 05_terminal.sh
# Description: Configures Zsh, installs plugins, sets up Starship prompt,
#              and configures Kitty terminal.
# =============================================================================

log "--- [Phase 5: Terminal Configuration] ---"

# Carapace (multi-shell completion engine)
log "Installing Carapace..."
if ! command -v carapace &> /dev/null; then
    # Served key lacks a trailing newline, which rpm rejects
    key=$(mktemp)
    { curl -fsSL https://yum.fury.io/rsteube/gpg.key; echo; } > "$key"
    sudo rpm --import "$key"
    rm -f "$key"
    sudo zypper ar -f https://yum.fury.io/rsteube/ carapace || true
    sudo zypper refresh carapace
    sudo zypper in -y carapace-bin
fi

# Starship
log "Installing and configuring Starship prompt..."
sudo zypper in -y starship
mkdir -p "$HOME/.config"

# Atuin (shell history)
log "Installing Atuin..."
sudo zypper in -y atuin atuin-zsh-completion

# Kitty Configuration
log "Configuring Kitty terminal..."
mkdir -p "$HOME/.config/kitty"
cp "${SCRIPT_DIR}/conf/kitty.conf" "$HOME/.config/kitty/kitty.conf"

log "Downloading Catppuccin Mocha theme for Kitty..."
curl -sL https://raw.githubusercontent.com/catppuccin/kitty/main/themes/mocha.conf -o "$HOME/.config/kitty/mocha.conf"

# ZSH plugins (not in standard Tumbleweed repos)
log "Installing ZSH plugins from source..."
mkdir -p "$HOME/.zsh"
[ -d "$HOME/.zsh/zsh-syntax-highlighting" ] || git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$HOME/.zsh/zsh-syntax-highlighting"
[ -d "$HOME/.zsh/zsh-autosuggestions" ]     || git clone https://github.com/zsh-users/zsh-autosuggestions.git "$HOME/.zsh/zsh-autosuggestions"
[ -d "$HOME/.zsh/zsh-completions" ]         || git clone https://github.com/zsh-users/zsh-completions.git "$HOME/.zsh/zsh-completions"
[ -d "$HOME/.zsh/fzf-tab" ]                 || git clone https://github.com/Aloxaf/fzf-tab.git "$HOME/.zsh/fzf-tab"
[ -d "$HOME/.zsh/forgit" ]                  || git clone https://github.com/wfxr/forgit.git "$HOME/.zsh/forgit"

# NOTE: .zshrc itself is owned by the dotfiles repo, symlinked in by 06_dotfiles.sh.

# openSUSE's /etc/zshrc runs compinit before ~/.zshrc, using only the default
# fpath, so completions from dirs that .zshrc adds (zsh-completions, forgit) are
# missing from the dump. Skip it: .zshrc runs compinit itself once fpath is
# complete. Must be in ~/.zshenv, which is read before /etc/zshrc.
touch "$HOME/.zshenv"
grep -q '^skip_global_compinit=1' "$HOME/.zshenv" || printf '\nskip_global_compinit=1\n' >> "$HOME/.zshenv"

# Change default shell
log "Changing default shell to zsh..."
sudo chsh -s "$(which zsh)" "$USER"
