#!/usr/bin/env bash
# Áp phím tắt macOS từ config/shortcuts.conf
# Dùng: lib/shortcuts.sh [file.conf]
# Biến test: SC_DOMAIN_OVERRIDE=<domain> ghi mọi thứ vào 1 domain tạm, không áp lên hệ thống.

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF="${1:-$ROOT/config/shortcuts.conf}"
OVERRIDE="${SC_DOMAIN_OVERRIDE:-}"

c_green=$'\033[1;32m'; c_yellow=$'\033[1;33m'; c_off=$'\033[0m'
ok()   { printf '  %s✓%s %s\n' "$c_green" "$c_off" "$*"; }
warn() { printf '  %s!%s %s\n' "$c_yellow" "$c_off" "$*"; }
trim() { local s="$1"; s="${s#"${s%%[![:space:]]*}"}"; s="${s%"${s##*[![:space:]]}"}"; printf '%s' "$s"; }
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }

[[ -f "$CONF" ]] || { warn "Không thấy $CONF — bỏ qua"; exit 0; }

# ---------------------------------------------------------------------------
# App name -> bundle id
# ---------------------------------------------------------------------------
bundle_id() {
  local name="$1" l; l="$(lower "$name")"
  case "$l" in
    global|all|"*") echo "-g"; return ;;
    iterm|iterm2)   echo "com.googlecode.iterm2"; return ;;
    finder)         echo "com.apple.finder"; return ;;
    safari)         echo "com.apple.Safari"; return ;;
    terminal)       echo "com.apple.Terminal"; return ;;
  esac
  local id
  if id="$(osascript -e "id of app \"$name\"" 2>/dev/null)" && [[ -n "$id" ]]; then
    echo "$id"
  elif [[ "$name" == *.* ]]; then
    echo "$name"   # đã là bundle id
  else
    return 1
  fi
}

# ---------------------------------------------------------------------------
# Phím -> chuỗi NSUserKeyEquivalents  (vd cmd+opt+left -> @~\U2190)
# ---------------------------------------------------------------------------
app_key() {
  local spec; spec="$(lower "$1")"
  local mods="" key="" part
  local IFS='+'
  for part in $spec; do
    case "$part" in
      cmd|command)        mods+="@" ;;
      opt|option|alt)     mods+="~" ;;
      ctrl|control)       mods+="^" ;;
      shift)              mods+='$' ;;
      *)                  key="$part" ;;
    esac
  done
  case "$key" in
    left)   key='\U2190' ;;  right) key='\U2192' ;;
    up)     key='\U2191' ;;  down)  key='\U2193' ;;
    space)  key=' ' ;;       tab)   key='\U21e5' ;;
    return|enter) key='\U21a9' ;;
    esc|escape)   key='\U238b' ;;
    delete|backspace) key='\U232b' ;;
    f[1-9]|f1[0-2]) key="$(printf '\\U%04X' $((0xF703 + ${key#f})))" ;;
    ?) ;;  # 1 ký tự
    *) return 1 ;;
  esac
  printf '%s%s' "$mods" "$key"
}

# ---------------------------------------------------------------------------
# Phím -> tham số symbolichotkeys: (ascii, keycode, modifier-mask)
# ---------------------------------------------------------------------------
keycode_of() {
  case "$1" in
    a) echo 0;; s) echo 1;; d) echo 2;; f) echo 3;; h) echo 4;; g) echo 5;; z) echo 6;; x) echo 7;;
    c) echo 8;; v) echo 9;; b) echo 11;; q) echo 12;; w) echo 13;; e) echo 14;; r) echo 15;; y) echo 16;;
    t) echo 17;; 1) echo 18;; 2) echo 19;; 3) echo 20;; 4) echo 21;; 6) echo 22;; 5) echo 23;; =) echo 24;;
    9) echo 25;; 7) echo 26;; -) echo 27;; 8) echo 28;; 0) echo 29;; "]") echo 30;; o) echo 31;; u) echo 32;;
    "[") echo 33;; i) echo 34;; p) echo 35;; l) echo 37;; j) echo 38;; "'") echo 39;; k) echo 40;; ";") echo 41;;
    "\\") echo 42;; ,) echo 43;; /) echo 44;; n) echo 45;; m) echo 46;; .) echo 47;; '`') echo 50;;
    tab) echo 48;; space) echo 49;; delete|backspace) echo 51;; esc|escape) echo 53;; return|enter) echo 36;;
    left) echo 123;; right) echo 124;; down) echo 125;; up) echo 126;;
    f1) echo 122;; f2) echo 120;; f3) echo 99;; f4) echo 118;; f5) echo 96;; f6) echo 97;;
    f7) echo 98;; f8) echo 100;; f9) echo 101;; f10) echo 109;; f11) echo 103;; f12) echo 111;;
    *) return 1;;
  esac
}

sys_params() {
  local spec; spec="$(lower "$1")"
  local mask=0 key="" part
  local IFS='+'
  for part in $spec; do
    case "$part" in
      shift)          mask=$((mask | 0x20000)) ;;
      ctrl|control)   mask=$((mask | 0x40000)) ;;
      opt|option|alt) mask=$((mask | 0x80000)) ;;
      cmd|command)    mask=$((mask | 0x100000)) ;;
      *)              key="$part" ;;
    esac
  done
  local code ascii
  code="$(keycode_of "$key")" || return 1
  case "$key" in
    left|right|up|down|f[0-9]|f1[0-2]) ascii=65535; mask=$((mask | 0x800000)) ;;  # phím fn/mũi tên
    space)  ascii=32 ;;
    tab)    ascii=9 ;;
    return|enter) ascii=13 ;;
    esc|escape)   ascii=27 ;;
    delete|backspace) ascii=8 ;;
    *)      ascii=$(printf '%d' "'$key") ;;
  esac
  printf '%s %s %s' "$ascii" "$code" "$mask"
}

