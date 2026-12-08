# Hướng dẫn demo 6 bài thực hành Git (Nhóm 8)

Tài liệu này đi kèm báo cáo *Chủ đề 8: Git / GitHub / GitLab*. Mỗi bài có: **bắt đầu từ đâu → các lệnh cần gõ → điều cần nói với lớp → lỗi hay gặp → cách chấm**.
Các lệnh bám đúng Phần II của báo cáo; chỗ nào khác báo cáo đều được ghi chú rõ (mục 8).

---

## 1. Chuẩn bị trước buổi học

**Mỗi người trình bày**

- [ ] Cài Git for Windows và Visual Studio 2022; mở được `starter/QLNV-WebForms/QLNV-WebForms.sln`.
- [ ] Có tài khoản GitHub; thử `git --version` trong Git Bash.
- [ ] Chạy thử `bash demo.sh jump <số bài của mình>` một lần ở nhà để quen đường dẫn.
- [ ] Chỉnh Git Bash **cỡ chữ lớn** (Options → Text) để cả lớp đọc được.

**Cho cả lớp** (phát thư mục `starter/QLNV-WebForms`)

- Mở solution trong Visual Studio và nhấn **Ctrl + Shift + B** (Build) để sinh ra `bin/`, `obj/`; thư mục `.vs/` tự có khi mở solution. Các thư mục này chính là thứ Bài 1 dùng để minh họa `.gitignore`.
- Website chạy được cần SQL Server + file `Database/QLNV.sql`; **không bắt buộc** để làm các bài Git, vì chỉ trang Nhân viên cần CSDL.

**Gợi ý phân bổ 45 phút thực hành** (chỉnh theo kịch bản 7 người của nhóm)

| Bài | Nội dung | Thời lượng gợi ý |
|---|---|---|
| 1 | Khởi tạo repo, `.gitignore`, 2 commit | 6' |
| 2 | Đưa lên GitHub | 7' |
| 3 | Nhánh + merge | 7' |
| 4 | Xung đột (làm cặp) | 9' |
| 5 | Pull Request (làm cặp) | 9' |
| 6 | Git trong Visual Studio | 5' |
| | Hỏi đáp / dự phòng | 2' |

---

## 2. Cách dùng `demo.sh`

Mở Git Bash tại thư mục `QLNV-Git-Demo` (chuột phải → *Open Git Bash here*).

```bash
bash demo.sh jump 3     # dựng trạng thái BẮT ĐẦU Bài 3 (Bài 1-2 đã làm sẵn, đã có remote)
bash demo.sh paths      # in đường dẫn thư mục A, B và "GitHub giả"
bash demo.sh check 3    # chấm Bài 3
bash demo.sh check all  # chấm cả 6 bài
```

Sau mỗi lần `jump`, thư mục làm việc là:

| Thư mục | Vai trò | Có từ |
|---|---|---|
| `demo-workspace/A/QLNV-WebForms` | Máy của bạn A (người trình bày chính) | Bài 1 |
| `demo-workspace/B/QLNV-WebForms` | Máy của bạn B | Bài 4 (B tự `git clone`) |
| `demo-workspace/remote/QLNV-WebForms.git` | "GitHub giả" để demo offline | Bài 2 |

> **Mẹo cho Bài 4 và 5:** một người có thể đóng cả hai vai bằng **hai cửa sổ Git Bash** (một cho A, một cho B). Đặt dấu nhắc khác nhau cho dễ phân biệt, ví dụ trong cửa sổ B gõ:
> `export PS1='\[\e[35m\][B]\[\e[0m\] \w $ '`

`jump` luôn xóa `demo-workspace` rồi dựng lại. Nếu Windows báo không xóa được, hãy **đóng Visual Studio và các cửa sổ Git Bash** đang mở trong thư mục đó.

---

## 3. Bài 1 — Khởi tạo repository và commit đầu tiên

**Bắt đầu:** `bash demo.sh jump 1` rồi `cd demo-workspace/A/QLNV-WebForms`
**Mục tiêu:** cấu hình Git, `git init`, `.gitignore`, `status`, `add`, `commit`, `log`.

