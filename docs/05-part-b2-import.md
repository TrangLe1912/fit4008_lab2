[← Trang bắt đầu](../README.md)

# Phần V. Nhập – làm sạch (B2)

Viết trong `MSSV_lab02/s02_partB2_import.sql`, ghi kết quả vào `s02_evidence.md`.

## 20. Dữ liệu nguồn

`dbo.Staging_CustomerImport` (do `04` tạo) có 300 dòng. `ImportRowID` là số thứ tự dòng, kiểu `INT`; bốn cột dữ liệu khách hàng `FullName`, `Email`, `Phone`, `DateOfBirth` được giữ dưới dạng chuỗi thô. Bảng này **chỉ đọc**: giữ nguyên, không xóa dòng lỗi, vì đó là bằng chứng. Đích là `dbo.s02_Customers` (800 khách sẵn có, giữ `PRIMARY KEY`, `UNIQUE` email và `CHECK` email như bảng gốc).

## 21. Tám lý do loại và thứ tự ưu tiên

Mỗi dòng bị loại ghi **một** dòng vào `dbo.s02_ImportErrors (ImportRowID, LyDo)`; dòng dính nhiều lỗi ghi lý do đứng trước. Ghi `LyDo` đúng chính tả để self-check nhận ra:

| Ưu tiên | `LyDo` | Định nghĩa |
| ---: | --- | --- |
| 1 | `Thiếu họ tên` | họ tên `NULL` hoặc toàn khoảng trắng |
| 2 | `Thiếu email` | email `NULL` hoặc rỗng sau `TRIM` |
| 3 | `Email sai định dạng` | sau `TRIM` + `LOWER` vẫn không khớp `'%_@_%._%'` |
| 4 | `Email đã có trong Customers` | email đã chuẩn hóa trùng khách trong `s02_Customers` |
| 5 | `SĐT sai` | có ký tự không phải chữ số, hoặc dài quá 15 ký tự (`NULL` hợp lệ) |
| 6 | `Ngày sinh không chuyển được` | có giá trị nhưng không đúng chính xác khuôn `yyyy-MM-dd` hoặc `dd/MM/yyyy`, hoặc đúng khuôn nhưng ngày không tồn tại |
| 7 | `Ngày sinh ngoài miền` | sau hôm nay hoặc trước 1900-01-01 (`NULL` hợp lệ) |
| 8 | `Email trùng trong tệp` | trong các dòng còn lại, email trùng dòng trước: giữ dòng đầu (`ImportRowID` nhỏ hơn), ghi lỗi dòng sau |

Mỗi quy tắc là một truy vấn mang tên lý do. Làm lý do 1–7 trước, lý do 8 chỉ xét các dòng chưa bị loại (`ROW_NUMBER() OVER (PARTITION BY email ORDER BY ImportRowID)`).

## 22. Làm sạch và nhập

- `TRIM` họ tên; `TRIM` + `LOWER` email; ngày sinh đổi theo mẫu (`TRY_CONVERT(date, …, 23)` hoặc `… 103`). Số điện thoại và ngày sinh `NULL` là hợp lệ. Với ô chuỗi rỗng/toàn khoảng trắng ở SĐT và ngày sinh, dùng `NULLIF(TRIM(…), N'')` để đổi thành `NULL` trước khi kiểm tra và nhập. SĐT có giá trị phải giữ dạng chuỗi để không mất số 0 đầu. Mẫu kiểm email là quy tắc đơn giản của bộ dữ liệu lab, không phải bộ xác thực email đầy đủ.
- Trước khi đổi ngày, kiểm chuỗi đã `TRIM` có đúng **10 ký tự**, chữ số và dấu phân cách của một trong hai khuôn: `yyyy-MM-dd` dùng kiểu 23, `dd/MM/yyyy` dùng kiểu 103. Sau đó dùng `TRY_CONVERT` với kiểu tương ứng để kiểm ngày có tồn tại. Ví dụ `15-08-1990` không thuộc hai khuôn được nhận, nên ghi lý do `Ngày sinh không chuyển được`. `TRY_CONVERT` có thể chấp nhận dấu phân cách khác; chỉ ghép hai lần thử chuyển đổi chưa đủ để xác thực khuôn chuỗi.
- Chụp số khách và số log trước khi nhập. Bao cả việc ghi lỗi và nhập khách trong `BEGIN TRAN` + `TRY…CATCH`, `SET XACT_ABORT ON`; lỗi thì rollback toàn bộ lượt nhập. Khi chạy lại B2, reset sandbox theo §10; không phân loại lại trên bảng khách đã nhập.
- Một câu `INSERT … SELECT` vào `s02_Customers` cho các dòng không có trong bảng lỗi, kèm `OUTPUT inserted.CustomerID, inserted.Email INTO dbo.s02_ImportLog`, trong nghi thức 4 bước.
- Tiêu chí `COMMIT`: `@@ROWCOUNT` bằng số dòng hợp lệ kỳ vọng, bằng số dòng log mới, số khách tăng tương ứng, không thay đổi khách cũ, và phép cân ở §23 đúng. Kiểm theo tập ID/email, không chỉ so số dòng.

## 23. Phép cân và minh chứng

- Cân: **số dòng nguồn = số dòng đã nhập + số dòng bị loại**, đếm dòng bị loại theo `COUNT(DISTINCT ImportRowID)`, không theo số lỗi.
- `s02_Customers` tăng đúng bằng số dòng đã nhập; 800 khách cũ không đổi.
- Xuất bảng lỗi ra CSV từ VS Code (nút **Save as CSV** trên khung kết quả) vào `MSSV_lab02/evidence/s02_import_errors.csv`. Dữ liệu là dữ liệu giả, được phép đưa lên repo.

Self-check K4 kiểm số dòng và đúng tập dòng của từng lý do, dữ liệu đã nhập (email, ngày sinh, số điện thoại, họ tên đã `TRIM`) và phép cân. Làm sai: chạy lại `s02_1` (xóa cả kết quả B1, xem [§10](02-preparation.md#10-chạy-lại-khi-cần)).

[Tiếp: Phần VI. Chuyển giao (B3)](06-part-b3-transfer.md)
