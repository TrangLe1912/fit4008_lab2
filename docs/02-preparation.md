[← Trang bắt đầu](../README.md)

# Phần II. Chuẩn bị (Phần 0)

## 7. Làm mới EventPassDB_Core

Lab02 cần dữ liệu nguồn **ở trạng thái gốc**. Đầu buổi, mở từng file trong `database/` và chạy cả file theo thứ tự:

1. `00_create_database.sql` — **chỉ** khi máy chưa có `EventPassDB_Core`.
2. `01_schema_constraints.sql` — xóa và tạo lại 14 bảng nguồn (giữ các bảng `s01_*`, `s02_*`).
3. `02_seed_core.sql` — nạp dữ liệu giả, tất định.
4. `99_verify.sql` — phải đạt **22/22 PASS**.

Bốn file này giống hệt Lab01. Ghi kết quả vào `lab_log.md`.

## 8. Nạp bảng trung gian

Chạy cả file `database/04_seed_lab02_staging.sql`. Script tạo lại `dbo.Staging_CustomerImport` gồm 300 dòng khách hàng giả do "đối tác" gửi, có lỗi cài sẵn, rồi in bảng kiểm:

| Mục | Kiểm tra | Kỳ vọng |
| --- | --- | --- |
| L2A | Tổng số dòng | 300 |
| L2B–L2I | Các nhóm dòng cài sẵn cho Phần B2 | PASS |

Đạt: **`Staging Lab02: 9/9 PASS`**. File phải chạy **sau** `02`: 15 dòng của tệp cố ý trùng email với khách 1–15 đã có trong `Customers`.

## 9. Tạo sandbox

1. Mở `scripts/s02_1_setup_sandbox.sql`, sửa **một dòng duy nhất**: `DECLARE @GroupCode NVARCHAR(10) = N'Gxx';` thành mã nhóm, ví dụ `N'G07'`.
2. Chạy cả file. Script kiểm tra trước (`PREFLIGHT`), rồi trong một giao dịch tạo các bảng `s02_*` (xem [Phần IX](09-sandbox-objects.md)).
3. Đọc bảng `SANDBOX_READY`: mọi dòng `OK`, `s02_SessionSeats_NoFK` = 5963 dòng (5960 + 3 dòng sai cài sẵn), 4 bảng log = 0 dòng, `TranCount` = 0.

Ghi `CurrentDatabase`, thời điểm và kết quả vào `lab_log.md`.

## 10. Chạy lại khi cần

- Chạy lại `s02_1_setup_sandbox.sql` bất cứ lúc nào để đưa **mọi bảng sandbox về nguyên trạng**: bảng sao, log, bảng lỗi, `s02_Customers`. Bảng `s02_Answers` (đáp số Phần A) được giữ lại.
- Nếu script báo bảng nguồn không còn ở trạng thái gốc (lỗi 51003), chạy lại `01` → `02` → `99` → `04` rồi chạy lại `s02_1`.
- B1 và B2 dùng cùng sandbox nhưng khác bảng, nên làm hỏng B2 thì chạy lại `s02_1` cũng xóa kết quả B1. Hoàn thành và lưu minh chứng B1 trước khi thử lại B2.

[Tiếp: Phần III. Truy vấn (Phần A)](03-part-a.md)