```bash
# Nếu máy chưa cấu hình (mục 3 của báo cáo). Máy đã có rồi thì chỉ cần: git config --global --list
git config --global user.name "Nguyen Van A"
git config --global user.email "email@example.com"
git config --global init.defaultBranch main

git init
git status -uall -s        # nhìn thấy cả đống file rác: bin/, obj/, .vs/, *.csproj.user, ConnectionStrings.config
```

Tạo `.gitignore` cùng cấp với file `.sln` (chép từ bộ demo cho nhanh, hoặc gõ theo mục 7.1):

```bash
cp ../../../reference/gitignore-mau.txt .gitignore
git status -uall -s        # các file rác đã biến mất khỏi danh sách

git add .
git commit -m "Initial commit: ASP.NET Web Forms project"
```

Sửa **dòng 1** của `QLNVWeb/Default.aspx`: `Title="Trang chủ"` → `Title="Trang chủ - QLNV"` (để dành dòng `<h1>` cho Bài 4), rồi:

```bash
git diff
git add QLNVWeb/Default.aspx
git commit -m "Update title of home page"
git log --oneline
git status
```

**Nói với lớp**

- Trước `.gitignore`, `git status` lẫn lộn file mã nguồn với file sinh ra khi build; sau `.gitignore` chỉ còn thứ cần quản lý.
- `git add` chọn cái gì vào commit tiếp theo (Staging Area); `git commit` mới chụp "ảnh" vào Local Repository (bảng 5 của báo cáo).
- `ConnectionStrings.config` bị bỏ qua nên không bao giờ lên Git; file `.example` thì có (mục 7.2).

**Kết quả cần đạt:** `git log --oneline` có ≥ 2 commit; `git status` báo *nothing to commit, working tree clean*; repo không chứa bin/obj.

**Dễ sai**

- Máy chưa cấu hình `user.name/email` → commit báo `Please tell me who you are` (bảng 7). Cố tình demo lỗi này rồi sửa bằng `git config` cũng là một cách minh họa hay.
- Đặt `.gitignore` sai chỗ (trong `QLNVWeb/` thay vì cạnh `.sln`) → vẫn hoạt động cho thư mục đó, nhưng `.vs/` ở ngoài cùng sẽ lọt vào.

**Chấm:** `bash ../../../demo.sh check 1`

---

## 4. Bài 2 — Đưa dự án lên GitHub

**Bắt đầu:** `bash demo.sh jump 2` (đã có 2 commit, chưa có remote)
**Mục tiêu:** tạo remote repo, `remote add`, `push -u`, `pull`.

**Cách A — GitHub thật (khuyến nghị cho buổi demo)**

1. Trên github.com chọn **New repository**, tên `QLNV-WebForms`, **không** tick README/.gitignore.
2. Trong thư mục A:

```bash
git remote add origin https://github.com/<tai-khoan>/QLNV-WebForms.git
git branch -M main
git push -u origin main        # lần đầu: Git Credential Manager mở trình duyệt để đăng nhập
```

3. Tải lại trang GitHub: thấy file và lịch sử commit. Mở thư mục `QLNVWeb` trên GitHub: **chỉ có `ConnectionStrings.config.example`**, không có `ConnectionStrings.config`.
4. Bấm **Add file → Create new file**, tạo `README.md` với vài dòng mô tả, **Commit changes**. Về máy:

```bash
git pull
git log --oneline
```

**Cách B — Offline (không có mạng/tài khoản)** — dùng "GitHub giả" trên máy:

```bash
git remote add origin "$(bash ../../../demo.sh paths | sed -n 's/^remote: //p')"
git branch -M main
git push -u origin main
# Thay cho bước tạo README trên web: một "người khác" thêm README rồi push
git clone "$(git remote get-url origin)" /tmp/nguoi-khac && cd /tmp/nguoi-khac
echo "# QLNV-WebForms" > README.md && git add README.md
git -c user.name="Người khác" -c user.email=khac@demo.local commit -m "Create README.md" && git push
cd - && git pull && git log --oneline
```

