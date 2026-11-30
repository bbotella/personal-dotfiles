# Improved Installation Process

## 🚀 Quick Start

Run this single command to set up everything:

```bash
curl -fsSL https://raw.githubusercontent.com/bbotella/personal-dotfiles/main/bootstrap.sh | bash
```

Or clone and run locally:

```bash
git clone https://github.com/bbotella/personal-dotfiles.git ~/personal-dotfiles
cd ~/personal-dotfiles
./bootstrap.sh
./install.sh
```

Both scripts work on **macOS** and on **Debian/Ubuntu Linux**. On Linux, Homebrew
is installed as Linuxbrew and `brew/Brewfile.linux` (a CLI-only subset) is used
instead of `brew/Brewfile`.

`install.sh` options:

```bash
./install.sh                 # install packages and link zsh, aliases, nvim, git (+ ghostty on macOS)
./install.sh --no-packages   # only link, skip brew bundle
./install.sh zsh nvim ssh    # link only the named stow packages (ssh is opt-in)
```

## 📋 Installation Scripts

### `bootstrap.sh` - Initial System Setup
- ✅ Installs Xcode Command Line Tools
- ✅ Installs/updates Homebrew
- ✅ Clones dotfiles repository
- ✅ Installs essential tools (stow, antidote)
- ✅ Sets up zsh as default shell
- ✅ Creates necessary directories

### `install.sh` - Dotfiles Configuration
- ✅ Backs up existing configurations
- ✅ Installs Homebrew packages from the Brewfile for your OS
- ✅ Creates `~/.gitconfig.local` (git identity, not versioned)
- ✅ Symlinks the dotfile packages with stow
- ✅ Restores Neovim plugins from `lazy-lock.json`
- ✅ Provides detailed logging
- ✅ Handles errors gracefully

## 🔄 What Gets Installed

### Essential Tools
- **GNU Stow** - Symlink farm manager
- **Antidote** - Fast zsh plugin manager
- **Homebrew** - Package manager for macOS

### Development Tools
- **Git**, **Neovim**
- **Ripgrep**, **fd**, **bat**, **eza** (modern CLI tools)
- **fzf** (fuzzy finder), **zoxide** (smart cd)
- **lazygit**, **lazydocker** (TUI applications)

### Applications
- **Alfred**, **Ghostty** (with **Herdr**)
- **JetBrains Toolbox**, **Sublime Text**, **Zed**
- **Docker**, **Postman** (development)
- **VLC**, **Discord**, **Telegram** (media/communication)

## 🛡️ Safety Features

- **Automatic Backup**: Existing configs backed up to `~/.dotfiles-backup-TIMESTAMP`
- **Dependency Checks**: Verifies required tools before proceeding
- **Error Handling**: Graceful failure with informative messages
- **Detailed Logging**: Full logs saved to `~/.dotfiles-install.log`

## 📁 Directory Structure

After installation, your `~/personal-dotfiles` will contain:

```
personal-dotfiles/
├── bootstrap.sh          # Initial system setup
├── install.sh            # Dotfiles installation
├── brew/Brewfile         # Homebrew packages
├── zsh/                  # Zsh configuration
├── aliases/              # Shell aliases
└── [other configs...]    # Additional tool configurations
```

## 🔧 Customization

1. **Fork this repository** to your GitHub account
2. **Update URLs** in bootstrap.sh (line for cloning repository)
3. **Modify Brewfile** to add/remove packages
4. **Customize configurations** in respective directories

## 📝 Post-Installation

After running the scripts:

1. **Restart terminal** or run `source ~/.zshrc`
2. **Configure Powerlevel10k**: Run `p10k configure`
3. **Set up Git**: Configure your name and email
4. **Review backups**: Check `~/.dotfiles-backup-*` if needed

## 🆘 Troubleshooting

- **Check logs**: `tail -f ~/.dotfiles-install.log`
- **Manual backup restore**: Copy from `~/.dotfiles-backup-*`
- **Reinstall package**: `cd ~/personal-dotfiles && stow -R package-name`
- **Clean install**: Remove `~/personal-dotfiles` and start over