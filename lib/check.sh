#!/usr/bin/env bash
# check.sh - chấm tự động kết quả từng bài theo Bảng 8 (Phần III) của báo cáo.
# Chỉ chấm được những gì nhìn thấy trong repo; phần phải xem trên GitHub/VS ghi là [XEM TAY].

R=""                       # thư mục repo đang chấm
EARNED=0; AUTOMAX=0; MANUALMAX=0     # tính theo 1/100 điểm
TOT_E=0; TOT_A=0; TOT_M=0

p100() { awk -v p="$1" 'BEGIN{printf "%d", p*100+0.5}'; }
fmt()  { awk -v n="$1" 'BEGIN{s=sprintf("%.2f", n/100); sub(/0+$/,"",s); sub(/\.$/,"",s); sub(/\./,",",s); print s}'; }

crit() {   # crit "mô tả" <điểm> <hàm kiểm tra> [tham số...]
  local desc="$1" p; p="$(p100 "$2")"; shift 2
  AUTOMAX=$((AUTOMAX + p))
  if "$@" >/dev/null 2>&1; then
    EARNED=$((EARNED + p))
    printf '  %s[ĐẠT]%s     %s (+%s)\n' "$C_G" "$C_0" "$desc" "$(fmt "$p")"
  else
    printf '  %s[CHƯA]%s    %s (0/%s)\n' "$C_R" "$C_0" "$desc" "$(fmt "$p")"
  fi
}
manual() { local p; p="$(p100 "$2")"; MANUALMAX=$((MANUALMAX + p))
  printf '  %s[XEM TAY]%s %s (%s điểm)\n' "$C_Y" "$C_0" "$1" "$(fmt "$p")"; }
note()   { printf '  %s[LƯU Ý]%s   %s\n' "$C_Y" "$C_0" "$1"; }

# ---- các hàm kiểm tra (dùng $R) ----
g()          { git -C "$R" "$@"; }
need_repo()  { g rev-parse --git-dir; }
has_commits(){ need_repo && [ "$(g rev-list --count HEAD)" -ge "$1" ]; }
all_ignored(){ need_repo && { local x; for x in "$@"; do g check-ignore -q -- "$x" || return 1; done; }; }
no_junk()    { need_repo && ! g ls-files | grep -Eq '(^|/)(bin|obj|\.vs)/'; }
is_clean()   { need_repo && [ -z "$(g status --porcelain)" ]; }
has_remote() { need_repo && g remote get-url origin; }
synced()     { local a b; a="$(g rev-parse -q --verify main)" && b="$(g rev-parse -q --verify origin/main)" && [ "$a" = "$b" ]; }
file_in()    { need_repo && g rev-parse -q --verify "$1" && g ls-tree -r --name-only "$1" | grep -Eqi "$2"; }
no_file_in() { need_repo && g rev-parse -q --verify "$1" && ! g ls-tree -r --name-only "$1" | grep -Eqi "$2"; }
tracked()    { need_repo && g ls-files --error-unmatch "$1"; }
subject_has(){ need_repo && g log --all --format=%s | grep -qi "$1"; }
branch_gone(){ need_repo && ! g show-ref -q --verify "refs/heads/$1"; }
no_markers() { need_repo && ! g grep -qIE '^(<<<<<<<|>>>>>>>) |^=======[[:space:]]*$' -- . ':(exclude)*.md'; }
no_merging() { need_repo && [ ! -f "$(g rev-parse --git-dir)/MERGE_HEAD" ]; }
has_merge()  { need_repo && [ "$(g rev-list --merges --count main)" -ge 1 ]; }
pr_merges()  { need_repo && [ "$(g log main --merges --format=%s | grep -c '^Merge pull request')" -ge "$1" ]; }
branch_ahead(){ need_repo && g rev-parse -q --verify "refs/heads/$1" && [ "$(g rev-list --count "main..$1")" -ge 1 ]; }
on_branch()  { need_repo && [ "$(g symbolic-ref --short HEAD)" = "$1" ]; }
commit_after_last_pr() {   # có commit mới trên origin/main sau Pull Request cuối cùng (commit + push từ VS)
  need_repo || return 1
  local last; last="$(g log main --merges --grep='^Merge pull request' -1 --format=%H)"
  [ -n "$last" ] && [ "$(g rev-list --count "$last..origin/main")" -ge 1 ]
}

check_1() {
  say "${C_BOLD}Bài 1. Khởi tạo repo (tối đa 1,5 điểm)${C_0}"
  crit "Có ít nhất 2 commit"                                   0.5 has_commits 2
  crit ".gitignore đúng: bỏ qua bin/, obj/, .vs/"               0.5 all_ignored QLNVWeb/bin/a.dll QLNVWeb/obj/Debug/a.dll .vs/a
  crit "Repo không chứa bin/obj/.vs và 'working tree clean'"    0.5 no_junk_and_clean
}
no_junk_and_clean() { no_junk && is_clean; }

