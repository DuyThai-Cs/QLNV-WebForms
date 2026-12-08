#!/usr/bin/env bash
# pages.sh - tạo một Web Form mới (.aspx + .aspx.cs + .designer.cs) và khai báo vào .csproj
# giống thao tác "Add > Web Form" của Visual Studio (dùng khi không muốn/không thể mở VS).

content_block() { printf '    <Content Include="%s.aspx" />\r\n' "$1"; }
compile_block() {
  printf '    <Compile Include="%s.aspx.cs">\r\n' "$1"
  printf '      <DependentUpon>%s.aspx</DependentUpon>\r\n' "$1"
  printf '      <SubType>ASPXCodeBehind</SubType>\r\n'
  printf '    </Compile>\r\n'
  printf '    <Compile Include="%s.aspx.designer.cs">\r\n' "$1"
  printf '      <DependentUpon>%s.aspx</DependentUpon>\r\n' "$1"
  printf '    </Compile>\r\n'
}

# insert_sorted <csproj> <thẻ> <khóa sắp xếp> <hàm sinh khối> <tên trang>
# Chèn khối mới vào đúng vị trí theo thứ tự chữ cái (như VS), không đụng tới phần còn lại của file
# (giữ nguyên CRLF, BOM và việc file không có dòng trống cuối).
insert_sorted() {
  local LC_ALL=C
  local f="$1" tag="$2" key="$3" fn="$4" n="$5"
  local keyl; keyl="$(printf '%s' "$key" | tr 'A-Z' 'a-z')"
  local last=0 at=0 ln inc incl
  while IFS=$'\t' read -r ln inc; do
    last="$ln"
    incl="$(printf '%s' "$inc" | tr 'A-Z' 'a-z')"
    if [ "$at" -eq 0 ] && [[ "$incl" > "$keyl" ]]; then at="$ln"; fi
  done < <(grep -n "$tag" "$f" | sed -E 's/^([0-9]+):.*Include="([^"]*)".*/\1\t\2/')
  [ "$last" -gt 0 ] || die "Không tìm thấy mục $tag trong $f"
  local after
  if [ "$at" -gt 0 ]; then
    after=$((at - 1))
  else
    local close; close="$(awk -v s="$last" 'NR>s && /<\/ItemGroup>/ {print NR; exit}' "$f")"
    after=$((close - 1))
  fi
  local blk; blk="$(mktemp)"
  "$fn" "$n" > "$blk"
  sed -i "${after}r $blk" "$f"
  rm -f "$blk"
}

# add_page <Tên> [thư mục solution]
add_page() {
  local name="$1" root="${2:-$A_DIR}"
  local proj="$root/QLNVWeb" csproj="$root/QLNVWeb/QLNVWeb.csproj"
  [ -f "$csproj" ] || die "Không thấy $csproj (thư mục solution đúng chưa?)"
  [[ "$name" =~ ^[A-Za-z][A-Za-z0-9_]*$ ]] || die "Tên trang chỉ gồm chữ, số, dấu _ và bắt đầu bằng chữ (ví dụ: Contact)"
  [ -e "$proj/$name.aspx" ] && die "$name.aspx đã tồn tại"
  local t="$ROOT/lib/templates" ext src
  for ext in aspx aspx.cs aspx.designer.cs; do
    src="$t/$name.$ext.tpl"; [ -f "$src" ] || src="$t/_blank.$ext.tpl"
    emit_vs_file "$src" "$proj/$name.$ext" "$name"
  done
  if grep -q "Include=\"$name.aspx\"" "$csproj"; then
    warn "QLNVWeb.csproj đã có $name.aspx, bỏ qua bước khai báo"
  else
    insert_sorted "$csproj" '<Compile Include="' "$name.aspx.cs" compile_block "$name"   # nằm dưới -> chèn trước
    insert_sorted "$csproj" '<Content Include="' "$name.aspx"   content_block "$name"
  fi
}
