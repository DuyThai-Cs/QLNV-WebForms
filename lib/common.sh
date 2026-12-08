#!/usr/bin/env bash
# common.sh - biến và hàm dùng chung (được demo.sh nạp bằng "source")

if [ -t 1 ]; then
  C_G=$'\033[32m'; C_R=$'\033[31m'; C_Y=$'\033[33m'; C_B=$'\033[36m'; C_BOLD=$'\033[1m'; C_0=$'\033[0m'
else
  C_G=; C_R=; C_Y=; C_B=; C_BOLD=; C_0=
fi

# Thư mục làm việc (có thể xóa/tạo lại bất cứ lúc nào)
WS="$ROOT/demo-workspace"
A_DIR="$WS/A/QLNV-WebForms"            # máy của bạn A (hoặc máy người trình bày)
B_DIR="$WS/B/QLNV-WebForms"            # máy của bạn B (từ Bài 4)
REMOTE="$WS/remote/QLNV-WebForms.git"  # "GitHub giả" (bare repo) dùng khi demo offline

# Danh tính dùng cho commit do script tạo (chỉ ghi vào repo cục bộ, KHÔNG đụng git config --global)
A_NAME="Bạn A";  A_MAIL="ban.a@demo.local"
B_NAME="Bạn B";  B_MAIL="ban.b@demo.local"
GH_NAME="GitHub (demo)"; GH_MAIL="noreply@demo.local"

say()  { printf '%s\n' "$*"; }
info() { printf '%s==>%s %s\n' "$C_B" "$C_0" "$*"; }
ok()   { printf '%s[OK]%s %s\n' "$C_G" "$C_0" "$*"; }
warn() { printf '%s[!]%s %s\n' "$C_Y" "$C_0" "$*" >&2; }
die()  { printf '%sLỖI:%s %s\n' "$C_R" "$C_0" "$*" >&2; exit 1; }

# run <lệnh...>: chạy im lặng; nếu lỗi thì in toàn bộ thông báo rồi dừng
run() {
  local out
  if ! out="$("$@" 2>&1)"; then
    printf '%s\n' "$out" >&2
    die "Lệnh thất bại: $*"
  fi
}

set_identity() { # <thư mục repo> <tên> <email>
  git -C "$1" config user.name "$2"
  git -C "$1" config user.email "$3"
}

# Ghi file mẫu (.tpl, LF) ra file đích với BOM + CRLF giống file do Visual Studio tạo
# emit_vs_file <mẫu> <đích> <tên trang>
emit_vs_file() {
  { printf '\xEF\xBB\xBF'; sed -e "s/__NAME__/$3/g" -e 's/$/\r/' "$1"; } > "$2"
}
