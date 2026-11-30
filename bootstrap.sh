#!/bin/bash
#
# Bootstrap a fresh machine (macOS or Debian/Ubuntu Linux):
# prerequisites, Homebrew (Linuxbrew on Linux), the dotfiles repository,
# GNU Stow, antidote and zsh as the login shell.
#
# Run it from a clone, or straight from GitHub:
#   curl -fsSL https://raw.githubusercontent.com/bbotella/personal-dotfiles/main/bootstrap.sh | bash
#
# Override the repository with DOTFILES_REPO=<url>.

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

DOTFILES_REPO="${DOTFILES_REPO:-https://github.com/bbotella/personal-dotfiles.git}"
DOTFILES_DIR="$HOME/personal-dotfiles"

# Logging
LOG_FILE="$HOME/.dotfiles-install.log"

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

 🚀 Bootstrap Script v3.0
EOF
    echo -e "${NC}"
}

check_os() {
    case "$OSTYPE" in
        darwin*)
            OS=macos
            ;;
        linux*)
            OS=linux
            # shellcheck disable=SC1091
            [[ -r /etc/os-release ]] && . /etc/os-release
            case "${ID:-}${ID_LIKE:-}" in
                *debian*|*ubuntu*) ;;
                *) warning "Untested distribution (${ID:-unknown}); continuing, but apt is assumed" ;;
            esac
            ;;
        *)
            error "Unsupported operating system: $OSTYPE"
            exit 1
            ;;
    esac
    success "Detected: $OS"
}

install_prerequisites() {
    if [[ "$OS" == "macos" ]]; then
        info "Checking for Xcode Command Line Tools..."
        if xcode-select -p &> /dev/null; then
            success "Xcode Command Line Tools already installed"
        else
            info "Installing Xcode Command Line Tools..."
            xcode-select --install
            warning "Please complete the Xcode Command Line Tools installation and run this script again"
            exit 1
        fi
    else
        info "Checking Linuxbrew prerequisites..."
        local missing=0 cmd
        for cmd in gcc make curl git file ps; do
            command -v "$cmd" &> /dev/null || missing=1
        done
        if [[ $missing -eq 1 ]]; then
            info "Installing build-essential, procps, curl, file and git (needs sudo)..."
            sudo apt-get update
            sudo apt-get install -y build-essential procps curl file git
            success "Prerequisites installed"
        else
            success "Prerequisites already installed"
        fi
    fi
}

# Print the path of an existing brew binary, if any
find_brew() {
    local candidate
    for candidate in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
        if [[ -x "$candidate" ]]; then
            echo "$candidate"
            return 0
        fi
    done
    return 1
}

install_homebrew() {
    info "Checking for Homebrew..."
    local brew_bin
    if brew_bin="$(find_brew)"; then
        success "Homebrew already installed ($brew_bin)"
    else
        info "Installing Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
        brew_bin="$(find_brew)" || { error "Homebrew installation failed"; exit 1; }
        success "Homebrew installed successfully"
    fi

    # Make brew available in this session. The dotfiles' .zprofile adds it to the
    # PATH of future shells, so nothing is appended to any dotfile here.
    eval "$("$brew_bin" shellenv)"

    info "Updating Homebrew..."
    brew update
}

install_git() {
    info "Checking for Git..."
    if command -v git &> /dev/null; then
        success "Git already installed"
    else
        info "Installing Git via Homebrew..."
        brew install git
        success "Git installed successfully"
    fi
}

setup_dotfiles_repo() {
    if [[ -d "$DOTFILES_DIR" ]]; then
        info "Dotfiles directory already exists"
        cd "$DOTFILES_DIR"
        if git rev-parse --git-dir > /dev/null 2>&1; then
            info "Pulling latest changes..."
            git pull --ff-only
            success "Dotfiles updated"
        else
            warning "Directory exists but is not a git repository"
        fi
    else
        info "Cloning dotfiles repository..."
        git clone "$DOTFILES_REPO" "$DOTFILES_DIR"
        cd "$DOTFILES_DIR"
        success "Dotfiles repository cloned"
    fi
}

brew_install_if_missing() {
    local formula="$1"
    if brew list --formula "$formula" &> /dev/null; then
        success "$formula already installed"
    else
        info "Installing $formula..."
        brew install "$formula"
        success "$formula installed"
    fi
}

install_essential_tools() {
    info "Installing essential tools..."
    brew_install_if_missing stow
    brew_install_if_missing antidote
}

setup_shell() {
    info "Setting up shell..."

    local zsh_path current_shell
    if [[ "$OS" == "macos" ]]; then
        zsh_path=/bin/zsh
        current_shell="$SHELL"
    else
        brew_install_if_missing zsh
        zsh_path="$(brew --prefix)/bin/zsh"
        current_shell="$(getent passwd "$USER" | cut -d: -f7)"
    fi

    if [[ "$current_shell" == "$zsh_path" ]]; then
        success "Zsh is already the default shell"
        return
    fi

    info "Changing default shell to $zsh_path..."
    if ! grep -qx "$zsh_path" /etc/shells; then
        echo "$zsh_path" | sudo tee -a /etc/shells > /dev/null
    fi
    if [[ "$OS" == "linux" ]]; then
        sudo chsh -s "$zsh_path" "$USER"
    else
        chsh -s "$zsh_path"
    fi
    success "Default shell changed to zsh"
    warning "Open a new login session for the change to take effect"
}

create_directories() {
    info "Creating necessary directories..."
    mkdir -p "$HOME/.config"
    mkdir -p "$HOME/.local/bin"
    success "Directories created"
}

main() {
    print_banner
    log "Starting dotfiles bootstrap process"

    check_os
    install_prerequisites
    install_homebrew
    install_git
    setup_dotfiles_repo
    install_essential_tools
    create_directories
    setup_shell

    success "Bootstrap process completed!"
    info "Next steps:"
    echo "  1. Run './install.sh' to install the packages and link your dotfiles"
    echo "  2. Open a new terminal session"

    log "Bootstrap process completed successfully"
}

# Run main function
main "$@"
