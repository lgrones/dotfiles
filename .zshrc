autoload -Uz promptinit
promptinit

bindkey "^[[3~" delete-char

# history
HISTFILE=$HOME/.zsh_history
HISTSIZE=1000
SAVEHIST=1000
setopt appendhistory

# yay aliases
[ -s "$HOME/.config/yay/yay-aliases.zsh" ] && source "$HOME/.config/yay/yay-aliases.zsh"

# NVM
[ -s "$NVM_DIR/nvm.sh" ] && source "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && source "$NVM_DIR/bash_completion"

# zoxide
if command -v zoxide &>/dev/null; then
    eval "$(zoxide init zsh --cmd cd)"
fi

# bare config repo alias
alias dot='/usr/bin/git --git-dir="$HOME/.dotfiles/" --work-tree="$HOME"'

# customization
[ -s "/usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ] && source "/usr/share/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
[ -s "${XDG_STATE_HOME:-$HOME/.local/state}/caelestia/theme/zsh-syntax-highlighting.zsh" ] && source "${XDG_STATE_HOME:-$HOME/.local/state}/caelestia/theme/zsh-syntax-highlighting.zsh"

if command -v starship &>/dev/null; then
	eval "$(starship init zsh)"
fi

# kitty: flag windows running Claude Code so kitty.conf can pass Ctrl+V
# through to it (image paste) instead of pasting clipboard text itself
if [[ -n "$KITTY_WINDOW_ID" ]]; then
	_kitty_claude_var() {
		printf '\e]1337;SetUserVar=in_claude=%s\a' "$(printf %s "$1" | base64)"
	}

	_kitty_claude_preexec() {
		[[ "$1" == claude || "$1" == claude\ * ]] && _kitty_claude_var 1
	}

	_kitty_claude_precmd() {
		_kitty_claude_var ""
	}

	autoload -Uz add-zsh-hook
	add-zsh-hook preexec _kitty_claude_preexec
	add-zsh-hook precmd _kitty_claude_precmd
fi
