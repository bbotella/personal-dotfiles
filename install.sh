#!/bin/bash
#
# Install the packages and link the dotfiles (macOS or Debian/Ubuntu Linux).
#
# Usage:
#   ./install.sh                  # packages + link the default stow packages
#   ./install.sh --no-packages    # only link, do not run brew bundle
#   ./install.sh zsh nvim ssh     # link only the given stow packages
#
# Default stow packages: zsh aliases nvim git bat (plus ghostty on macOS, herdr on Linux).
# Optional packages such as `ssh` are linked only when named explicitly.

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging
LOG_FILE="$HOME/.dotfiles-install.log"
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d-%H%M%S)"
DOTFILES="${DOTFILES:-$HOME/personal-dotfiles}"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOG_FILE"
}

info() {
    echo -e "${BLUE}ℹ️  $1${NC}" | tee -a "$LOG_FILE"
}

success() {
    echo -e "${GREEN}✅ $1${NC}" | tee -a "$LOG_FILE"
}

warning() {
    echo -e "${YELLOW}⚠️  $1${NC}" | tee -a "$LOG_FILE"
}

error() {
    echo -e "${RED}❌ $1${NC}" | tee -a "$LOG_FILE"
}

print_banner() {
    echo -e "${BLUE}"
    cat << "EOF"
      _       _      __ _ _
   __| | ___ | |_   / _(_) | ___  ___
  / _` |/ _ \| __| | |_| | |/ _ \/ __|
 | (_| | (_) | |_  |  _| | |  __/\__ \
  \__,_|\___/ \__| |_| |_|_|\___||___/

 🔗 Dotfiles Installer v3.0
EOF
    echo -e "${NC}"
}

detect_os() {
    case "$OSTYPE" in
        darwin*) OS=macos ;;
        linux*)  OS=linux ;;
        *)
            error "Unsupported operating system: $OSTYPE"
            exit 1
            ;;
    esac

    if [[ "$OS" == "macos" ]]; then
        BREWFILE="brew/Brewfile"
        DEFAULT_PACKAGES=(zsh aliases nvim git bat ghostty)
    else
        BREWFILE="brew/Brewfile.linux"
        DEFAULT_PACKAGES=(zsh aliases nvim git bat herdr)
    fi
    info "Detected $OS (Brewfile: $BREWFILE)"
}

# Make an installed brew visible in this session
load_brew() {
    command -v brew &> /dev/null && return 0
    local candidate
    for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
        if [[ -x "$candidate" ]]; then
            eval "$("$candidate" shellenv)"
            return 0
        fi
    done
    return 1
}

check_dependencies() {
    info "Checking dependencies..."

    load_brew || true

    if ! command -v stow &> /dev/null; then
        error "GNU Stow is not installed. Please run bootstrap.sh first."
        exit 1
    fi

    if ! command -v brew &> /dev/null; then
        warning "Homebrew not found. Package installation will be skipped."
    fi

    success "Dependencies check completed"
}

backup_existing_configs() {
    info "Creating backup of existing configurations..."
    mkdir -p "$BACKUP_DIR"

    # List of common config files/dirs to backup
    local configs=(
        ".zshrc" ".zshenv" ".zprofile" ".aliases.sh"
        ".gitconfig"
        ".config/nvim" ".config/ghostty"
    )

    local backed_up=0
    for config in "${configs[@]}"; do
        if [[ -e "$HOME/$config" ]] && [[ ! -L "$HOME/$config" ]]; then
            mkdir -p "$BACKUP_DIR/$(dirname "$config")"
            cp -r "$HOME/$config" "$BACKUP_DIR/$config"
            info "Backed up: $config"
            backed_up=$((backed_up + 1))
        fi
    done

    if [[ $backed_up -gt 0 ]]; then
        success "Backed up $backed_up configurations to $BACKUP_DIR"
    else
        info "No existing configurations found to backup"
        rmdir "$BACKUP_DIR" 2>/dev/null || true
    fi
}

install_packages() {
    if [[ "$SKIP_PACKAGES" == "1" ]]; then
        info "Skipping package installation (--no-packages)"
        return
    fi
    if ! command -v brew &> /dev/null; then
        warning "Homebrew not installed, skipping package installation"
        return
    fi
    if [[ ! -f "$DOTFILES/$BREWFILE" ]]; then
        warning "$BREWFILE not found, skipping package installation"
        return
    fi

    info "Checking Homebrew packages..."
    cd "$DOTFILES"
    if brew bundle check --file="$BREWFILE" &> /dev/null; then
        success "All Homebrew packages are already installed"
    else
        info "Installing missing Homebrew packages (existing ones are not upgraded)..."
        brew bundle install --no-upgrade --file="$BREWFILE" \
            || warning "Some packages failed to install, see the output above"
    fi

    # Recent Homebrew refuses to load formulae from a tap it does not trust yet,
    # which makes `brew bundle` skip sdkman-cli. Tap and install it explicitly.
    if grep -q 'sdkman-cli' "$BREWFILE" && ! brew list --formula sdkman-cli &> /dev/null; then
        info "Installing sdkman-cli from its tap..."
        brew tap sdkman/tap
        brew install sdkman/tap/sdkman-cli \
            || warning "Could not install sdkman-cli (try: brew trust sdkman/tap)"
    fi
}

# The versioned ~/.gitconfig includes ~/.gitconfig.local for the identity.
# Create that file and move a pre-existing plain ~/.gitconfig out of stow's way.
setup_git_identity() {
    local local_cfg="$HOME/.gitconfig.local"
    local main_cfg="$HOME/.gitconfig"

    if [[ ! -e "$local_cfg" ]]; then
        if [[ -f "$main_cfg" && ! -L "$main_cfg" ]] && grep -q '^\[user\]' "$main_cfg"; then
            cp "$main_cfg" "$local_cfg"
            success "Copied your existing git identity to $local_cfg"
        elif [[ -t 0 ]]; then
            local name email
            read -r -p "Git user.name: " name
            read -r -p "Git user.email: " email
            printf '[user]\n    name = %s\n    email = %s\n' "$name" "$email" > "$local_cfg"
            success "Created $local_cfg"
        else
            warning "No git identity found. Create $local_cfg with a [user] section."
        fi
    else
        success "Git identity file already exists ($local_cfg)"
    fi

    if [[ -f "$main_cfg" && ! -L "$main_cfg" ]]; then
        mv "$main_cfg" "$main_cfg.pre-stow.bak"
        info "Moved your old ~/.gitconfig to ~/.gitconfig.pre-stow.bak"
    fi
}

link_packages() {
    cd "$DOTFILES"
    info "Linking dotfiles configurations..."

    local packages=("$@")
    info "Packages: ${packages[*]}"

    local failed_packages=()
    local package
    for package in "${packages[@]}"; do
        if [[ ! -d "$package" ]]; then
            error "Unknown package: $package"
            failed_packages+=("$package")
            continue
        fi
        info "Installing package: $package"
        if stow -R "$package"; then
            success "Linked $package"
        else
            error "Failed to link $package"
            failed_packages+=("$package")
        fi
    done

    if [[ ${#failed_packages[@]} -eq 0 ]]; then
        success "All dotfiles linked successfully!"
    else
        warning "Failed to link ${#failed_packages[@]} packages: ${failed_packages[*]}"
        warning "Check for conflicts (a real file already exists at the target)"
    fi
}

sync_neovim_plugins() {
    if [[ "$SKIP_PACKAGES" == "1" ]] || ! command -v nvim &> /dev/null; then
        return
    fi
    if [[ -f "$DOTFILES/nvim/.config/nvim/lazy-lock.json" ]]; then
        info "Restoring Neovim plugins from lazy-lock.json..."
        nvim --headless "+Lazy! restore" +qa > /dev/null 2>&1 \
            && success "Neovim plugins restored" \
            || warning "Neovim plugin restore failed; run :Lazy restore manually"
    fi
}

# Parse arguments
SKIP_PACKAGES=0
PACKAGES=()
for arg in "$@"; do
    case "$arg" in
        --no-packages) SKIP_PACKAGES=1 ;;
        -h|--help)
            sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        *) PACKAGES+=("$arg") ;;
    esac
done

print_banner
log "Starting dotfiles installation process"

# Verify dotfiles directory exists
if [[ ! -d "$DOTFILES" ]]; then
    error "Dotfiles directory not found at $DOTFILES"
    error "Please run bootstrap.sh first to set up the repository"
    exit 1
fi

cd "$DOTFILES"

detect_os
check_dependencies
backup_existing_configs
install_packages

# Packages to link: the ones named on the command line, or the OS defaults
if [[ ${#PACKAGES[@]} -eq 0 ]]; then
    PACKAGES=("${DEFAULT_PACKAGES[@]}")
fi

# The git identity only matters when the git package is going to be linked
for pkg in "${PACKAGES[@]}"; do
    if [[ "$pkg" == "git" ]]; then
        setup_git_identity
    fi
done

link_packages "${PACKAGES[@]}"
sync_neovim_plugins

# Post-installation steps
info "Post-installation steps:"
echo "  1. Open a new terminal session (or run 'exec zsh -l')"
echo "  2. Run 'p10k configure' to set up Powerlevel10k theme"
echo "  3. Check '$LOG_FILE' for detailed logs"

if [[ -d "$BACKUP_DIR" ]]; then
    echo "  4. Your old configs are backed up in '$BACKUP_DIR'"
fi

success "Dotfiles installation completed!"
log "Dotfiles installation process completed"
