#!/usr/bin/env bash
# Gỡ cấu hình do iterm2-zsh-setup tạo ra. KHÔNG gỡ iTerm2 hay các gói Homebrew.
set -euo pipefail

MARK_BEGIN="# >>> setup-iterm2 >>>"
MARK_END="# <<< setup-iterm2 <<<"

rm -f "$HOME/Library/Application Support/iTerm2/DynamicProfiles/setup-iterm2.json"
echo "✓ Đã xóa profile 'Optimized' và 'Hotkey Window'"

defaults delete com.googlecode.iterm2 "Default Bookmark Guid" 2>/dev/null || true
echo "✓ Đã bỏ profile mặc định"

if [[ -f "$HOME/.zshrc" ]] && grep -qF "$MARK_BEGIN" "$HOME/.zshrc"; then
  cp "$HOME/.zshrc" "$HOME/.zshrc.bak-uninstall"
  sed -i '' "/^$MARK_BEGIN\$/,/^$MARK_END\$/d" "$HOME/.zshrc"
  echo "✓ Đã gỡ khối setup-iterm2 khỏi ~/.zshrc (backup: ~/.zshrc.bak-uninstall)"
fi

rm -rf "$HOME/.config/setup-iterm2"
echo "✓ Đã xóa ~/.config/setup-iterm2"
echo
echo "Giữ nguyên: ~/.config/starship.toml, ~/.iterm2_shell_integration.zsh, các gói brew."
echo "Hoàn tác cài đặt macOS (bàn phím, Finder...): chạy restore-macos.sh trong thư mục backup của LẦN CÀI ĐẦU TIÊN:"
ls -d "$HOME"/.setup-iterm2-backup/*/restore-macos.sh 2>/dev/null | head -1 | sed "s|^|  |" || true
echo "Backup cũ nằm ở ~/.setup-iterm2-backup/"
