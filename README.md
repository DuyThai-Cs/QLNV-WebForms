# QLNV Git Demo — Nhóm 8 (Lập trình Web ASPX, Chủ đề 8: Git / GitHub / GitLab)

Bộ demo để hướng dẫn lớp làm **6 bài thực hành** ở Phần II của báo cáo, trên project mẫu **QLNV-WebForms**
(ASP.NET Web Forms, .NET Framework 4.8).

## Có gì trong bộ này

```
QLNV-Git-Demo/
├─ HUONG-DAN-DEMO.md        ← KỊCH BẢN DEMO từng bài (đọc file này trước)
├─ demo.sh                  ← lệnh hỗ trợ: jump / check / add-page / github ...
├─ starter/QLNV-WebForms/   ← project mẫu SẠCH (chưa có Git) — phát cho cả lớp làm bài
├─ reference/gitignore-mau.txt   ← .gitignore theo mục 7.1 của báo cáo
├─ lib/                     ← mã của demo.sh (không cần sửa)
└─ demo-workspace/          ← (tự sinh) thư mục demo của A, B và "GitHub giả"; xóa/tạo lại tùy ý
```

## Bắt đầu nhanh (5 phút)

Cần: **Git for Windows** (có Git Bash). Mở Git Bash tại thư mục `QLNV-Git-Demo`, rồi:

```bash
bash demo.sh jump 1      # dựng thư mục demo ở trạng thái BẮT ĐẦU Bài 1 (chưa có Git)
cd demo-workspace/A/QLNV-WebForms
# ... làm Bài 1 theo HUONG-DAN-DEMO.md ...
bash ../../../demo.sh check 1    # chấm tự động Bài 1
```

Muốn demo ngay Bài 4? `bash demo.sh jump 4` — mọi thứ của Bài 1–3 đã được làm sẵn.
Lỡ tay làm hỏng? Chạy lại `bash demo.sh jump <N>` là về đúng trạng thái ban đầu của bài đó.

| Lệnh | Tác dụng |
|---|---|
| `bash demo.sh jump <N>` | Dựng trạng thái bắt đầu Bài N (N = 1..6; N = 7 là đã xong cả 6 bài) |
| `bash demo.sh check <N\|all>` | Chấm tự động theo Bảng 8 (Phần III) của báo cáo |
| `bash demo.sh add-page <Tên>` | Tạo Web Form mới + khai báo vào `.csproj` (thay cho Add > Web Form) |
| `bash demo.sh github <URL>` | Chuyển sang repo GitHub/GitLab thật (repo trống) để demo Pull Request |
| `bash demo.sh paths` / `clean` | In đường dẫn / xóa `demo-workspace` |

## Lưu ý

- Script chạy trong **Git Bash / WSL / Linux**. Luôn gọi bằng `bash demo.sh ...` (không cần quyền thực thi).
- Script **không** sửa `git config --global` của bạn; commit do script tạo mang tên "Bạn A" / "Bạn B" (chỉ ghi vào repo trong `demo-workspace`).
- Chế độ mặc định là **offline**: "GitHub giả" là một thư mục trên máy. Bài 2 và Bài 5 nên demo trên GitHub thật (xem HUONG-DAN-DEMO.md, mục 5).
- Nếu đưa bộ này lên Git, file `.gitattributes` đã ép các file `.sh` giữ kết thúc dòng LF — đừng xóa nó.
