[← Trang bắt đầu](../README.md)

# Phần II. Chuẩn bị (Phần 0)

## 7. Làm mới EventPassDB_Core

Tiếp tục dùng **EventPassDB_Core trên máy đã làm Lab01**, kết nối **HQTCSDL-Local**. Không phải dựng lại CSDL nếu nguồn vẫn đúng trạng thái gốc.

1. Lưu bài và minh chứng Lab01. Kiểm tra không còn giao dịch mở ở từng cửa sổ (`SELECT @@TRANCOUNT;` phải bằng 0).
2. Chạy cả file `database/99_verify.sql`. Đủ **22/22 PASS** thì giữ CSDL hiện có và sang §8.
3. Chỉ khi chưa có CSDL, hoặc kiểm tra FAIL / setup báo 51003, mới dùng nhánh dựng lại dưới đây.

| Tình trạng | Thứ tự chạy cả file |
| --- | --- |
| Chưa có `EventPassDB_Core` | `00_create_database.sql` → `01_schema_constraints.sql` → `02_seed_core.sql` → `99_verify.sql` |
| Có CSDL nhưng cần khôi phục nguồn | Lưu minh chứng, xử lý giao dịch mở → `01_schema_constraints.sql` → `02_seed_core.sql` → `99_verify.sql` |
| Nguồn đạt 22/22 PASS và setup không báo lỗi nguồn | Giữ dữ liệu, sang §8 |

**`01` xóa và tạo lại 14 bảng nguồn, làm mất thay đổi đã lưu trong các bảng đó.** Chỉ dùng trên CSDL lab cục bộ; khi chưa rõ nguyên nhân FAIL, ghi thông báo và báo giảng viên trước khi dựng lại. Bảng `s01_*` và `s02_*` được giữ, nhưng sandbox cũ cần setup lại sau khi nguồn thay đổi.

Bốn file `00`, `01`, `02`, `99` giữ nguyên từ Lab01. Ghi nhánh đã dùng và kết quả thực chạy vào `lab_log.md`.

## 8. Nạp bảng trung gian

Chạy cả file `database/04_seed_lab02_staging.sql`. Script tạo lại `dbo.Staging_CustomerImport` gồm 300 dòng khách hàng giả do "đối tác" gửi, có lỗi cài sẵn, rồi in bảng kiểm:

| Mục | Kiểm tra | Kỳ vọng |
| --- | --- | --- |
| L2A | Tổng số dòng | 300 |
| L2B–L2I | Các nhóm dòng cài sẵn cho Phần B2 | PASS |

Đạt: **`Staging Lab02: 9/9 PASS`**. File phải chạy **sau** `02`: 15 dòng của tệp cố ý trùng email với khách 1–15 đã có trong `Customers`.

## 9. Tạo sandbox

Trước khi setup, ghi **dự đoán cá nhân → kết luận nhóm** vào [phiếu sự cố](../templates/lab_log.md#phiếu-sự-cố--hủy-suất-6). Không sửa lại dự đoán ban đầu sau khi thấy kết quả.

1. Mở `scripts/s02_1_setup_sandbox.sql`, sửa **một dòng duy nhất**: `DECLARE @GroupCode sysname = N'Gxx';` thành mã nhóm, ví dụ `N'G07'`.
2. Chạy cả file. Script kiểm tra trước (`PREFLIGHT`), rồi trong một giao dịch tạo các bảng `s02_*` (xem [Phần IX](09-sandbox-objects.md)).
3. Đọc bảng `SANDBOX_READY`: mọi dòng `OK`, `s02_SessionSeats_NoFK` = 5963 dòng (5960 + 3 dòng sai cài sẵn), 4 bảng log = 0 dòng, `TranCount` = 0.

Ghi `CurrentDatabase`, thời điểm và kết quả vào `lab_log.md`. Chạy thử self-check lúc này: K1, K5 phải PASS; K2–K4 báo `CHƯA LÀM` nếu chưa có bài. Nếu giữ đáp số A từ lần trước, K2 có thể đã có kết quả.

Không mở thêm một SQL Server dùng chung; `GroupCode` giống nhau trên các máy vẫn là các sandbox độc lập.

## 10. Chạy lại khi cần

- Chạy lại `s02_1_setup_sandbox.sql` bất cứ lúc nào để đưa **mọi bảng sandbox về nguyên trạng**: bảng sao, log, bảng lỗi, `s02_Customers`. Bảng `s02_Answers` (đáp số Phần A) được giữ lại.
- Nếu script báo bảng nguồn không còn ở trạng thái gốc (lỗi 51003), chạy lại `01` → `02` → `99` → `04` rồi chạy lại `s02_1`.
- B1 và B2 dùng cùng sandbox nhưng khác bảng, nên làm hỏng B2 thì chạy lại `s02_1` cũng xóa kết quả B1. Hoàn thành và lưu minh chứng B1 trước khi thử lại B2.

[Tiếp: Phần III. Truy vấn (Phần A)](03-part-a.md)
