# Được quản lý bởi iterm2-zsh-setup — được source từ ~/.zshrc
# Sửa file này trong repo rồi chạy lại install.sh để cập nhật.

# ---- Homebrew ----
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi
BREW_PREFIX="${HOMEBREW_PREFIX:-/opt/homebrew}"

# ---- Lịch sử ----
HISTFILE=~/.zsh_history
HISTSIZE=100000
SAVEHIST=100000
setopt SHARE_HISTORY HIST_IGNORE_ALL_DUPS HIST_IGNORE_SPACE HIST_REDUCE_BLANKS EXTENDED_HISTORY

# ---- Tiện ích shell ----
setopt AUTO_CD AUTO_PUSHD PUSHD_IGNORE_DUPS INTERACTIVE_COMMENTS
bindkey -e

# ↑/↓ tìm lịch sử theo phần đã gõ (gõ "git" rồi ↑ → chỉ hiện lệnh bắt đầu bằng git)
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search     # ↑ (chế độ thường)
bindkey '^[OA' up-line-or-beginning-search     # ↑ (chế độ application)
bindkey '^[[B' down-line-or-beginning-search   # ↓
bindkey '^[OB' down-line-or-beginning-search

# ---- Completion ----
fpath=("$BREW_PREFIX/share/zsh-completions" $fpath)
autoload -Uz compinit
# Kiểm tra đầy đủ (nhận completion mới từ brew) tối đa 1 lần/ngày; các lần khác dùng cache cho nhanh
() {
  setopt local_options extended_glob
  local dump="${ZDOTDIR:-$HOME}/.zcompdump"
  if [[ ! -e $dump || -n $dump(#qN.mh+24) ]]; then
    compinit && touch "$dump"
  else
    compinit -C
  fi
}
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}'   # không phân biệt hoa/thường
zstyle ':completion:*' menu select

# ---- Plugin ----
[[ -r "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] &&
  source "$BREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"

# ---- Công cụ ----
command -v fzf    >/dev/null && source <(fzf --zsh)
command -v zoxide >/dev/null && eval "$(zoxide init zsh)"
command -v starship >/dev/null && eval "$(starship init zsh)"

# ---- Alias ----
if command -v eza >/dev/null; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -lah --icons --git --group-directories-first'
  alias lt='eza --tree --level=2 --icons'
fi
# bat: dùng trực tiếp `bat file` để xem có màu (không alias đè lên cat để giữ nguyên cờ -v, -e, -t của cat)
alias ..='cd ..'
alias ...='cd ../..'
alias reload='exec zsh'

# ---- iTerm2 Shell Integration ----
[[ -r ~/.iterm2_shell_integration.zsh ]] && source ~/.iterm2_shell_integration.zsh

# ---- Syntax highlighting (phải load cuối cùng) ----
[[ -r "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] &&
  source "$BREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"

# ---- Tùy chỉnh riêng của máy (không bị ghi đè) ----
[[ -r ~/.zshrc.local ]] && source ~/.zshrc.local
