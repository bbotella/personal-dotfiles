# 🏠 Personal Dotfiles

> Modern, organized, and efficient development environment configuration

A comprehensive collection of dotfiles featuring Neovim, Zsh with Oh My Zsh, and development tools. Managed with GNU Stow for easy deployment and maintenance.

*Based on [cchacin's dotfiles](https://github.com/cchacin/dotfiles) - thanks for the inspiration!*

## 🚀 Quick Start

```bash
# Clone the repository
git clone https://github.com/bbotella/personal-dotfiles.git ~/personal-dotfiles
cd ~/personal-dotfiles

# Install Homebrew, stow and zsh, then packages and symlinks
# (works on macOS and Debian/Ubuntu; see INSTALL.md)
./bootstrap.sh
./install.sh
```

## 📦 What's Included

### 🎯 **Core Tools**
- **Neovim** - Modern Vim-based editor with LSP, debugging, and plugins
- **Zsh + Oh My Zsh** - Enhanced shell with [Antidote](https://getantidote.github.io) plugin manager and [Powerlevel10k](https://github.com/romkatv/powerlevel10k) theme
- **Ghostty + Herdr** - GPU-accelerated terminal and agent multiplexer
- **SDKMAN** - JDK and SDK manager (installed from Homebrew, loaded lazily)

### ⚙️ **Configuration Highlights**
- **Neovim**: Kickstart-based config with custom plugins and keybindings
- **Zsh**: Optimized aliases, functions, and prompt configuration
- **Terminal**: Modern terminal setup with proper color support
- **Development**: Git configuration, SSH setup, and development aliases

## 📁 Structure

```
├── nvim/           # Neovim configuration
├── zsh/            # Zsh, Antidote plugins and Powerlevel10k
├── aliases/        # Shell aliases and helper functions
├── git/            # Git config, global ignore, commit template and hooks
├── brew/           # Brewfile (macOS) and Brewfile.linux (Linuxbrew, CLI only)
├── bat/            # bat configuration (theme)
├── ghostty/        # Ghostty terminal configuration
├── herdr/          # Herdr configuration (Linux)
├── ssh/            # SSH configuration
└── scripts/        # Utility scripts
```

## 🛠️ Installation

### Prerequisites
- macOS (Darwin)
- [Homebrew](https://brew.sh/)
- [GNU Stow](https://www.gnu.org/software/stow/)

### Step-by-Step Setup

1. **Install Homebrew** (if not already installed):
   ```bash
   /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
   ```

2. **Install GNU Stow**:
   ```bash
   brew install stow
   ```

3. **Clone this repository**:
   ```bash
   git clone https://github.com/bbotella/personal-dotfiles.git ~/personal-dotfiles
   cd ~/personal-dotfiles
   ```

4. **Install applications and dependencies**:
   ```bash
   brew bundle install --file=brew/Brewfile
   ```

5. **Deploy configurations** (choose what you need):
   ```bash
   # Deploy all configurations
   stow */
   
   # Or deploy specific configurations
   stow nvim
   stow zsh
   ```

## ⌨️ Key Features & Shortcuts

### Neovim Shortcuts
| Shortcut | Action |
|----------|--------|
| `<Space>t` | Toggle Neo-tree file explorer |
| `<Space>sf` | Find files (Telescope) |
| `<Space>sg` | Live grep (Telescope) |
| `<Space>ca` | Code actions (LSP) |
| `<Space>rn` | Rename symbol (LSP) |
| `gd` | Go to definition |
| `K` | Show hover documentation |

### Terminal
- **Enhanced aliases**: Improved `ls`, `grep`, and navigation commands

## 🧰 Scripts, Aliases & Git

### Scripts (`scripts/`)
| Alias | Script | What it does |
|-------|--------|--------------|
| `git-cleanup` | `scripts/git-cleanup` | Remove merged branches and prune remote-tracking branches |
| `git-stats` | `scripts/git-stats` | Repository statistics and summary |
| `ssh-helper` | `scripts/ssh-helper` | Manage SSH keys (`ssh-list`, `ssh-test`, `ssh-info`) |
| - | `scripts/optimize-fonts.sh` | Compare installed Nerd Font casks with the curated list in the Brewfile and clean up the extras |

### Shell aliases (`aliases/`)
- **Git**: `g`, `gs`, `gd`, `ga`, `gc`, `gp`, `gl`, `gco`, `gb`, `gf`, `gr`, `gm`, `glog`
- **Tools**: `cat` -> `bat` (`catp` for plain output without line numbers, handy for copying), `ls` -> `eza`, `vim`/`vi` -> `nvim`, `lst` (tree view)
- **Dev helpers** (`.dev-aliases.sh`): `mkcd`, `extract`, `serve`, `killport`, `backup`, `ports`, `localip`, Docker/Kubernetes/Gradle/npm shortcuts
- Machine-specific additions go in `~/.zshrc.local` (not versioned)

### Git (`git/`)
- `.gitconfig` sets sensible defaults (rebase on pull, `delta` pager, `autoSetupRemote`) and many aliases: `git st`, `git lg`, `git cm`, `git ca`, `git pu`, `git pf`, `git recent`, `git cleanup`, `git aliases`
- **Identity** is not versioned: put `user.name` and `user.email` in `~/.gitconfig.local` (`install.sh` creates it)
- `.gitconfig-work` is loaded for repositories under `~/Documents/dev/` and `~/work/`; add work-specific settings there
- `.gitmessage` is the commit template and `.gitignore_global` the global ignore list

### SSH (`ssh/`, optional)
`./install.sh ssh` links `~/.ssh/config`, which only sets GitHub and a few safe defaults and includes `~/.ssh/config.local`. Keep host aliases and usernames in that local file (see `ssh/.ssh/config.local.example`).

### Terminal
- **Ghostty** (`ghostty/`) installs its terminfo on SSH hosts automatically (`ssh-terminfo`), so remote shells render correctly
- **Herdr** (`herdr/`, Linux only) starts the Linuxbrew zsh in new panes

## 🔧 Management Commands

### Homebrew
```bash
# Install all formulas and casks
brew bundle install --file=brew/Brewfile

# Update Brewfile with currently installed packages
brew bundle dump --file=brew/Brewfile --force
```

### GNU Stow
```bash
# Deploy a configuration
stow <package-name>

# Remove a configuration
stow -D <package-name>

# Simulate deployment (dry run)
stow -n <package-name>
```

### Configuration Updates
```bash
# Pull latest changes
git pull origin main

# Re-deploy configurations after updates
stow */
```

## 🎨 Customization

Each configuration directory contains modular files that can be customized:

- **Neovim**: Edit `nvim/.config/nvim/lua/custom/` for personal customizations
- **Zsh**: Modify `zsh/.zshrc` and plugin configurations
- **Terminal**: Adjust color schemes and fonts in respective config files

## 🤝 Contributing

Feel free to fork this repository and customize it for your needs. If you have improvements or fixes, pull requests are welcome!

## 📚 Resources

- [GNU Stow Manual](https://www.gnu.org/software/stow/manual/stow.html)
- [Oh My Zsh](https://ohmyz.sh/)
- [Antidote Plugin Manager](https://getantidote.github.io)
- [Powerlevel10k Theme](https://github.com/romkatv/powerlevel10k)
- [Neovim](https://neovim.io/)
- [Homebrew](https://brew.sh/)