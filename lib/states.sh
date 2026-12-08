#!/usr/bin/env bash
# states.sh - dựng sẵn trạng thái "bắt đầu Bài N" bằng cách chạy tự động các bài trước đó.

# File rác giả lập những gì Visual Studio sinh ra (để Bài 1 thấy rõ tác dụng của .gitignore)
make_junk() {
  local d="$1" f
  mkdir -p "$d/QLNVWeb/bin" "$d/QLNVWeb/obj/Debug" "$d/QLNVWeb/.vs" "$d/.vs/QLNV-WebForms/v18"
  for f in QLNVWeb/bin/demo-build-output.txt QLNVWeb/obj/Debug/demo-build-output.txt \
           QLNVWeb/.vs/demo-vs-cache.txt .vs/QLNV-WebForms/v18/demo-vs-cache.txt; do
    echo "File giả lập do Visual Studio sinh ra khi build/mở solution. Không nên đưa lên Git." > "$d/$f"
  done
  cat > "$d/QLNVWeb/QLNVWeb.csproj.user" <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<Project ToolsVersion="Current" xmlns="http://schemas.microsoft.com/developer/msbuild/2003">
  <PropertyGroup>
    <LastActiveSolutionConfig>Debug|Any CPU</LastActiveSolutionConfig>
  </PropertyGroup>
</Project>
XML
}

make_workspace() {
  rm -rf "$WS" 2>/dev/null
  [ -e "$WS" ] && die "Không xóa được $WS. Hãy đóng Visual Studio/Git Bash đang mở trong thư mục đó rồi chạy lại."
  mkdir -p "$WS/A"
  cp -R "$ROOT/starter/QLNV-WebForms" "$A_DIR"
  make_junk "$A_DIR"
}

make_remote() {   # tạo "GitHub giả": repo trống, nhánh mặc định main
  mkdir -p "$WS/remote"
  run git init -q --bare "$REMOTE"
  run git -C "$REMOTE" symbolic-ref HEAD refs/heads/main
}

# Mô phỏng thao tác làm trực tiếp trên web GitHub: clone tạm -> chạy hàm -> push
# on_remote <hàm> [tham số...]
on_remote() {
  local tmp; tmp="$(mktemp -d)"
  run git clone -q "$REMOTE" "$tmp/r"
  ( cd "$tmp/r" && git config user.name "$GH_NAME" && git config user.email "$GH_MAIL" && "$@" ) \
    || { rm -rf "$tmp"; die "Mô phỏng thao tác trên remote thất bại: $*"; }
  rm -rf "$tmp"
}
gh_create_readme() {
  printf '# QLNV-WebForms\n\nDự án ASP.NET Web Forms đơn giản dùng để thực hành Git, GitHub và GitLab (Nhóm 8 - Lập trình Web ASPX).\n' > README.md
  git add README.md && git commit -q -m "Create README.md" && git push -q origin main
}
gh_merge_pr() {   # <nhánh> <số PR> <tác giả> <tiêu đề PR>  (giống nút "Merge pull request")
  git merge --no-ff -q -m "Merge pull request #$2 from $3/$1" -m "$4" "origin/$1" && git push -q origin main
}

# ---- Bài 1: khởi tạo repo, .gitignore, 2 commit ----
step_bai1() {
  run git -C "$A_DIR" init -q
  run git -C "$A_DIR" symbolic-ref HEAD refs/heads/main
  set_identity "$A_DIR" "$A_NAME" "$A_MAIL"
  cp "$ROOT/reference/gitignore-mau.txt" "$A_DIR/.gitignore"
  run git -C "$A_DIR" add .
  run git -C "$A_DIR" commit -q -m "Initial commit: ASP.NET Web Forms project"
  sed -i 's/Title="Trang chủ"/Title="Trang chủ - QLNV"/' "$A_DIR/QLNVWeb/Default.aspx"
  run git -C "$A_DIR" add QLNVWeb/Default.aspx
  run git -C "$A_DIR" commit -q -m "Update title of home page"
}

# ---- Bài 2: đưa lên "GitHub" + README tạo trên web rồi pull về ----
step_bai2() {
  [ -d "$REMOTE" ] || make_remote
  run git -C "$A_DIR" remote add origin "$REMOTE"
  run git -C "$A_DIR" push -q -u origin main
  on_remote gh_create_readme
  run git -C "$A_DIR" pull -q
}

