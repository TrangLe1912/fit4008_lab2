# Nhật ký Lab02 — Cá nhân

Họ tên: …  · MSSV: …  · Lớp: …
GitHub username: …  · Repo cá nhân được cấp: …
Nhóm thảo luận / `GroupCode`: `Gxx` (chỉ là mã hoạt động trên lớp).

## Hoạt động nhóm trên lớp

| Thành viên thảo luận | MSSV | Vai trong lượt thảo luận |
| --- | --- | --- |
| Tôi | | |
| Bạn 1 | | |
| Bạn 2 | | |

Giữ phân vai của Lab01 (Operator, Verifier, Scribe), luân phiên giữa các phần. Mọi kết quả dưới đây là do **tôi tự chạy**. Chưa thực hiện thì ghi `UNVERIFIED`.

## Phiếu sự cố — Hủy suất 6

Ghi trước khi chạy truy vấn tìm đáp số. Giữ nguyên dự đoán ban đầu, không sửa theo đáp án.

| Câu hỏi | Dự đoán và lý do của tôi | Kết luận nhóm sau trao đổi | Kết quả tôi tự kiểm chứng và điều chỉnh |
| --- | --- | --- | --- |
| Cần tìm những vé, đơn, khách nào? | | | |
| JOIN nào có thể làm phình số dòng hoặc số tiền? | | | |
| Câu sau sẽ dùng log nào của câu trước? | | | |
| Câu 3 có nên hoàn mọi thanh toán của đơn không? | | | |
| Điều kiện nào buộc tôi ROLLBACK? | | | |

## Phần 0 — Môi trường trên máy tôi

| Bước | Thời điểm | Kết quả |
| --- | --- | --- |
| `99_verify.sql` (dùng lại CSDL của Lab01 hoặc dựng lại) | | …/22 PASS |
| `04_seed_lab02_staging.sql` | | …/9 PASS (L2A–L2I) |
| `s02_1_setup_sandbox.sql` | | `SANDBOX_READY`: … bảng OK · `TranCount` = … |

Nhánh chuẩn bị: dùng lại nguồn Lab01 / dựng mới / khôi phục nguồn (lý do: …).

`CurrentDatabase`: …  · `ProductVersion`: …

## Phần A — Truy vấn

- Số câu bắt buộc tôi PASS ở self-check K2: …/8 (A1.1–A1.6, A2, A3.3); câu nâng cao: …/2. Chi tiết trong `s02_partA.md`.
- Câu tôi sửa nhiều nhất và lỗi gặp phải: …

## Phần B1 — Các lần tôi thay đổi dữ liệu

Chép khối dưới cho mỗi lần tự chạy có `BEGIN TRANSACTION` (kể cả lần ROLLBACK và lần thử Payments thiếu lọc).

```text
Lần #: …        Thời điểm: …        Database: EventPassDB_Core        MSSV người chạy: …
Câu: 1 / 2 / 3 / 4           Bảng: dbo.s02_…
Dự đoán số dòng TRƯỚC khi chạy: …
① Điều kiện tập mục tiêu tôi điền: …   Nguồn (log nào): …
1. SELECT trước — trạng thái trong tập: …
2. @ExpectedRows = …
3. @AffectedRows (@@ROWCOUNT) = …   Số dòng log mới = …   OutsideRows = …
4. Quyết định: COMMIT / ROLLBACK — lý do của tôi: …   @@TRANCOUNT sau đó = …
   Kiểm tra chéo (nếu có): người kiểm …; nhận xét … / chưa đối chiếu
```

## Phần B2 — Nhập – làm sạch

```text
Lần #: …   Thời điểm: …   Dự đoán số dòng bị loại TRƯỚC khi chạy: …
Nguồn: … dòng   Bảng lỗi: … dòng (DISTINCT ImportRowID: …)
INSERT: @@ROWCOUNT = …   s02_ImportLog = … dòng   s02_Customers: 800 → …
Phép cân: … = … + …      Quyết định: COMMIT / ROLLBACK — lý do: …
File CSV bảng lỗi: evidence/s02_import_errors.csv  (có / chưa)
```

## Self-check lần cuối (`s02_3_self_check.sql`)

| K1 | K2 | K3 | K4 | K5 | Thời điểm (`SELF_CHECK`) |
| --- | --- | --- | --- | --- | --- |
| | | | | | |

## Exit ticket

1. Tình huống "đối tác gửi tệp 300 khách" dùng khuôn tư duy nào của lớp (mỗi dòng là gì? / đếm – thử – đối chiếu – chốt / chỉ cần có–không?), vì sao: …
2. Dự đoán: nếu B1 dùng vòng lặp và rớt kết nối sau vòng thứ 412, log cho tôi biết điều gì mà vòng lặp không cho biết: …
3. Điều tôi còn chưa chắc: …

## Tiến độ Git cá nhân

- Các nhiệm vụ tôi đã tự hoàn thành: …
- Phần chưa xác minh và lý do: …
- Đã push lên nhánh `main` của repo cá nhân và kiểm tra nội dung trên GitHub: có / chưa