check_2() {
  say "${C_BOLD}Bài 2. Đưa lên GitHub (tối đa 1,5 điểm)${C_0}"
  crit "Đã khai báo remote origin"                              0.25 has_remote
  crit "Nhánh main trên máy trùng với origin/main (đã push/pull)" 0.5 synced
  crit "README.md (tạo trên GitHub) đã được pull về máy"        0.25 tracked README.md
  crit "Không lộ ConnectionStrings.config trên remote"          0.5 no_file_in origin/main '(^|/)ConnectionStrings\.config$'
}

check_3() {
  say "${C_BOLD}Bài 3. Nhánh và merge (tối đa 2 điểm)${C_0}"
  crit "Contact.aspx có trên nhánh main"                        0.5 file_in main 'Contact\.aspx$'
  crit "Có commit làm trang liên hệ (vd: \"Add Contact page\")" 0.5 subject_has contact
  crit "Đã đẩy lên remote: Contact.aspx có trên origin/main"    0.5 file_in origin/main 'Contact\.aspx$'
  crit "Đã merge vào main và xóa nhánh feature/trang-lien-he ở máy" 0.5 merged_branch_gone
}

merged_branch_gone() { file_in main 'Contact\.aspx$' && branch_gone feature/trang-lien-he; }

check_4() {
  say "${C_BOLD}Bài 4. Xung đột (tối đa 2 điểm)${C_0}"
  crit "Có merge commit trên main (kết quả của git pull + giải quyết xung đột)" 0.5 has_merge
  crit "Không còn dấu <<<<<<<  =======  >>>>>>> trong file"     0.75 resolved_no_markers
  crit "Đã hoàn tất merge và working tree sạch"                  0.25 resolved_clean
  crit "main trên máy trùng origin/main (đã push/pull)"         0.5 resolved_synced
  note "Nhớ mở thử trang Default.aspx để chắc chắn website vẫn chạy."
}
resolved_no_markers() { has_merge && no_markers; }
resolved_clean()      { has_merge && no_merging && is_clean; }
resolved_synced()     { has_merge && synced; }

check_5() {
  say "${C_BOLD}Bài 5. Pull Request (tối đa 2 điểm)${C_0}"
  crit "Login.aspx và Register.aspx đều có trên main"           0.5 both_pages
  crit "Có ít nhất 2 merge commit dạng 'Merge pull request #n'" 0.5 pr_merges 2
  manual "Mỗi Pull Request có comment trên một dòng code và đã Approve (xem tab Pull requests)" 1
  note "Merge bằng 'Squash'/'Rebase' thì không có dòng 'Merge pull request' - hãy xem trực tiếp trên GitHub."
}
both_pages() { file_in main 'Login\.aspx$' && file_in main 'Register\.aspx$'; }

check_6() {
  say "${C_BOLD}Bài 6. Git trong Visual Studio (tối đa 1 điểm)${C_0}"
  crit "Có nhánh feature/giao-dien với ít nhất 1 commit riêng"  0.5 branch_ahead feature/giao-dien
  crit "Đã commit + push trên main sau các Pull Request"        0.25 commit_after_last_pr
  crit "Đã tạo nhánh giao diện rồi chuyển lại về nhánh main"    0.25 back_on_main
  note "Đối chiếu lịch sử commit trên GitHub với thao tác vừa làm trong Visual Studio."
}

back_on_main() { branch_ahead feature/giao-dien && on_branch main; }

run_check() {   # run_check <N>
  EARNED=0; AUTOMAX=0; MANUALMAX=0
  "check_$1"
  TOT_E=$((TOT_E + EARNED)); TOT_A=$((TOT_A + AUTOMAX)); TOT_M=$((TOT_M + MANUALMAX))
}
summary() {
  local line="Điểm tự động: $(fmt "$1") / $(fmt "$2")"
  [ "$3" -gt 0 ] && line="$line  (+ $(fmt "$3") điểm chấm tay)"
  printf '  %s%s%s\n' "$C_BOLD" "$line" "$C_0"
}

cmd_check() {
  local n="${1:-}" dir="${2:-$A_DIR}"
  [[ "$n" =~ ^([1-6]|all)$ ]] || die "Dùng: bash demo.sh check <1-6|all> [thư-mục-repo]   (mặc định chấm repo của bạn A)"
  R="$dir"
  [ -d "$R" ] || die "Không thấy thư mục: $R"
  say "Chấm repo: $R"
  if ! need_repo >/dev/null 2>&1; then warn "Thư mục này chưa phải repo Git (chưa chạy git init?). Các mục bên dưới sẽ là [CHƯA]."; fi
  if has_remote >/dev/null 2>&1; then
    GIT_TERMINAL_PROMPT=0 g fetch -q origin >/dev/null 2>&1 || warn "Không fetch được từ remote - dùng dữ liệu remote đã có sẵn trên máy."
  fi
  say ""
  if [ "$n" = all ]; then
    local i
    for i in 1 2 3 4 5 6; do run_check "$i"; say ""; done
    say "${C_BOLD}TỔNG KẾT${C_0}"
    summary "$TOT_E" "$TOT_A" "$TOT_M"
  else
    run_check "$n"; say ""
    summary "$EARNED" "$AUTOMAX" "$MANUALMAX"
  fi
}
