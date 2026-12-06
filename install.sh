#!/usr/bin/env bash
# =============================================================================
#  iterm2-zsh-setup — cài & cấu hình iTerm2 tối ưu trong 1 lệnh
#
#  Dùng:  ./install.sh [tùy chọn]
#    --skip-brew     Không cài gói Homebrew (chỉ áp cấu hình)
#    --skip-zsh      Không đụng tới ~/.zshrc
#    --skip-iterm    Không đổi cài đặt iTerm2
#    --skip-keys     Không áp phím tắt macOS (config/shortcuts.conf)
#    --only-keys     Chỉ áp phím tắt macOS
#    --skip-macos    Không đổi cài đặt macOS (bàn phím, Finder, chụp màn hình)
#    --no-hotkey     Không tạo Hotkey Window (⌥Space)
#    -h, --help      Hiện trợ giúp
#
#  Chạy lại bao nhiêu lần cũng được (idempotent). File cũ được backup vào
#  ~/.setup-iterm2-backup/<thời gian>/
# =============================================================================

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_HOME="$HOME/.config/setup-iterm2"
BACKUP_DIR="$HOME/.setup-iterm2-backup/$(date +%Y%m%d-%H%M%S)"
PROFILE_GUID="5E7A1B2C-0D3F-4C8E-9A61-7E3A2B5C9D10"
HOTKEY_GUID="5E7A1B2C-0D3F-4C8E-9A61-7E3A2B5C9D11"
DYN_DIR="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
ITERM_DOMAIN="${ITERM_DOMAIN:-com.googlecode.iterm2}"
MARK_BEGIN="# >>> setup-iterm2 >>>"
MARK_END="# <<< setup-iterm2 <<<"

SKIP_BREW=0; SKIP_ZSH=0; SKIP_ITERM=0; SKIP_KEYS=0; SKIP_MACOS=0
for arg in "$@"; do
  case "$arg" in
    --skip-brew)  SKIP_BREW=1 ;;
    --skip-zsh)   SKIP_ZSH=1 ;;
    --skip-iterm) SKIP_ITERM=1 ;;
    --skip-keys)  SKIP_KEYS=1 ;;
    --skip-macos) SKIP_MACOS=1 ;;
    --no-hotkey)  export ITERM_HOTKEY=0 ;;
    --only-keys)  SKIP_BREW=1; SKIP_ZSH=1; SKIP_ITERM=1; SKIP_MACOS=1; SKIP_KEYS=0 ;;
    -h|--help)    sed -n '3,16p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Tùy chọn không hợp lệ: $arg" >&2; exit 1 ;;
  esac
done

# ---- tiện ích in ấn ----------------------------------------------------------
c_blue=$'\033[1;34m'; c_green=$'\033[1;32m'; c_yellow=$'\033[1;33m'; c_red=$'\033[1;31m'; c_off=$'\033[0m'
step() { printf '\n%s==>%s %s\n' "$c_blue" "$c_off" "$*"; }
ok()   { printf '  %s✓%s %s\n' "$c_green" "$c_off" "$*"; }
warn() { printf '  %s!%s %s\n' "$c_yellow" "$c_off" "$*"; }
die()  { printf '%s✗ %s%s\n' "$c_red" "$*" "$c_off" >&2; exit 1; }

backup() {  # backup file nếu tồn tại
  local f="$1"
  [[ -e "$f" || -L "$f" ]] || return 0
  mkdir -p "$BACKUP_DIR"
  cp -a "$f" "$BACKUP_DIR/" && ok "Backup $(basename "$f") → $BACKUP_DIR"
}

[[ "$(uname)" == "Darwin" ]] || die "Script này chỉ dành cho macOS."

json_ok() {  # kiểm tra JSON bằng JavaScript có sẵn của macOS (không cần python)
  osascript -l JavaScript -e 'function run(a){JSON.parse($.NSString.stringWithContentsOfFileEncodingError(a[0],4,null).js);return "ok"}' "$1" >/dev/null 2>&1
}

