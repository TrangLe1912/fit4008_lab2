# Lab02 – T-SQL nâng cao: truy vấn nhiều bảng, sửa theo tập hợp có dấu vết, nhập – làm sạch

Học phần **FIT4008 – Hệ quản trị cơ sở dữ liệu** · Buổi 2–3 · **Bản v0.3 cho lớp CNTT 19-03**

Như Lab01: thảo luận theo nhóm 2-4 người (Operator, Verifier, Scribe), **thực hành và nộp bài cá nhân: mỗi sinh viên một repo**.

Lab02 nối tiếp Lab01 trên cùng `EventPassDB_Core`. Ban tổ chức báo **hủy suất 6**: bạn tìm đúng tập vé, đơn, khách bị ảnh hưởng (Phần A, **làm ở nhà**), rồi **trên lớp Buổi 3** hoàn vé trên sandbox bằng các câu `UPDATE` theo tập hợp có `OUTPUT` (B1) và nhập – làm sạch 300 dòng khách hàng từ đối tác (B2).

**Điểm mới của v0.3:** khung SQL của B1 và B2 đã viết sẵn phần thủ tục (nghi thức 4 bước, `OUTPUT`, các phép kiểm). Bạn chỉ điền **các dòng cần quyết định**: chọn đúng tập dòng, đếm đúng thứ cần đếm. Phần còn lại để đọc, dự đoán và giải thích.

## Bắt đầu từ đây

Làm trên **đúng máy Windows x64 đã dùng cho Lab00 và Lab01**, kết nối **HQTCSDL-Local** trong VS Code.

| Phần | Khi nào | Việc | Bắt buộc |
| --- | --- | --- | --- |
| [Phần 0. Chuẩn bị](docs/02-preparation.md) | Ở nhà, trước Buổi 3 | Kiểm tra CSDL Lab01 (99: 22/22 PASS), nạp bảng trung gian (04: 9/9 PASS), chạy `s02_1` | Có |
| [A. Truy vấn](docs/03-part-a.md) | Ở nhà, nộp trước Buổi 3 | A1 nhiều bảng (6 câu) · A2 kiểm tra khóa ngoại ghép (R03) · A3.3 `ROW_NUMBER` | 8 câu bắt buộc; A3.1, A3.2 nâng cao |
| [B1. Hoàn vé suất 6](docs/04-part-b1-refund.md) | Trên lớp Buổi 3 | Khung 4 câu `UPDATE` có sẵn; bạn điền 4 điều kiện chọn tập mục tiêu | Có |
| [B2. Nhập – làm sạch](docs/05-part-b2-import.md) | Trên lớp Buổi 3 | Khung nhập có sẵn; bạn điền 4 chỗ TODO (lý do 1, 4, 8 và phép cân) | Có |
| [B3. Chuyển giao](docs/06-part-b3-transfer.md) | Sau buổi | Safety card v2 cho CSDL đồ án của nhóm | Nâng cao |
| [Tự kiểm tra](docs/03-part-a.md#15-tự-kiểm-tra-bằng-s02_3_self_check) | Sau mỗi phần | Chạy `s02_3_self_check.sql` (K1–K5) | Có |

Trước khi bắt đầu, đọc [tổng quan và quy tắc lớp](docs/01-overview.md). Nghi thức DML 4 bước giữ nguyên như [Lab01](https://github.com/TrangLe1912/fit4008_lab1/blob/main/docs/03-safety-ritual.md).

## Tải repo

Như Lab01: giảng viên phát **một repo riêng cho mỗi sinh viên** qua GitHub Organization của lớp. Sinh viên **bắt buộc dùng Git** để clone repo của mình, lưu bài bằng commit và nộp bằng push lên chính repo đó.

1. Mở link nhận Lab02 do giảng viên cung cấp, đăng nhập đúng tài khoản GitHub dùng cho học phần và nhận repo.
2. Vào repo được cấp cho chính mình, chọn **Code → HTTPS**, sao chép URL. Mở PowerShell tại thư mục muốn lưu bài, chạy:

```powershell
$RepoUrl = Read-Host "Dan URL HTTPS repo Lab02 ca nhan duoc cap"
git clone "$RepoUrl" lab02
cd lab02
git remote -v
```

Kiểm tra `origin` trỏ đến **repo cá nhân được cấp**, rồi mở thư mục `lab02` bằng **File → Open Folder** trong VS Code. **Không dùng Download ZIP.**

Quy trình: **Nhận repo → clone → làm bài → git add → git commit → git push → kiểm tra bài trên GitHub**. Xem [hướng dẫn nộp bài](docs/07-submission.md).

Trong mỗi lượt hoạt động: **tự dự đoán → thảo luận nhóm → tự chạy → đối chiếu**. Ghi riêng dự đoán ban đầu, kết luận nhóm và kết quả tự kiểm chứng; giữ lại dự đoán kể cả khi sai. Mỗi sinh viên tự hoàn thành Phần 0, A, B1, B2; B3 và các câu nâng cao là tùy chọn. `GroupCode` chỉ là nhãn sandbox trên SQL Server cục bộ, không phải tên repo hay mã người nộp. Ghi họ tên, MSSV, lớp, GitHub username và link repo cá nhân trong các mẫu; không nộp thay bạn cùng nhóm. Repo `TrangLe1912/fit4008_lab2` là nguồn học liệu; bài nộp nằm trong repo cá nhân được cấp trong Organization của lớp.

## Cấu trúc

```text
database/    00 → 01 → 02 → 99 (như Lab01) và 04: bảng trung gian 300 dòng cho B2
scripts/     s02_1 (sandbox) · s02_3 (tự kiểm tra K1–K5)
templates/   mẫu bài nộp, nhật ký lab, safety card v2, checklist
docs/        hướng dẫn từng phần
```

Không có `s02_2`: Lab02 không có script tái hiện sự cố; số thứ tự giữ như Lab01 để `_3` luôn là tự kiểm tra.

## Hoàn thành Lab02

Mỗi sinh viên nộp thư mục `MSSV_lab02/` bằng **commit và push lên nhánh `main` của repo cá nhân**, theo [hướng dẫn nộp bài](docs/07-submission.md). Tự kiểm bằng [checklist](templates/checklist.md). Gặp lỗi: xem [xử lý lỗi](docs/08-troubleshooting.md); chưa xử lý được thì báo giảng viên trạng thái **CẦN HỖ TRỢ** kèm thông báo lỗi.

[Khung nghi thức 4 bước có OUTPUT](docs/04-part-b1-refund.md#17-khung-có-sẵn-bạn-chỉ-điền-tập-mục-tiêu) · [Các bảng sandbox `s02_*`](docs/09-sandbox-objects.md) · [Sơ đồ bảng EventPassDB](https://github.com/TrangLe1912/fit4008_lab1/blob/main/docs/11-eventpass-schema.md) · [Lịch sử thay đổi](CHANGELOG.md)

Toàn bộ dữ liệu EventPassDB và bảng trung gian là dữ liệu **giả** (email `@example.com`, số điện thoại đầu `000`). Không đưa dữ liệu nghiệp vụ thật, mật khẩu hay thông tin kết nối riêng vào bài nộp hoặc GitHub.
