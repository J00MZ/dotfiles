#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.dotfiles_backup/$(date +%Y%m%d_%H%M%S)"

info() { printf "\033[0;34m[INFO]\033[0m %s\n" "$1"; }
success() { printf "\033[0;32m[OK]\033[0m %s\n" "$1"; }
warn() { printf "\033[0;33m[WARN]\033[0m %s\n" "$1"; }
error() { printf "\033[0;31m[ERROR]\033[0m %s\n" "$1"; exit 1; }

detect_os() {
    case "$(uname -s)" in
        Darwin) echo "macos" ;;
        Linux) echo "linux" ;;
        *) error "Unsupported OS" ;;
    esac
}

detect_arch() {
    case "$(uname -m)" in
        arm64|aarch64) echo "arm64" ;;
        x86_64) echo "x86_64" ;;
        *) error "Unsupported architecture" ;;
    esac
}

get_homebrew_prefix() {
    if [[ "$(detect_arch)" == "arm64" ]]; then
        echo "/opt/homebrew"
    else
        echo "/usr/local"
    fi
}

backup_file() {
    local file="$1"
    if [[ -e "$file" && ! -L "$file" ]]; then
        mkdir -p "$BACKUP_DIR"
        cp -R "$file" "$BACKUP_DIR/"
        warn "Backed up $file to $BACKUP_DIR/"
    fi
}

link_file() {
    local src="$1"
    local dest="$2"
    
    if [[ ! -e "$src" ]]; then
        warn "Source file $src does not exist, skipping"
        return
    fi
    
    backup_file "$dest"
    
    if [[ -L "$dest" ]]; then
        rm "$dest"
    fi
    
    mkdir -p "$(dirname "$dest")"
    ln -sf "$src" "$dest"
    success "Linked $dest -> $src"
}

install_homebrew() {
    if ! command -v brew &>/dev/null; then
        info "Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        eval "$("$(get_homebrew_prefix)/bin/brew" shellenv)"
    else
        success "Homebrew already installed"
    fi
}

install_brew_packages() {
    local brewfile="$DOTFILES_DIR/Brewfile"
    if [[ -f "$brewfile" ]]; then
        info "Installing Homebrew packages from Brewfile..."
        brew bundle --file="$brewfile"
        success "Homebrew packages installed"
    else
        warn "No Brewfile found, skipping package installation"
    fi
}

link_dotfiles() {
    info "Linking dotfiles..."
    
    link_file "$DOTFILES_DIR/zsh/zshrc" "$HOME/.zshrc"
    link_file "$DOTFILES_DIR/zsh/aliases" "$HOME/.aliases"
    link_file "$DOTFILES_DIR/zsh/functions" "$HOME/.functions"
    
    link_file "$DOTFILES_DIR/config/starship.toml" "$HOME/.config/starship.toml"
    link_file "$DOTFILES_DIR/config/atuin/config.toml" "$HOME/.config/atuin/config.toml"
    link_file "$DOTFILES_DIR/config/gh/config.yml" "$HOME/.config/gh/config.yml"
    
    success "Dotfiles linked"
}

link_aliases() {
    link_file "$DOTFILES_DIR/zsh/aliases" "$HOME/.aliases"
    link_file "$DOTFILES_DIR/zsh/functions" "$HOME/.functions"

    # Aliases load first: the functions use them.
    local name
    for name in aliases functions; do
        grep -qF ".$name\"" "$HOME/.zshrc" 2>/dev/null ||
            printf '\n[[ -f "$HOME/.%s" ]] && source "$HOME/.%s"\n' "$name" "$name" >> "$HOME/.zshrc"
    done
}

setup_shell() {
    local zsh_path
    zsh_path="$(which zsh)"
    
    if [[ "$SHELL" != "$zsh_path" ]]; then
        info "Changing default shell to zsh..."
        chsh -s "$zsh_path"
    fi
}

main() {
    info "Starting dotfiles installation..."
    info "OS: $(detect_os), Architecture: $(detect_arch)"
    info "Homebrew prefix: $(get_homebrew_prefix)"
    
    case "${1:-all}" in
        brew)
            install_homebrew
            install_brew_packages
            ;;
        link)
            link_dotfiles
            ;;
        aliases)
            link_aliases
            ;;
        all)
            install_homebrew
            install_brew_packages
            link_dotfiles
            setup_shell
            ;;
        *)
            echo "Usage: $0 [brew|link|aliases|all]"
            exit 1
            ;;
    esac
    
    success "Dotfiles installation complete!"
    info "Run 'source ~/.zshrc' or restart your terminal to apply changes"
}

main "$@"

