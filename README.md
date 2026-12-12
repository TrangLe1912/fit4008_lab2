# Lab02 – T-SQL nâng cao: truy vấn nhiều bảng, sửa theo tập hợp có dấu vết, nhập – làm sạch

Học phần **FIT4008 – Hệ quản trị cơ sở dữ liệu** · Buổi 2 · v0.2.1 · Đã kiểm thử đầy đủ A/B1/B2 trên SQL Server 2022, lặp lại hai vòng ([phạm vi kiểm tra](docs/10-review-and-validation.md))

Dành cho lớp **CNTT 19-03** và **KHMT-HTTT 19-01**. Như Lab01: thảo luận theo nhóm 2-4 người (Operator, Verifier, Scribe), **thực hành và nộp bài cá nhân: mỗi sinh viên một repo**.

Lab02 nối tiếp Lab01 trên cùng `EventPassDB_Core`. Ban tổ chức báo **hủy suất 6**: bạn tìm đúng tập vé, đơn, khách bị ảnh hưởng (Phần A), hoàn vé trên sandbox bằng các câu `UPDATE` theo tập hợp có `OUTPUT` (Phần B1), nhập – làm sạch 300 dòng khách hàng từ đối tác (Phần B2), rồi chuyển giao cách làm sang CSDL đồ án của nhóm (Phần B3).

## Bắt đầu từ đây

Làm trên **đúng máy Windows x64 đã dùng cho Lab00 và Lab01**, kết nối **HQTCSDL-Local** trong VS Code.

| Phần | Việc | Khi nào |
| --- | --- | --- |
| [Phần 0. Chuẩn bị](docs/02-preparation.md) | Kiểm tra CSDL Lab01 (99: 22/22 PASS), nạp bảng trung gian (04: 9/9 PASS); chỉ dựng lại nguồn khi cần | Trước buổi học; tạo sandbox ở Nhịp 2 sau khi chốt dự đoán |
| [A. Truy vấn](docs/03-part-a.md) | A1 nhiều bảng (6 câu) · A2 kiểm tra khóa ngoại ghép (R03) · A3 window function; ghi đáp số vào `s02_Answers`, tự kiểm | Nhịp 4 |
| [B1. Hoàn vé suất 6](docs/04-part-b1-refund.md) | 4 câu `UPDATE` theo tập hợp, nghi thức 4 bước, `OUTPUT INTO` log | Nhịp 6 |
| [B2. Nhập – làm sạch](docs/05-part-b2-import.md) | Bảng lỗi theo 8 lý do, `INSERT … SELECT` + `OUTPUT`, phép cân nguồn = hợp lệ + bị loại | Nhịp 6 |
| [B3. Chuyển giao](docs/06-part-b3-transfer.md) | Safety card v2 cho CSDL đồ án của nhóm | Nhịp 6, hoàn thiện ở nhà |
| [Tự kiểm tra](docs/03-part-a.md#15-tự-kiểm-tra-bằng-s02_3_self_check) | Chạy `s02_3_self_check.sql` sau mỗi phần (K1–K5) | Bất cứ lúc nào |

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

Trong mỗi lượt hoạt động: **tự dự đoán → thảo luận nhóm → tự chạy → đối chiếu**. Ghi riêng dự đoán ban đầu, kết luận nhóm và kết quả tự kiểm chứng; giữ lại dự đoán kể cả khi sai. Mỗi sinh viên tự hoàn thành Phần 0, A, B1, B2, B3. `GroupCode` chỉ là nhãn sandbox trên SQL Server cục bộ, không phải tên repo hay mã người nộp. Ghi họ tên, MSSV, lớp, GitHub username và link repo cá nhân trong các mẫu; không nộp thay bạn cùng nhóm. Repo `TrangLe1912/fit4008_lab2` là nguồn học liệu; bài nộp nằm trong repo cá nhân được cấp trong Organization của lớp.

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

[Nghi thức 4 bước có OUTPUT](docs/04-part-b1-refund.md#17-nghi-thức-4-bước-có-output) · [Các bảng sandbox `s02_*`](docs/09-sandbox-objects.md) · [Sơ đồ bảng EventPassDB](https://github.com/TrangLe1912/fit4008_lab1/blob/main/docs/11-eventpass-schema.md) · [Lịch sử thay đổi](CHANGELOG.md)

Toàn bộ dữ liệu EventPassDB và bảng trung gian là dữ liệu **giả** (email `@example.com`, số điện thoại đầu `000`). Không đưa dữ liệu nghiệp vụ thật, mật khẩu hay thông tin kết nối riêng vào bài nộp hoặc GitHub.