sys_id() {
  case "$1" in
    mission-control) echo 32;; app-windows) echo 33;; show-desktop) echo 36;;
    space-left) echo 79;; space-right) echo 81;;
    desktop-[1-9]) echo $((117 + ${1#desktop-}));;
    spotlight) echo 64;; finder-search) echo 65;;
    input-prev) echo 60;; input-next) echo 61;;
    screenshot-screen) echo 28;; screenshot-screen-clip) echo 29;;
    screenshot-area) echo 30;; screenshot-area-clip) echo 31;; screenshot-toolbar) echo 184;;
    dock-toggle) echo 52;; focus-menubar) echo 7;; focus-dock) echo 8;; focus-next-window) echo 27;;
    *) return 1;;
  esac
}

# Ghi 1 phím tắt hệ thống. Dùng XML để giữ đúng kiểu (bool/integer) như macOS —
# cú pháp "{ enabled = 1; ... }" sẽ lưu thành chuỗi và macOS bỏ qua.
hotkey_write() {  # <domain> <id> <true|false> <ascii> <keycode> <mask>
  defaults write "$1" AppleSymbolicHotKeys -dict-add "$2" \
    "<dict><key>enabled</key><$3/><key>value</key><dict><key>parameters</key><array><integer>$4</integer><integer>$5</integer><integer>$6</integer></array><key>type</key><string>standard</string></dict></dict>"
}

# ---------------------------------------------------------------------------
n_app=0; n_sys=0; n_err=0; touched_apps=""

while IFS='|' read -r kind f1 f2 f3 || [[ -n "$kind" ]]; do
  kind="$(trim "$kind")"
  [[ -z "$kind" || "$kind" == \#* ]] && continue
  f1="$(trim "$f1")"; f2="$(trim "${f2:-}")"; f3="$(trim "${f3:-}")"

  case "$kind" in
    app)
      if ! dom="$(bundle_id "$f1")"; then warn "Không tìm thấy app '$f1' — bỏ qua"; n_err=$((n_err+1)); continue; fi
      if ! keystr="$(app_key "$f3")"; then warn "Phím không hợp lệ '$f3' — bỏ qua"; n_err=$((n_err+1)); continue; fi
      title="$f2"
      if [[ "$title" == *" > "* ]]; then   # Menu > Item  ->  \033Menu\033Item
        title='\033'"${title// > /\\033}"
      fi
      target="${OVERRIDE:-$dom}"
      if [[ "$target" == "-g" ]]; then
        defaults write -g NSUserKeyEquivalents -dict-add "$title" "$keystr"
      else
        defaults write "$target" NSUserKeyEquivalents -dict-add "$title" "$keystr"
        # để System Settings hiển thị app trong danh sách App Shortcuts (best-effort)
        if [[ -z "$OVERRIDE" ]] && ! defaults read com.apple.universalaccess com.apple.custommenu.apps 2>/dev/null | grep -qF "\"$dom\""; then
          defaults write com.apple.universalaccess com.apple.custommenu.apps -array-add "$dom" 2>/dev/null || true
        fi
      fi
      ok "[$f1] $f2  →  $f3"
      n_app=$((n_app+1)); [[ " $touched_apps " == *" $f1 "* ]] || touched_apps+=" $f1"
      ;;
    system)
      if ! id="$(sys_id "$(lower "$f1")")"; then warn "Hành động không hỗ trợ '$f1' — bỏ qua"; n_err=$((n_err+1)); continue; fi
      target="${OVERRIDE:-com.apple.symbolichotkeys}"
      case "$(lower "$f2")" in
        off)
          hotkey_write "$target" "$id" false 65535 65535 0
          ;;
        *)
          if ! params="$(sys_params "$f2")"; then warn "Phím không hợp lệ '$f2' — bỏ qua"; n_err=$((n_err+1)); continue; fi
          # shellcheck disable=SC2086
          hotkey_write "$target" "$id" true $params
          ;;
      esac
      ok "[hệ thống] $f1  →  $f2"
      n_sys=$((n_sys+1))
      ;;
    *) warn "Dòng không hợp lệ: $kind | $f1 | $f2 | $f3"; n_err=$((n_err+1)) ;;
  esac
done < "$CONF"

if [[ $((n_app + n_sys)) -eq 0 ]]; then
  warn "shortcuts.conf chưa có phím tắt nào (mọi dòng đang bị comment)"
  exit 0
fi

if [[ -z "$OVERRIDE" && $n_sys -gt 0 ]]; then
  # Áp ngay phím tắt hệ thống mà không cần logout
  /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u 2>/dev/null || \
    warn "Phím tắt hệ thống sẽ có hiệu lực sau khi logout/login"
fi
[[ $n_app -gt 0 ]] && warn "Mở lại (⌘Q) các app:${touched_apps} để phím tắt menu có hiệu lực"
[[ $n_err -gt 0 ]] && warn "$n_err dòng bị bỏ qua — xem cảnh báo ở trên"
exit 0
