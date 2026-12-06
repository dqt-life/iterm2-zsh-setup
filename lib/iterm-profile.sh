#!/usr/bin/env bash
# Sinh file JSON Dynamic Profile cho iTerm2.
# Dùng: lib/iterm-profile.sh <guid> [hotkey-guid] > profile.json
# Có thể override bằng biến môi trường: ITERM_FONT, ITERM_FONT_SIZE, ITERM_COLS, ITERM_ROWS
#   ITERM_HOTKEY=0 để không tạo Hotkey Window

set -euo pipefail

GUID="${1:?thiếu GUID}"
HOTKEY_GUID="${2:-}"

# ---- Hotkey Window (⌥Space thả terminal từ cạnh trên màn hình) ----------------
# Tên khóa & giá trị đối chiếu từ mã nguồn iTerm2 (ITAddressBookMgr.h):
#   Window Type 2 = WINDOW_TYPE_TOP_PERCENTAGE, Space -1 = mọi Desktop,
#   Key Code 49 = Space, Modifier 0x80000 (524288) = Option
HOTKEY_JSON=""
if [[ -n "$HOTKEY_GUID" && "${ITERM_HOTKEY:-1}" != 0 ]]; then
  HOTKEY_JSON=$(cat <<HK
,
    {
      "Name": "Hotkey Window",
      "Guid": "$HOTKEY_GUID",
      "Dynamic Profile Parent GUID": "$GUID",
      "Window Type": 2,
      "Space": -1,
      "Rows": 25,
      "Has Hotkey": true,
      "HotKey Key Code": 49,
      "HotKey Characters": " ",
      "HotKey Characters Ignoring Modifiers": " ",
      "HotKey Modifier Flags": 524288,
      "HotKey Activated By Modifier": false,
      "HotKey Window AutoHides": true,
      "HotKey Window Animates": true,
      "HotKey Window Floats": true,
      "HotKey Window Reopens On Activation": false
    }
HK
)
fi
FONT="${ITERM_FONT:-JetBrainsMonoNFM-Regular}"
FONT_SIZE="${ITERM_FONT_SIZE:-14}"
COLS="${ITERM_COLS:-140}"
ROWS="${ITERM_ROWS:-40}"

# "#rrggbb" -> dict màu iTerm2
color() {
  local h="${1#\#}"
  awk -v r=$((16#${h:0:2})) -v g=$((16#${h:2:2})) -v b=$((16#${h:4:2})) 'BEGIN {
    printf "{\"Red Component\": %.6f, \"Green Component\": %.6f, \"Blue Component\": %.6f, \"Alpha Component\": 1, \"Color Space\": \"sRGB\"}", r/255, g/255, b/255
  }'
}

# Bảng màu Catppuccin Mocha
ANSI=(
  "#45475a" "#f38ba8" "#a6e3a1" "#f9e2af" "#89b4fa" "#f5c2e7" "#94e2d5" "#bac2de"
  "#585b70" "#f38ba8" "#a6e3a1" "#f9e2af" "#89b4fa" "#f5c2e7" "#94e2d5" "#a6adc8"
)

ansi_json=""
for i in "${!ANSI[@]}"; do
  ansi_json+="      \"Ansi $i Color\": $(color "${ANSI[$i]}"),"$'\n'
done

# Phím tắt kiểu macOS (Natural Text Editing)
#   ⌥←/⌥→ : nhảy theo từ     ⌘←/⌘→ : đầu/cuối dòng
#   ⌥⌫    : xóa 1 từ         ⌘⌫    : xóa cả dòng
cat <<JSON
{
  "Profiles": [
    {
      "Name": "Optimized",
      "Guid": "$GUID",
      "Dynamic Profile Parent Name": "Default",

      "Normal Font": "$FONT $FONT_SIZE",
      "Non Ascii Font": "$FONT $FONT_SIZE",
      "Use Non-ASCII Font": false,
      "Use Bold Font": true,
      "Use Italic Font": true,
      "ASCII Ligatures": true,
      "Horizontal Spacing": 1,
      "Vertical Spacing": 1.1,

      "Columns": $COLS,
      "Rows": $ROWS,
      "Unlimited Scrollback": true,
      "Custom Directory": "Recycle",
      "Terminal Type": "xterm-256color",
      "Close Sessions On End": true,
      "Prompt Before Closing 2": 0,

      "Silence Bell": true,
      "Visual Bell": true,
      "Flashing Bell": false,

      "Cursor Type": 1,
      "Blinking Cursor": true,

      "Option Key Sends": 2,
      "Right Option Key Sends": 2,

$ansi_json      "Background Color": $(color "#1e1e2e"),
      "Foreground Color": $(color "#cdd6f4"),
      "Bold Color": $(color "#cdd6f4"),
      "Cursor Color": $(color "#f5e0dc"),
      "Cursor Text Color": $(color "#1e1e2e"),
      "Selection Color": $(color "#585b70"),
      "Selected Text Color": $(color "#cdd6f4"),
      "Link Color": $(color "#89b4fa"),
      "Badge Color": $(color "#f38ba8"),
      "Tab Color": $(color "#1e1e2e"),
      "Use Tab Color": false,

      "Keyboard Map": {
        "0xf702-0x280000": { "Action": 10, "Text": "b" },
        "0xf703-0x280000": { "Action": 10, "Text": "f" },
        "0xf702-0x300000": { "Action": 11, "Text": "0x01" },
        "0xf703-0x300000": { "Action": 11, "Text": "0x05" },
        "0x7f-0x80000":    { "Action": 11, "Text": "0x17" },
        "0x7f-0x100000":   { "Action": 11, "Text": "0x15" }
      }
    }$HOTKEY_JSON
  ]
}
JSON