**Nói với lớp**

- Git là sổ ghi chép trên máy bạn, GitHub là chiếc tủ chung trên mạng (mục 1.4).
- Vì sao **không** tick tạo README khi tạo repo: để lịch sử hai bên không lệch nhau ngay từ đầu. Chính vì sau đó ta tạo README trên web nên mới có bước `git pull`.
- GitHub không nhận mật khẩu tài khoản khi dùng HTTPS: đăng nhập qua trình duyệt hoặc dùng Personal Access Token; **không** đưa token vào code.

**Kết quả cần đạt:** repo GitHub có code + README; máy và GitHub cùng lịch sử commit.

**Dễ sai:** `rejected` khi push vì remote đã có README/.gitignore (tick nhầm khi tạo repo) → `git pull` rồi push lại (bảng 7).

**Chấm:** `bash ../../../demo.sh check 2`

---

## 5. Bài 3 — Tạo nhánh và gộp nhánh

**Bắt đầu:** `bash demo.sh jump 3` (code đã nằm trên remote)
**Mục tiêu:** làm chức năng trên nhánh riêng rồi merge vào `main`.

```bash
git switch -c feature/trang-lien-he
git branch
```

Thêm trang `Contact.aspx`: trong Visual Studio chuột phải project `QLNVWeb` → **Add → Web Form** → đặt tên `Contact` (thêm vài dòng thông tin liên hệ). Không mở VS thì dùng:

```bash
bash ../../../demo.sh add-page Contact
```

```bash
git status                       # có file mới và QLNVWeb.csproj bị sửa (VS/script đã khai báo trang vào project)
git add .
git commit -m "Add Contact page"

git switch main
ls QLNVWeb                       # Contact.* biến mất! (trong VS: Solution Explorer cũng không còn trang này)

git merge feature/trang-lien-he  # báo "Fast-forward"
git push
git branch -d feature/trang-lien-he
git log --oneline --graph
```

**Nói với lớp**

- Trang `Contact.aspx` "biến mất" khi về `main` vì nó chỉ tồn tại trong commit của nhánh kia; `git switch` đổi cả thư mục làm việc theo nhánh.
- Đây là **fast-forward**: `main` chưa có commit mới nào từ lúc tách nhánh nên đồ thị chỉ là một đường thẳng, không có merge commit (mục 5.2). Hãy nhớ hình này để so với Bài 4.
- Nhánh rất nhẹ, tạo/xóa tùy ý; nhánh đã merge xong thì xóa cho gọn.

**Kết quả cần đạt:** `Contact.aspx` có trên `main` và trên GitHub; nhánh `feature/trang-lien-he` đã xóa ở máy.

**Dễ sai:** `git branch -d` từ chối nếu nhánh chưa được merge (đúng chủ ý của Git để khỏi mất code).

**Chấm:** `bash ../../../demo.sh check 3`

---

## 6. Bài 4 — Gây xung đột và giải quyết xung đột (làm cặp)

**Bắt đầu:** `bash demo.sh jump 4` (A đã có repo + remote; B chưa clone)
**Mục tiêu:** hiểu vì sao có conflict và xử lý được. Dùng **hai cửa sổ Git Bash**: A ở `demo-workspace/A/QLNV-WebForms`, B ở `demo-workspace/B`.

**B — clone repo** (offline; trên GitHub thật thì dùng URL repo của A, và A thêm B ở *Settings → Collaborators* như báo cáo):

```bash
cd demo-workspace/B
git clone "$(git -C ../A/QLNV-WebForms remote get-url origin)"
cd QLNV-WebForms
git config user.name "Bạn B"; git config user.email "ban.b@demo.local"      # để git log phân biệt được A và B
cp QLNVWeb/ConnectionStrings.config.example QLNVWeb/ConnectionStrings.config # file bị .gitignore nên máy B chưa có; thiếu nó thì web không chạy
```