# ---- 1. Homebrew + gói (installer của Homebrew tự cài Xcode CLT nếu thiếu) ---
if [[ $SKIP_BREW -eq 0 ]]; then
  step "Homebrew"
  if ! command -v brew >/dev/null 2>&1; then
    for p in /opt/homebrew/bin/brew /usr/local/bin/brew; do
      [[ -x "$p" ]] && eval "$("$p" shellenv)" && break
    done
  fi
  if ! command -v brew >/dev/null 2>&1; then
    # Installer Homebrew cần hỏi mật khẩu sudo → bắt buộc có terminal thật
    if ! [[ -t 0 ]] && ! (exec </dev/tty) 2>/dev/null; then
      die "Cần nhập mật khẩu để cài Homebrew nhưng không có terminal. Hãy chạy lệnh này trong Terminal.app hoặc iTerm2."
    fi
    warn "Chưa có Homebrew — đang cài (sẽ hỏi mật khẩu sudo)"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/tty
    for p in /opt/homebrew/bin/brew /usr/local/bin/brew; do
      [[ -x "$p" ]] && eval "$("$p" shellenv)" && break
    done
  fi
  command -v brew >/dev/null 2>&1 || die "Không tìm thấy brew sau khi cài."
  ok "brew $(brew --version | head -1 | awk '{print $2}')"

  step "Cài gói từ Brewfile (iTerm2, font, starship, plugin, CLI tools)"
  brew bundle --file="$ROOT/Brewfile"
  ok "Xong"
else
  warn "Bỏ qua Homebrew (--skip-brew)"
fi

# ---- 2. Cấu hình shell ------------------------------------------------------
if [[ $SKIP_ZSH -eq 0 ]]; then
  step "Cấu hình zsh"
  mkdir -p "$CONFIG_HOME" "$HOME/.config"

  cp "$ROOT/config/zshrc.zsh" "$CONFIG_HOME/zshrc.zsh"
  ok "Cài $CONFIG_HOME/zshrc.zsh"

  if [[ -f "$HOME/.config/starship.toml" ]] && ! cmp -s "$ROOT/config/starship.toml" "$HOME/.config/starship.toml"; then
    backup "$HOME/.config/starship.toml"
  fi
  cp "$ROOT/config/starship.toml" "$HOME/.config/starship.toml"
  ok "Cài ~/.config/starship.toml"

  # Chèn (hoặc cập nhật) khối được quản lý trong ~/.zshrc — không xóa nội dung khác
  touch "$HOME/.zshrc"
  if ! grep -qF "$MARK_BEGIN" "$HOME/.zshrc"; then
    backup "$HOME/.zshrc"
    {
      printf '\n%s\n' "$MARK_BEGIN"
      printf '[[ -r "%s/zshrc.zsh" ]] && source "%s/zshrc.zsh"\n' "$CONFIG_HOME" "$CONFIG_HOME"
      printf '%s\n' "$MARK_END"
    } >> "$HOME/.zshrc"
    ok "Đã thêm khối source vào ~/.zshrc"
  else
    ok "~/.zshrc đã có khối setup-iterm2"
  fi

  step "iTerm2 Shell Integration"
  if curl -fsSL https://iterm2.com/shell_integration/zsh -o "$HOME/.iterm2_shell_integration.zsh.tmp"; then
    mv "$HOME/.iterm2_shell_integration.zsh.tmp" "$HOME/.iterm2_shell_integration.zsh"
    ok "Đã tải ~/.iterm2_shell_integration.zsh"
  else
    rm -f "$HOME/.iterm2_shell_integration.zsh.tmp"
    warn "Không tải được (mất mạng?) — bỏ qua"
  fi
else
  warn "Bỏ qua zsh (--skip-zsh)"
fi

