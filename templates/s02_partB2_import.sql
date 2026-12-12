/* =====================================================================
   FIT4008 Lab02 | Phần B2 — Nhập – làm sạch 300 khách qua bảng trung gian
   Họ tên: …  · MSSV: …  · Lớp: …  · GroupCode: Gxx  · Ngày chạy: …

   Nguồn: dbo.Staging_CustomerImport (chỉ ĐỌC, giữ nguyên, không xóa dòng lỗi).
   Đích:  dbo.s02_Customers (800 khách sẵn có).
   Bảng lỗi: dbo.s02_ImportErrors (ImportRowID, LyDo) — mỗi dòng bị loại ghi MỘT lý do.
   Bảng log: dbo.s02_ImportLog (CustomerID, Email) — ghi bằng OUTPUT của câu INSERT.

   Thứ tự ưu tiên lý do (dòng dính nhiều lỗi thì ghi lý do đứng trước).
   Ghi LyDo ĐÚNG chính tả như dưới để self-check nhận ra:
     1  N'Thiếu họ tên'                 họ tên NULL hoặc chỉ toàn khoảng trắng
     2  N'Thiếu email'                  email NULL hoặc rỗng sau TRIM
     3  N'Email sai định dạng'          sau TRIM + LOWER vẫn không khớp '%_@_%._%'
     4  N'Email đã có trong Customers'  email (đã chuẩn hóa) trùng khách trong s02_Customers
     5  N'SĐT sai'                      có ký tự không phải số, hoặc dài quá 15 ký tự (NULL là hợp lệ)
     6  N'Ngày sinh không chuyển được'  có giá trị nhưng không đọc được theo yyyy-MM-dd hoặc dd/MM/yyyy
     7  N'Ngày sinh ngoài miền'         sau ngày hôm nay hoặc trước 1900-01-01 (NULL là hợp lệ)
     8  N'Email trùng trong tệp'        trong các dòng còn lại, email trùng dòng trước: giữ dòng đầu, ghi lỗi dòng sau

   Làm sai: chạy lại scripts/s02_1_setup_sandbox.sql (bảng lỗi, log, s02_Customers về nguyên trạng).
   ===================================================================== */
USE EventPassDB_Core;
SELECT DB_NAME() AS CurrentDatabase;
GO

/* ① Đếm nguồn */
-- TODO: SELECT COUNT(*) FROM dbo.Staging_CustomerImport;

/* ② Phát hiện lỗi → dbo.s02_ImportErrors
   Gợi ý: một CTE chuẩn hóa (TRIM họ tên; TRIM + LOWER email; đọc ngày bằng TRY_CONVERT theo
   đúng kiểu của từng mẫu: 23 cho yyyy-MM-dd, 103 cho dd/MM/yyyy), rồi CASE theo thứ tự ưu tiên.
   Đừng để SQL Server tự ép kiểu ngày. Lý do 8 làm SAU khi đã ghi lỗi 1–7 và SAU khi chuẩn hóa email. */
-- TODO lý do 1–7

-- TODO lý do 8


/* ③ + ④ Làm sạch, biến đổi, INSERT … SELECT + OUTPUT INTO dbo.s02_ImportLog
   Bọc trong nghi thức 4 bước: đếm kỳ vọng = nguồn − số dòng (DISTINCT) trong bảng lỗi;
   COMMIT chỉ khi @@ROWCOUNT, số dòng log và phép cân đều khớp. */
-- TODO


/* ⑤ Cân: nguồn = đã nhập + bị loại (đếm DISTINCT ImportRowID) */
-- TODO


/* ⑥ Xuất bảng lỗi ra CSV: chạy SELECT bảng lỗi kèm dữ liệu gốc của dòng đó,
   rồi Save as CSV từ lưới kết quả vào MSSV_lab02/evidence/s02_import_errors.csv */
-- TODO