**A và B cùng sửa đúng dòng `<h1>`** trong `QLNVWeb/Default.aspx` (dòng 6), mỗi người một nội dung, commit trên máy mình:

```bash
# A:  <h1>Hệ thống QLNV</h1>
git add QLNVWeb/Default.aspx && git commit -m "Change heading (A)"
# B:  <h1>Quản lý nhân viên - Nhóm 8</h1>
git add QLNVWeb/Default.aspx && git commit -m "Change heading (B)"
```

```bash
# A push trước
git push
# B push sau -> bị từ chối
git push                  # ! [rejected] main -> main (fetch first) / failed to push some refs
git pull                  # CONFLICT (content): Merge conflict in QLNVWeb/Default.aspx
git status                # both modified: QLNVWeb/Default.aspx
```

> Nếu `git pull` báo *divergent branches* / *Need to specify how to reconcile divergent branches*: chạy `git config --global pull.rebase false` rồi `git pull` lại (mục 3, bước 4 của báo cáo).

File `Default.aspx` của B lúc này:

```
<<<<<<< HEAD
    <h1>Quản lý nhân viên - Nhóm 8</h1>
=======
    <h1>Hệ thống QLNV</h1>
>>>>>>> aa7b08d05481960e051b18bac2c6fa1154bd44d5
```

(Với `git pull`, dòng cuối hiện **mã commit** của nhánh được gộp vào, không phải tên nhánh như ví dụ ở mục 5.3.)

B thống nhất với A nội dung cuối (ví dụ `<h1>Hệ thống quản lý nhân viên QLNV</h1>`), **xóa hết 3 dòng đánh dấu**, lưu file, rồi:

```bash
git add QLNVWeb/Default.aspx
git commit -m "Resolve conflict in Default.aspx"
git push
# A cập nhật
git pull
git log --oneline --graph
```

**Nói với lớp**

- Conflict chỉ xảy ra khi **hai người sửa cùng vị trí** của cùng file. Sửa hai dòng xa nhau thì Git tự gộp, không hỏi.
- `<<<<<<< HEAD … =======` là bản của **nhánh hiện tại (B)**; `======= … >>>>>>>` là bản **được gộp vào (A)**.
- Đây là **three-way merge**: có merge commit và đồ thị có hình "hai nhánh nhập lại", khác hẳn đường thẳng của Bài 3.
- Hãy chạy lại website sau khi giải quyết (Visual Studio có **Merge Editor** hiển thị hai bản cạnh nhau, xem mục 7.3).

**Kết quả cần đạt:** file không còn dấu xung đột; hai máy và GitHub cùng nội dung; trang vẫn chạy.

**Dễ sai:** quên xóa dấu `<<<<<<<` rồi commit → trang lỗi (dấu đó bị hiểu là nội dung). Dùng `check 4` để bắt lỗi này.

**Chấm:** `bash ../../../demo.sh check 4` (chấm repo của A sau khi A đã `git pull`; hoặc truyền thư mục của B: `check 4 ../../B/QLNV-WebForms` khi đang đứng trong thư mục A).

---

## 7. Bài 5 — Làm việc nhóm bằng Pull Request (làm cặp)

**Bắt đầu:** `bash demo.sh jump 5` (A, B đã có repo giống nhau, Bài 4 đã xong)
**Bài này cần GitHub thật** vì Pull Request là tính năng của GitHub/GitLab, không có trong Git. Tạo repo **trống** trên GitHub rồi chuyển bộ demo sang đó:

```bash
bash demo.sh github https://github.com/<tai-khoan>/QLNV-WebForms.git
```

Lệnh này đổi remote của A (và B) sang URL của bạn và đẩy toàn bộ nhánh lên. Sau đó:

```bash
# A (trong thư mục A)
git switch -c feature/dang-nhap
bash ../../../demo.sh add-page Login        # hoặc Add > Web Form trong VS: Login.aspx có 2 TextBox + 1 Button
git add .
git commit -m "Add Login page"
git push -u origin feature/dang-nhap
```

Trên GitHub:

