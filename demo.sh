#!/usr/bin/env bash
# demo.sh - công cụ hỗ trợ demo 6 bài thực hành Git/GitHub/GitLab (Nhóm 8 - Lập trình Web ASPX)
# Chạy trong Git Bash (Windows), WSL hoặc Linux:   bash demo.sh <lệnh>
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
. "$ROOT/lib/common.sh"
. "$ROOT/lib/pages.sh"
. "$ROOT/lib/states.sh"
. "$ROOT/lib/check.sh"

usage() {
cat <<TXT
${C_BOLD}QLNV Git Demo${C_0} - dựng sẵn trạng thái để demo từng bài thực hành

  bash demo.sh jump <N>          Dựng thư mục làm việc ở trạng thái BẮT ĐẦU Bài N (N = 1..6)
                                 N = 7: trạng thái sau khi xong cả 6 bài
  bash demo.sh reset             Làm lại từ đầu (giống jump 1: chưa có Git)
  bash demo.sh check <N|all> [thư-mục-repo]
                                 Chấm tự động Bài N (1..6) hoặc tất cả, theo Bảng 8 của báo cáo
  bash demo.sh add-page <Tên> [thư-mục-solution]
                                 Tạo Web Form mới + khai báo vào .csproj (thay cho Add > Web Form)
  bash demo.sh github <URL>      Đổi remote sang repo GitHub/GitLab THẬT (repo trống) và đẩy code lên
  bash demo.sh paths             In đường dẫn thư mục A, B và remote giả
  bash demo.sh clean             Xóa thư mục demo-workspace

Thư mục làm việc: $WS
TXT
}

case "${1:-help}" in
  jump)     shift; cmd_jump "${1:-}" ;;
  reset)    cmd_jump 1 ;;
  check)    shift; cmd_check "${1:-}" "${2:-}" ;;
  add-page) shift; [ -n "${1:-}" ] || die "Dùng: bash demo.sh add-page <Tên> [thư-mục-solution]"; add_page "$1" "${2:-$A_DIR}"; ok "Đã tạo $1.aspx (+ .cs, .designer.cs) và khai báo vào QLNVWeb.csproj" ;;
  github)   shift; cmd_github "${1:-}" ;;
  paths)    say "A:      $A_DIR"; say "B:      $B_DIR"; say "remote: $REMOTE" ;;
  clean)    rm -rf "$WS"; ok "Đã xóa $WS" ;;
  help|-h|--help|*) usage ;;
esac
