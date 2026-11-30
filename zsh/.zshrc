# Enable Powerlevel10k instant prompt. Should stay close to the top of $HOME/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Completion system (after the instant prompt block). Rebuild the dump at most
# once a day; otherwise skip the security audit with -C for a faster startup.
autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
  compinit
  touch "${ZDOTDIR:-$HOME}/.zcompdump"
else
  compinit -C
fi

# Homebrew prefix (macOS arm64/Intel or Linuxbrew), found without spawning brew
for _dotfiles_brew_prefix in /opt/homebrew /usr/local /home/linuxbrew/.linuxbrew; do
  [[ -x $_dotfiles_brew_prefix/bin/brew ]] && break
done

# source antidote
source $_dotfiles_brew_prefix/opt/antidote/share/antidote/antidote.zsh
antidote load

export GPG_TTY=$(tty)

# Load configuration files (aliases will be loaded at the end to override plugins)

if [[ -f $HOME/.work.sh ]]; then
  source $HOME/.work.sh
fi

if [[ -f $HOME/.private.sh ]]; then
  source $HOME/.private.sh
fi

#bindkey '^[b' backward-word
#bindkey '^[f' forward-word
#bindkey '^A' beginning-of-line
#bindkey '^E' end-of-line
#autoload -U select-word-style
#select-word-style bash 
#bindkey -e

# To customize prompt, run `p10k configure` or edit $HOME/.p10k.zsh.
[[ ! -f $HOME/.p10k.zsh ]] || source $HOME/.p10k.zsh

# Using zoxide instead of cd
# https://github.com/ajeetdsouza/zoxide
eval "$(zoxide init zsh --cmd cd)"


# fzf -- fuzy finder

eval "$(fzf --zsh)"

# Alt+J also opens the directory picker (same as Alt+C, which macOS Option can
# swallow: Option+C types a special character). On macOS, Ghostty sends ESC j for
# Option+J (see ghostty/).
bindkey '^[j' fzf-cd-widget

# -- Use fd instead of fzf --

export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git"
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_C_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git"

# Use fd (https://github.com/sharkdp/fd) for listing path candidates.
# - The first argument to the function ($1) is the base path to start traversal
# - See the source code (completion.{bash,zsh}) for the details.
_fzf_compgen_path() {
  fd --hidden --exclude .git . "$1"
}

# Use fd to generate the list for directory completion
_fzf_compgen_dir() {
  fd --type=d --hidden --exclude .git . "$1"
}

export FZF_CTRL_T_OPTS="--preview 'bat -n --color=always --line-range :500 {}'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always {} | head -200'"

# Advanced customization of fzf options via _fzf_comprun function
# - The first argument to the function is the name of the command.
# - You should make sure to pass the rest of the arguments to fzf.
_fzf_comprun() {
  local command=$1
  shift

  case "$command" in
    cd)           fzf --preview 'eza --tree --color=always {} | head -200' "$@" ;;
    export|unset) fzf --preview "eval 'echo $'{}"         "$@" ;;
    ssh)          fzf --preview 'dig {}'                   "$@" ;;
    *)            fzf --preview "bat -n --color=always --line-range :500 {}" "$@" ;;
  esac
}

## Support .envrc files: https://direnv.net/docs/hook.html
eval "$(direnv hook zsh)"

## Carapace - multi-shell completion generator
# https://carapace.sh
export CARAPACE_BRIDGES='zsh,fish,bash,inshellisense' # enable cross-shell completions
zstyle ':completion:*' format $'\e[2;37mCompleting %d\e[m'
source <(carapace _carapace)

# Disable carapace for specific commands
compdef -d ls
compdef -d eza

## fzf-tab configuration for interactive completions
# https://github.com/Aloxaf/fzf-tab
zstyle ':fzf-tab:*' fzf-command fzf
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:*' prefix ''  # Remove prefix dot/indicator
zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza --tree --color=always $realpath | head -200'
zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza --tree --color=always $realpath | head -200'

# SDKMAN (Homebrew install), loaded lazily: the default candidates and JAVA_HOME
# are set right away; the full init only runs the first time `sdk` is called.
export SDKMAN_DIR="$_dotfiles_brew_prefix/opt/sdkman-cli/libexec"
for _sdk_bin in "$SDKMAN_DIR"/candidates/*/current/bin(N); do
  path=("$_sdk_bin" $path)
done
unset _sdk_bin _dotfiles_brew_prefix
[[ -d $SDKMAN_DIR/candidates/java/current ]] && export JAVA_HOME="$SDKMAN_DIR/candidates/java/current"
sdk() {
  unfunction sdk
  source "$SDKMAN_DIR/bin/sdkman-init.sh"
  sdk "$@"
}

# Load aliases at the very end to ensure they override any plugin aliases
if [[ -f $HOME/.aliases.sh ]]; then
  source $HOME/.aliases.sh
fi
source <(acc --zsh-completions 2>/dev/null)

# Use Podman as a Docker replacement, only on machines that have it
if (( $+commands[podman] )); then
  alias docker=podman
  alias docker-compose=podman-compose
  # Point Docker-compatible tools (Testcontainers, IDEs, ...) at the Podman socket
  _podman_sock=$(podman machine inspect --format '{{.ConnectionInfo.PodmanSocket.Path}}' 2>/dev/null)
  [[ -n $_podman_sock ]] && export DOCKER_HOST="unix://$_podman_sock"
  unset _podman_sock
fi

# Machine-specific settings and lines appended by installers (LM Studio,
# opencode, ...) live in ~/.zshrc.local, which is not versioned.
[[ -f $HOME/.zshrc.local ]] && source $HOME/.zshrc.local