1. A bấm **Compare & pull request**, ghi tiêu đề + mô tả, chọn B làm **Reviewer**, **Create pull request**.
2. B vào tab **Pull requests → Files changed**, để lại ít nhất một comment trên một dòng code, **Review changes → Approve**.
3. Bấm **Merge pull request**.

```bash
git switch main
git pull
```

Đổi vai: B làm `Register.aspx` trên nhánh `feature/register` theo cùng quy trình (nhớ `git pull` main trước khi tạo nhánh).

> **Lưu ý khi demo một mình:** GitHub **không cho tác giả tự Approve** Pull Request của chính mình. Cần một tài khoản thứ hai (bạn B đăng nhập trên máy/trình duyệt khác) mới bấm được Approve; nếu chỉ có một tài khoản, vẫn demo được phần tạo PR, comment và Merge.
>
> Chưa có mạng? `bash demo.sh jump 6` cho sẵn kết quả của Bài 5 (2 PR đã merge, dạng `Merge pull request #1 from ...`) để xem đồ thị lịch sử. Phần giao diện PR thì không mô phỏng được offline.

**Nói với lớp**

- Vì sao không commit thẳng lên `main`: PR cho người khác xem lại trước khi gộp, `main` luôn ổn định (mục 6.2, 8.3).
- GitLab gọi tính năng này là **Merge Request**, cách làm y hệt.
- Các bước của PR chính là Feature Branch Workflow ở mục 8.1: cập nhật main → tạo nhánh → commit → push nhánh → PR → review → merge → mọi người `git pull`.

**Kết quả cần đạt:** 2 Pull Request đã merge, có comment review; `main` chứa cả `Login.aspx` và `Register.aspx`.

**Chấm:** `bash ../../../demo.sh check 5` — máy chỉ kiểm tra được 2 mục đầu (file có trên `main`, có dòng `Merge pull request #n`); **comment và Approve phải xem tay** trên tab Pull requests. Nếu merge bằng *Squash* hoặc *Rebase* thì không có dòng `Merge pull request` và cũng phải xem tay.

---

## 8. Bài 6 — Dùng Git trong Visual Studio

**Bắt đầu:** `bash demo.sh jump 6`, rồi mở `demo-workspace/A/QLNV-WebForms/QLNV-WebForms.sln` bằng Visual Studio 2022.
**Mục tiêu:** commit, push, tạo và chuyển nhánh bằng giao diện.

1. Mở cửa sổ **Git Changes** (menu **View** hoặc **Git**).
2. Sửa một file (ví dụ thêm dòng chú thích `<%-- ... --%>` vào `Contact.aspx`): file xuất hiện trong danh sách thay đổi.
3. Nhập lời nhắn commit, bấm **Commit All**, rồi **Push**.
4. **Git → Manage Branches** → tạo nhánh `feature/giao-dien`, sửa file (ví dụ đổi màu thanh menu trong `Content/Site.css`), commit, rồi chuyển lại **main**.
5. Mở GitHub (hoặc `git log --oneline --graph --all`) và đối chiếu lịch sử với những gì vừa làm.

**Nói với lớp:** giao diện hay dòng lệnh đều thao tác trên **cùng một repo Git** nên kết quả như nhau; nên làm quen dòng lệnh để hiểu bản chất (mục 7.3).

**Kết quả cần đạt:** commit, push, tạo và chuyển nhánh được bằng giao diện Visual Studio.

**Chấm:** `bash demo.sh check 6` (từ thư mục `QLNV-Git-Demo`). Máy kiểm tra có nhánh `feature/giao-dien` với commit riêng, có commit mới đã push trên `main`, và đang đứng ở `main`; việc có làm bằng giao diện VS hay không thì xem trực tiếp.

---

## 9. Bảng điểm (Bảng 8 của báo cáo)

