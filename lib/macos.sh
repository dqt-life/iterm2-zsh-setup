#!/usr/bin/env bash
# Cài đặt macOS phổ biến cho lập trình viên.
# Dùng: lib/macos.sh <thư-mục-backup>
#   Giá trị cũ được ghi vào <thư-mục-backup>/restore-macos.sh để hoàn tác.
# Biến test: MACOS_TEST_DOMAIN=<domain> ghi mọi thứ vào 1 domain tạm, không restart app.

set -euo pipefail

BACKUP_DIR="${1:?thiếu thư mục backup}"
TEST_DOMAIN="${MACOS_TEST_DOMAIN:-}"
RESTORE="$BACKUP_DIR/restore-macos.sh"
SCREENSHOT_DIR="${SCREENSHOT_DIR:-$HOME/Screenshots}"

c_green=$'\033[1;32m'; c_yellow=$'\033[1;33m'; c_off=$'\033[0m'
ok()   { printf '  %s✓%s %s\n' "$c_green" "$c_off" "$*"; }
warn() { printf '  %s!%s %s\n' "$c_yellow" "$c_off" "$*"; }

mkdir -p "$BACKUP_DIR"
if [[ ! -f "$RESTORE" ]]; then
  printf '#!/usr/bin/env bash\n# Hoàn tác cài đặt macOS của iterm2-zsh-setup (giá trị TRƯỚC khi chạy)\n' > "$RESTORE"
  chmod +x "$RESTORE"
fi

# set <domain> <key> <type> <value>   — ghi lại giá trị cũ rồi mới ghi mới
set_default() {
  local domain="$1" key="$2" type="$3" value="$4"
  [[ -n "$TEST_DOMAIN" ]] && domain="$TEST_DOMAIN"
  local old oldtype
  if old="$(defaults read "$domain" "$key" 2>/dev/null)"; then
    oldtype="$(defaults read-type "$domain" "$key" 2>/dev/null | awk '{print $NF}')"
    case "$oldtype" in
      boolean) oldtype=bool ;; integer) oldtype=int ;; float|string) ;;
      *) oldtype="" ;;
    esac
    if [[ -n "$oldtype" ]]; then
      printf 'defaults write %q %q -%s %q\n' "$domain" "$key" "$oldtype" "$old" >> "$RESTORE"
    fi
  else
    printf 'defaults delete %q %q 2>/dev/null || true\n' "$domain" "$key" >> "$RESTORE"
  fi
  defaults write "$domain" "$key" "-$type" "$value"
}

G=NSGlobalDomain

# ---- Bàn phím ---------------------------------------------------------------
# Lặp phím nhanh: 2 = 30ms, 15 = chờ 225ms (mức nhanh nhất trên thanh trượt System Settings)
set_default $G KeyRepeat        int 2
set_default $G InitialKeyRepeat int 15
ok "Lặp phím nhanh (có hiệu lực sau khi logout/login)"

# ---- Gõ văn bản: tắt các thứ làm hỏng code/lệnh khi copy-paste ---------------
set_default $G NSAutomaticSpellingCorrectionEnabled bool false
set_default $G NSAutomaticQuoteSubstitutionEnabled  bool false
set_default $G NSAutomaticDashSubstitutionEnabled   bool false
set_default $G NSAutomaticPeriodSubstitutionEnabled bool false
ok "Tắt tự sửa chính tả, smart quotes “ ”, smart dashes —, tự thêm dấu chấm khi gõ 2 dấu cách"

# ---- Finder -----------------------------------------------------------------
set_default com.apple.finder AppleShowAllFiles bool true
set_default com.apple.finder ShowPathbar       bool true
set_default com.apple.finder ShowStatusBar     bool true
set_default $G AppleShowAllExtensions          bool true
ok "Finder: hiện file ẩn, path bar, status bar, luôn hiện đuôi file (⌘⇧. để bật/tắt file ẩn)"

# ---- Chụp màn hình ----------------------------------------------------------
[[ -z "$TEST_DOMAIN" ]] && mkdir -p "$SCREENSHOT_DIR"
set_default com.apple.screencapture location       string "$SCREENSHOT_DIR"
set_default com.apple.screencapture disable-shadow bool   true
ok "Chụp màn hình lưu vào ${SCREENSHOT_DIR/#$HOME/~}, bỏ bóng đổ khi chụp cửa sổ"

# ---- Áp dụng ----------------------------------------------------------------
if [[ -z "$TEST_DOMAIN" ]]; then
  killall Finder 2>/dev/null || true
  killall SystemUIServer 2>/dev/null || true
fi
printf 'killall Finder SystemUIServer 2>/dev/null || true\necho "Đã hoàn tác. Logout/login để áp dụng hết."\n' >> "$RESTORE"
ok "Hoàn tác bằng: ${RESTORE/#$HOME/~}"