# ---- Bài 3: nhánh feature/trang-lien-he, merge (fast-forward), push, xóa nhánh ----
step_bai3() {
  run git -C "$A_DIR" switch -q -c feature/trang-lien-he
  add_page Contact "$A_DIR"
  run git -C "$A_DIR" add .
  run git -C "$A_DIR" commit -q -m "Add Contact page"
  run git -C "$A_DIR" switch -q main
  run git -C "$A_DIR" merge -q feature/trang-lien-he
  run git -C "$A_DIR" push -q
  run git -C "$A_DIR" branch -q -d feature/trang-lien-he
}

# ---- Bài 4: A và B sửa cùng dòng <h1>, B gặp conflict và giải quyết ----
resolve_h1_conflict() {  # thay cả khối xung đột bằng một dòng <h1> thống nhất
  local f="$1"
  awk 'BEGIN{skip=0}
       /^<<<<<<< /{skip=1; print "    <h1>Hệ thống quản lý nhân viên QLNV</h1>\r"; next}
       /^>>>>>>> /{skip=0; next}
       skip{next}
       {print}' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
}
step_bai4() {
  local out
  mkdir -p "$WS/B"
  run git clone -q "$REMOTE" "$B_DIR"
  set_identity "$B_DIR" "$B_NAME" "$B_MAIL"
  cp "$B_DIR/QLNVWeb/ConnectionStrings.config.example" "$B_DIR/QLNVWeb/ConnectionStrings.config"
  sed -i 's#<h1>Quản lý nhân viên</h1>#<h1>Hệ thống QLNV</h1>#' "$A_DIR/QLNVWeb/Default.aspx"
  run git -C "$A_DIR" commit -q -am "Change heading to QLNV system (A)"
  sed -i 's#<h1>Quản lý nhân viên</h1>#<h1>Quản lý nhân viên - Nhóm 8</h1>#' "$B_DIR/QLNVWeb/Default.aspx"
  run git -C "$B_DIR" commit -q -am "Change heading to Nhom 8 (B)"
  run git -C "$A_DIR" push -q
  if git -C "$B_DIR" push -q >/dev/null 2>&1; then die "Kịch bản Bài 4 lỗi: B push được (lẽ ra phải bị từ chối)"; fi
  out="$(git -C "$B_DIR" -c pull.rebase=false pull 2>&1)" || true
  printf '%s' "$out" | grep -q 'CONFLICT' || die "Kịch bản Bài 4 lỗi: không tạo được xung đột. Kết quả: $out"
  resolve_h1_conflict "$B_DIR/QLNVWeb/Default.aspx"
  run git -C "$B_DIR" add QLNVWeb/Default.aspx
  run git -C "$B_DIR" commit -q -m "Resolve conflict in Default.aspx"
  run git -C "$B_DIR" push -q
  run git -C "$A_DIR" pull -q
}

# ---- Bài 5: hai Pull Request (Login của A, Register của B) ----
step_bai5() {
  run git -C "$A_DIR" switch -q -c feature/dang-nhap
  add_page Login "$A_DIR"
  run git -C "$A_DIR" add .
  run git -C "$A_DIR" commit -q -m "Add Login page"
  run git -C "$A_DIR" push -q -u origin feature/dang-nhap
  on_remote gh_merge_pr feature/dang-nhap 1 ban-a "Add Login page"
  run git -C "$A_DIR" switch -q main
  run git -C "$A_DIR" pull -q

  run git -C "$B_DIR" pull -q
  run git -C "$B_DIR" switch -q -c feature/register
  add_page Register "$B_DIR"
  run git -C "$B_DIR" add .
  run git -C "$B_DIR" commit -q -m "Add Register page"
  run git -C "$B_DIR" push -q -u origin feature/register
  on_remote gh_merge_pr feature/register 2 ban-b "Add Register page"
  run git -C "$B_DIR" switch -q main
  run git -C "$B_DIR" pull -q
  run git -C "$A_DIR" pull -q
}

# ---- Bài 6: thao tác kiểu Visual Studio (Commit All + Push, tạo nhánh feature/giao-dien) ----
step_bai6() {
  awk '{print} /<h2>Liên hệ<\/h2>/{print "    <%-- Trang liên hệ của dự án QLNV --%>\r"}' \
      "$A_DIR/QLNVWeb/Contact.aspx" > "$A_DIR/QLNVWeb/Contact.aspx.tmp" \
      && mv "$A_DIR/QLNVWeb/Contact.aspx.tmp" "$A_DIR/QLNVWeb/Contact.aspx"
  run git -C "$A_DIR" commit -q -am "Add comment to Contact page"
  run git -C "$A_DIR" push -q
  run git -C "$A_DIR" switch -q -c feature/giao-dien
  sed -i 's/#1f3864/#0b5394/' "$A_DIR/QLNVWeb/Content/Site.css"
  run git -C "$A_DIR" commit -q -am "Change topbar color"
  run git -C "$A_DIR" switch -q main
}

