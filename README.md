# iterm2-zsh-setup

Cài và cấu hình **iTerm2 + zsh** trên macOS chỉ bằng **1 lệnh**: font Nerd Font, theme, phím tắt, Hotkey Window, Starship, autosuggestions, fzf, zoxide… Kèm một số tinh chỉnh macOS tùy chọn (bỏ qua bằng `--skip-macos`).

## Cài trên máy Mac mới

Mở **Terminal.app** và dán:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/dqt-life/iterm2-zsh-setup/main/bootstrap.sh)"
```

Không cần git hay Xcode trước. Script tải mã nguồn về `~/.setup-iterm2` rồi cài mọi thứ (sẽ hỏi mật khẩu Mac 1 lần khi cài Homebrew). Chạy lại lệnh này để cập nhật bản mới nhất.

Truyền tùy chọn (xem bên dưới) sau dấu `--`:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/dqt-life/iterm2-zsh-setup/main/bootstrap.sh)" -- --skip-macos
```

Nếu đã có sẵn mã nguồn trên máy: `./install.sh`

## Script làm những gì

| Bước | Nội dung |
|---|---|
| Homebrew | Cài Homebrew nếu chưa có (kèm Xcode Command Line Tools) |
| Brewfile | iTerm2, JetBrains Mono Nerd Font, starship, zsh-autosuggestions, zsh-syntax-highlighting, zsh-completions, fzf, eza, bat, zoxide, ripgrep, fd |
| zsh | Thêm 1 khối `source` vào `~/.zshrc` (không xóa nội dung cũ), cấu hình history, completion (tự làm mới mỗi ngày), plugin, alias |
| Lịch sử | `↑/↓` tìm lệnh cũ theo phần đã gõ · `Ctrl-R` tìm bằng fzf |
| Prompt | Starship (`~/.config/starship.toml`) |
| Shell Integration | Tải `~/.iterm2_shell_integration.zsh` |
| Profile iTerm2 | **Optimized** (mặc định): Nerd Font 14pt, theme Catppuccin Mocha, scrollback vô hạn, mở tab mới tại thư mục hiện tại, phím Option = Esc+, tắt chuông |
| Hotkey Window | Profile **Hotkey Window**: bấm `⌥Space` ở bất kỳ đâu để thả terminal từ cạnh trên màn hình, hiện ở mọi Desktop, tự ẩn khi click ra ngoài |
| Phím trong iTerm2 | `⌥←/⌥→` nhảy theo từ · `⌘←/⌘→` đầu/cuối dòng · `⌥⌫` xóa từ · `⌘⌫` xóa dòng |
| Cài đặt chung iTerm2 | Theme Minimal, full screen tức thì (không animation), không hỏi khi Quit, bôi đen là copy, làm mờ pane không active |
| macOS | Lặp phím nhanh; tắt tự sửa chính tả, smart quotes, smart dashes; Finder hiện file ẩn, path bar, status bar, đuôi file; chụp màn hình lưu vào `~/Screenshots`, bỏ bóng đổ |
| Phím tắt macOS | `⌃1…⌃9` nhảy tới Desktop N; thêm App Shortcuts hoặc phím tắt hệ thống khác trong `config/shortcuts.conf` |

### Phím tắt có sẵn của iTerm2 (không cần cài)

| Phím | Tác dụng |
|---|---|
| `⌘D` / `⌘⇧D` | Chia pane dọc / ngang |
| `⌘⌥←↑→↓` hoặc `⌘[` `⌘]` | Chuyển pane |
| `⌘⇧Enter` | Phóng to / thu lại pane hiện tại |
| `⌘T`, `⌘1…9` | Tab mới, nhảy tới tab N |
| `⌘;` | Tự hoàn thành từ đã có trên màn hình |
| `⌘⇧H` | Lịch sử clipboard |
| `⌘F` | Tìm trong scrollback |

## Tùy chọn

```bash
./install.sh --skip-brew    # chỉ áp cấu hình, không cài gói
./install.sh --skip-zsh     # không đụng ~/.zshrc
./install.sh --skip-iterm   # không đổi cài đặt iTerm2
./install.sh --skip-macos   # không đổi cài đặt macOS (bàn phím, Finder, chụp màn hình)
./install.sh --no-hotkey    # không tạo Hotkey Window
./install.sh --skip-keys    # bỏ qua phím tắt macOS
./install.sh --only-keys    # chỉ áp phím tắt macOS
ITERM_FONT_SIZE=16 ./install.sh   # đổi cỡ chữ (còn ITERM_FONT, ITERM_COLS, ITERM_ROWS)
SCREENSHOT_DIR=~/Pictures/Shots ./install.sh   # đổi thư mục lưu ảnh chụp màn hình
```

## Lưu ý

- **Chạy lại bao nhiêu lần cũng được**; file bị thay đổi được backup vào `~/.setup-iterm2-backup/<thời gian>/`.
- Nếu iTerm2 đang mở, hãy **Quit (⌘Q) rồi mở lại**, vì iTerm2 ghi đè cài đặt khi thoát. Tốt nhất là chạy lần đầu từ **Terminal.app**.
- **Lặp phím nhanh** có hiệu lực sau khi logout/login.
- `⌥Space` có thể trùng với Raycast/Alfred. Nếu trùng, đổi phím trong iTerm2 → Settings → Profiles → Hotkey Window → Keys, hoặc dùng `--no-hotkey`.
- `⌃1…⌃9` chỉ hoạt động với các Desktop đã tạo (Mission Control → bấm `+`).
- Cấu hình riêng của từng máy để ở `~/.zshrc.local`, file này không bao giờ bị ghi đè.
- Gỡ cấu hình: `./uninstall.sh` (giữ lại iTerm2 và các gói brew).
- Hoàn tác cài đặt macOS: chạy `restore-macos.sh` trong thư mục backup của **lần cài đầu tiên**, vì file đó chứa giá trị gốc.

## Tùy chỉnh

- Thêm/bớt app, CLI → sửa `Brewfile`
- Alias, plugin → sửa `config/zshrc.zsh`
- Màu, font, phím tắt trong iTerm2, Hotkey Window → sửa `lib/iterm-profile.sh`
- Cài đặt macOS → sửa `lib/macos.sh`
- Phím tắt macOS (System Settings) → sửa `config/shortcuts.conf` rồi chạy `./install.sh --only-keys`

Sửa xong thì chạy lại `./install.sh`.

## Phát triển

```bash
git clone https://github.com/dqt-life/iterm2-zsh-setup.git
cd iterm2-zsh-setup && ./install.sh --skip-brew   # áp lại cấu hình sau khi sửa
```
