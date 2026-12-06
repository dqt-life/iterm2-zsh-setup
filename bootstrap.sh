#!/usr/bin/env bash
# =============================================================================
#  iterm2-zsh-setup — bootstrap 1 lệnh cho máy mới:
#
#    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/dqt-life/iterm2-zsh-setup/main/bootstrap.sh)"
#
#  Truyền tùy chọn cho install.sh:
#    /bin/bash -c "$(curl -fsSL .../bootstrap.sh)" -- --skip-macos
#
#  Không cần git: tải mã nguồn dạng .tar.gz về ~/.setup-iterm2 rồi chạy install.sh.
#  Chạy lại = cập nhật bản mới nhất rồi cài lại.
# =============================================================================

# Bọc trong hàm và chỉ gọi ở dòng cuối: nếu tải script bị đứt giữa chừng,
# bash sẽ không chạy nửa script.
main() {
  set -euo pipefail

  local repo="${SETUP_ITERM2_REPO:-dqt-life/iterm2-zsh-setup}"
  local branch="${SETUP_ITERM2_BRANCH:-main}"
  local dest="${SETUP_ITERM2_DIR:-$HOME/.setup-iterm2}"
  local url="https://github.com/$repo/archive/refs/heads/$branch.tar.gz"

  [[ "$(uname)" == "Darwin" ]] || { echo "✗ Chỉ dành cho macOS." >&2; exit 1; }

  echo "==> Tải iterm2-zsh-setup ($repo@$branch)"
  local tmp; tmp="$(mktemp -d)"
  trap 'rm -rf "$tmp"' EXIT
  curl -fsSL "$url" | tar -xz -C "$tmp" --strip-components=1
  [[ -x "$tmp/install.sh" ]] || { echo "✗ Bản tải về không có install.sh" >&2; exit 1; }

  rm -rf "$dest"
  mkdir -p "$(dirname "$dest")"
  mv "$tmp" "$dest"
  trap - EXIT
  echo "  ✓ Đã lưu vào $dest"

  # Khi chạy kiểu "curl | bash", stdin là đường ống → gắn lại terminal
  # để Homebrew hỏi được mật khẩu.
  if [[ -t 0 ]] || ! (exec </dev/tty) 2>/dev/null; then
    exec "$dest/install.sh" "$@"
  else
    exec "$dest/install.sh" "$@" </dev/tty
  fi
}

main "$@"