# jump N : dựng trạng thái lúc BẮT ĐẦU Bài N (N=1..6); N=7 là trạng thái sau khi xong cả 6 bài
cmd_jump() {
  local n="${1:-}"
  [[ "$n" =~ ^[1-7]$ ]] || die "Dùng: bash demo.sh jump <1-7>   (1..6 = bắt đầu Bài đó, 7 = đã xong cả 6 bài)"
  info "Đang dựng trạng thái bắt đầu Bài $n ..."
  make_workspace
  [ "$n" -ge 2 ] && make_remote
  [ "$n" -ge 2 ] && step_bai1
  [ "$n" -ge 3 ] && step_bai2
  [ "$n" -ge 4 ] && step_bai3
  [ "$n" -eq 4 ] && mkdir -p "$WS/B"
  [ "$n" -ge 5 ] && step_bai4
  [ "$n" -ge 6 ] && step_bai5
  [ "$n" -ge 7 ] && step_bai6
  print_hints "$n"
}

print_hints() {
  local n="$1"
  ok "Xong. Thư mục của bạn A (máy chính): $A_DIR"
  [ "$n" -ge 5 ] && say "   Thư mục của bạn B:                    $B_DIR"
  [ "$n" -ge 2 ] && say "   'GitHub giả' (offline):               $REMOTE"
  say ""
  case "$n" in
    1) say "Bài 1: chưa có Git. Mở Git Bash trong thư mục của A rồi làm theo HUONG-DAN-DEMO.md (Bài 1)." ;;
    2) say "Bài 2: repo cục bộ đã có 2 commit; 'GitHub giả' đang trống."
       say "   Offline : git remote add origin \"$REMOTE\""
       say "   GitHub thật: tạo repo trống trên github.com rồi dùng URL của repo đó." ;;
    3) say "Bài 3: code đã nằm trên remote. Bắt đầu bằng: git switch -c feature/trang-lien-he"
       say "   Không dùng VS? Tạo trang bằng: bash \"$ROOT/demo.sh\" add-page Contact" ;;
    4) say "Bài 4: B chưa clone. Bước 1 của B:"
       say "   cd \"$WS/B\" && git clone \"$REMOTE\""
       say "   Sau khi clone, B nhớ copy ConnectionStrings.config.example thành ConnectionStrings.config." ;;
    5) say "Bài 5 cần Pull Request thật trên GitHub. Tạo repo trống trên github.com rồi chạy:"
       say "   bash \"$ROOT/demo.sh\" github <URL-repo-trống>"
       say "   (Offline chỉ demo được phần nhánh + push, không có giao diện Pull Request.)" ;;
    6) say "Bài 6: mở \"$A_DIR/QLNV-WebForms.sln\" bằng Visual Studio 2022 và làm theo Bài 6." ;;
    7) say "Đã xong cả 6 bài. Thử: bash demo.sh check all   và   git -C \"$A_DIR\" log --oneline --graph --all" ;;
  esac
}

# github <URL>: đổi remote của A (và B nếu có) sang repo GitHub/GitLab thật (phải là repo TRỐNG) rồi đẩy các nhánh lên
cmd_github() {
  local url="${1:-}" d br
  [ -n "$url" ] || die "Dùng: bash demo.sh github <URL-repo-trống>"
  [ -d "$A_DIR/.git" ] || die "Chưa có repo của A. Hãy chạy: bash demo.sh jump <N> (N >= 2) trước."
  for d in "$A_DIR" "$B_DIR"; do
    [ -d "$d/.git" ] || continue
    if git -C "$d" remote get-url origin >/dev/null 2>&1; then git -C "$d" remote set-url origin "$url"
    else git -C "$d" remote add origin "$url"; fi
    info "Chuyển remote của $(basename "$(dirname "$d")") sang $url"
    # nhánh đã có trên remote -> chỉ gắn theo dõi; nhánh chưa có -> push lên
    for br in $(git -C "$d" for-each-ref --format='%(refname:short)' refs/heads); do
      if git -C "$d" ls-remote --exit-code --heads origin "$br" >/dev/null 2>&1; then
        git -C "$d" fetch -q origin "$br"
        git -C "$d" branch -q --set-upstream-to="origin/$br" "$br"
      else
        git -C "$d" push -q -u origin "$br" || die "Push nhánh $br thất bại. Repo đích phải TRỐNG (không tick README/.gitignore) và bạn phải đăng nhập được."
      fi
    done
  done
  ok "Đã chuyển sang remote: $url"
}