| Bài | Tối đa | Máy chấm được | Phải xem tay |
|---|---|---|---|
| 1. Khởi tạo repo | 1,5 | toàn bộ | — |
| 2. Đưa lên GitHub | 1,5 | toàn bộ | — |
| 3. Nhánh và merge | 2,0 | toàn bộ | — |
| 4. Xung đột | 2,0 | toàn bộ | trang còn chạy được |
| 5. Pull Request | 2,0 | 1,0 | comment + Approve trên PR: 1,0 |
| 6. Git trong VS | 1,0 | toàn bộ | thao tác bằng giao diện VS |
| **Tổng** | **10,0** | | |

`bash demo.sh check all` chấm cả 6 bài trên **một** repo. Mỗi bạn trong lớp có thể tự chấm repo của mình:

```bash
bash /đường/dẫn/QLNV-Git-Demo/demo.sh check 1 "/đường/dẫn/tới/thư-mục-solution-của-bạn"
```

Máy chấm theo đúng tên trong báo cáo (`main`, `feature/trang-lien-he`, `Contact.aspx`, `feature/giao-dien`...). Bạn nào đặt tên khác thì phải chấm tay các mục đó.

---

## 10. Sự cố thường gặp khi demo

| Tình huống | Cách xử lý |
|---|---|
| Demo lỡ tay, trạng thái lộn xộn | `bash demo.sh jump <N>` về đúng trạng thái đầu bài N |
| Không xóa được `demo-workspace` | Đóng Visual Studio và mọi cửa sổ Git Bash đang đứng trong thư mục đó |
| `\r': command not found` khi chạy script | File `.sh` bị đổi sang CRLF. Giữ nguyên `.gitattributes`, hoặc chạy `sed -i 's/\r$//' demo.sh lib/*.sh` |
| `fatal: not a git repository` | Đang đứng sai thư mục: `cd` vào thư mục A/B |
| `failed to push some refs` / `rejected` | Remote có commit mới: `git pull`, xử lý xung đột nếu có, push lại |
| `Need to specify how to reconcile divergent branches` | `git config --global pull.rebase false` rồi `git pull` lại |
| Push GitHub không hiện cửa sổ đăng nhập | Dùng Personal Access Token thay mật khẩu, hoặc đăng nhập qua Git Credential Manager |
| `demo.sh github` báo push thất bại | Repo GitHub phải **trống** (không tick README/.gitignore) và bạn phải đăng nhập được |
| Lỡ commit `bin/`, `obj/` | Thêm vào `.gitignore`, rồi `git rm -r --cached bin obj` và commit lại (hoặc đường dẫn đầy đủ `QLNVWeb/bin QLNVWeb/obj`) |
| Lỡ commit mật khẩu | Đổi mật khẩu/token **ngay**; xóa file ở commit sau là không đủ |

---

## 11. Những chỗ trong demo khác với báo cáo (nên cập nhật báo cáo)

1. **Đường dẫn `git add Default.aspx` (Bài 1 bước 5, Bài 4 bước 6).** Với project QLNV, file `.sln` nằm ở thư mục ngoài còn `Default.aspx` nằm trong `QLNVWeb/`. Đứng ở thư mục solution (nơi chạy `git init`) thì lệnh này báo `fatal: pathspec 'Default.aspx' did not match any files`. Cần ghi `git add QLNVWeb/Default.aspx` (hoặc `git add .`, hoặc `cd QLNVWeb` trước). Tài liệu này đã dùng đường dẫn đầy đủ.
2. **Máy B không có `ConnectionStrings.config`.** File này bị `.gitignore` nên sau `git clone` không có; B phải copy từ `ConnectionStrings.config.example` thì website mới chạy. Báo cáo mới nhắc ở mục 7.2, nên nhắc lại ở Bài 4.
3. **Dòng cuối của khối xung đột** khi dùng `git pull` là mã commit, không phải tên nhánh như ví dụ `feature/tieu-de` ở mục 5.3 (ví dụ vẫn đúng ý, chỉ khác nhãn).
4. **Approve Pull Request:** tác giả không tự Approve được PR của mình, nên Bài 5 cần hai tài khoản GitHub hoặc chấp nhận bỏ bước Approve khi demo một mình.