# ---- 3. Cấu hình iTerm2 -----------------------------------------------------
if [[ $SKIP_ITERM -eq 0 ]]; then
  step "Cấu hình iTerm2"

  # Dynamic Profile: iTerm2 tự load file JSON này, kể cả khi đang chạy
  mkdir -p "$DYN_DIR"
  bash "$ROOT/lib/iterm-profile.sh" "$PROFILE_GUID" "$HOTKEY_GUID" > "$DYN_DIR/setup-iterm2.json.tmp"
  if json_ok "$DYN_DIR/setup-iterm2.json.tmp"; then
    mv "$DYN_DIR/setup-iterm2.json.tmp" "$DYN_DIR/setup-iterm2.json"
    ok "Profile 'Optimized' (font Nerd Font, Catppuccin Mocha, phím tắt macOS, scrollback vô hạn)"
    [[ "${ITERM_HOTKEY:-1}" != 0 ]] && ok "Profile 'Hotkey Window': bấm ⌥Space ở bất kỳ đâu để thả terminal xuống"
  else
    rm -f "$DYN_DIR/setup-iterm2.json.tmp"
    die "JSON profile không hợp lệ"
  fi

  # Nếu iTerm2 đang chạy, nó sẽ ghi đè 'defaults' khi thoát → cảnh báo
  ITERM_RUNNING=0
  pgrep -xq iTerm2 && ITERM_RUNNING=1

  w() { defaults write "$ITERM_DOMAIN" "$@"; }
  w "Default Bookmark Guid"         -string "$PROFILE_GUID"  # profile mặc định
  w PromptOnQuit                    -bool false              # không hỏi khi Quit
  w OnlyWhenMoreTabs                -bool false
  w TabStyleWithAutomaticOption     -int 5                   # theme Minimal
  w HideTab                         -bool false              # luôn hiện tab bar
  w ShowFullScreenTabBar            -bool true
  w DimInactiveSplitPanes           -bool true               # làm mờ pane không active
  w SplitPaneDimmingAmount          -float 0.25
  w CopySelection                   -bool true               # bôi đen là copy
  w AllowClipboardAccess            -bool true               # cho phép OSC 52 (copy từ tmux/ssh)
  w SUEnableAutomaticChecks         -bool true               # tự kiểm tra update
  w NoSyncTipsDisabled              -bool true               # tắt "Tip of the day"
  w StretchTabsToFillBar            -bool true
  w UseBorder                       -bool false
  w UseLionStyleFullscreen          -bool false              # full screen tức thì, không animation
  ok "Đã áp cài đặt chung"

  if [[ $ITERM_RUNNING -eq 1 ]]; then
    warn "iTerm2 đang chạy: hãy Quit (⌘Q) rồi mở lại để áp dụng hết cài đặt."
    warn "Nếu bạn đang chạy script TRONG iTerm2, có thể chạy lại phần này từ Terminal.app: ./install.sh --skip-brew --skip-zsh"
  fi
else
  warn "Bỏ qua iTerm2 (--skip-iterm)"
fi

# ---- 4. Cài đặt macOS -------------------------------------------------------
if [[ $SKIP_MACOS -eq 0 ]]; then
  step "Cài đặt macOS (bàn phím, gõ văn bản, Finder, chụp màn hình)"
  bash "$ROOT/lib/macos.sh" "$BACKUP_DIR"
else
  warn "Bỏ qua cài đặt macOS (--skip-macos)"
fi

# ---- 5. Phím tắt macOS ------------------------------------------------------
if [[ $SKIP_KEYS -eq 0 ]]; then
  step "Phím tắt macOS (config/shortcuts.conf)"
  bash "$ROOT/lib/shortcuts.sh" "$ROOT/config/shortcuts.conf"
else
  warn "Bỏ qua phím tắt (--skip-keys)"
fi

# ---- Xong -------------------------------------------------------------------
step "Hoàn tất 🎉"
cat <<EOF
  • Mở iTerm2 → profile 'Optimized' đã là mặc định.
  • Mở tab mới hoặc chạy:  exec zsh
  • Tùy chỉnh riêng cho máy này: ~/.zshrc.local (không bị ghi đè)
  • Gỡ: $ROOT/uninstall.sh
EOF
[[ -d "$BACKUP_DIR" ]] && echo "  • File cũ đã backup tại: $BACKUP_DIR"
exit 0
