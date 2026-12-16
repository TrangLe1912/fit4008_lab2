/* =====================================================================
   FIT4008 Lab02 | Phần B2 — Nhập – làm sạch 300 khách qua bảng trung gian
   GitHub username: … · Repo cá nhân được cấp: …
   Họ tên: …  · MSSV: …  · Lớp: …  · GroupCode: Gxx  · Ngày chạy: …

   Nguồn: dbo.Staging_CustomerImport (chỉ ĐỌC, giữ nguyên, không xóa dòng lỗi).
   Đích:  dbo.s02_Customers (800 khách sẵn có).
   Bảng lỗi: dbo.s02_ImportErrors (ImportRowID, LyDo) — mỗi dòng bị loại ghi MỘT lý do.
   Bảng log: dbo.s02_ImportLog (CustomerID, Email) — ghi bằng OUTPUT của câu INSERT.

   Khung đã viết sẵn phần chuẩn hóa, 5 lý do loại, câu INSERT … OUTPUT và các phép kiểm.
   Bạn điền BỐN chỗ có "TODO", mỗi chỗ là một quyết định:
     TODO 1  lý do 1  "Thiếu họ tên"                  — thế nào là thiếu?
     TODO 2  lý do 4  "Email đã có trong Customers"   — so với bảng nào, bằng cột nào?
     TODO 3  lý do 8  "Email trùng trong tệp"         — giữ dòng nào, loại dòng nào?
     TODO 4  số dòng bị loại cho phép cân             — đếm theo gì?
   Chưa điền đủ TODO 1–3 thì script dừng trước khi nhập và ROLLBACK.

   Thứ tự ưu tiên lý do (dòng dính nhiều lỗi thì ghi lý do đứng trước):
     1 Thiếu họ tên · 2 Thiếu email · 3 Email sai định dạng · 4 Email đã có trong Customers
     5 SĐT sai · 6 Ngày sinh không chuyển được · 7 Ngày sinh ngoài miền · 8 Email trùng trong tệp

   Chạy cả file. Làm sai mà đã COMMIT: chạy lại scripts/s02_1_setup_sandbox.sql
   (bảng lỗi, log, s02_Customers về nguyên trạng; kết quả B1 cũng bị xóa).
   ===================================================================== */
USE EventPassDB_Core;
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
SELECT DB_NAME() AS CurrentDatabase, SYSDATETIME() AS RunAt;
GO

IF @@TRANCOUNT <> 0
    THROW 51320, N'Còn giao dịch mở. Kết thúc giao dịch trước khi làm B2.', 1;
IF EXISTS (SELECT 1 FROM dbo.s02_ImportErrors)
   OR EXISTS (SELECT 1 FROM dbo.s02_ImportLog)
   OR (SELECT COUNT(*) FROM dbo.s02_Customers) <> 800
    THROW 51321, N'B2 chưa ở trạng thái gốc. Lưu minh chứng rồi reset s02_1 (mất cả kết quả B1).', 1;

DECLARE @Nguon INT, @KhachTruoc INT, @LogTruoc INT, @LastLogID INT,
        @KyVong INT, @DaNhap INT, @LogMoi INT, @BiLoai INT,
        @ThieuMa INT, @GiaoNhau INT, @LogKhongKhop INT, @KhachCuDoi INT,
        @SanSang BIT = 1, @Decision NVARCHAR(10) = N'ROLLBACK';
DECLARE @TheoLyDo TABLE (LyDo NVARCHAR(100), SoDong INT);   -- biến bảng: vẫn còn sau ROLLBACK để xem

BEGIN TRY
BEGIN TRANSACTION;

/* ① Đếm nguồn và chụp trạng thái trước */
SELECT @Nguon = COUNT(*) FROM dbo.Staging_CustomerImport;
SELECT @KhachTruoc = COUNT(*) FROM dbo.s02_Customers;
SELECT @LogTruoc = COUNT(*), @LastLogID = ISNULL(MAX(LogID), 0) FROM dbo.s02_ImportLog;

/* ② Chuẩn hóa một lần vào bảng tạm #Chuan (cho sẵn)
   HoTen   = TRIM họ tên; chuỗi rỗng → NULL
   EmailCH = email đã TRIM + LOWER; chuỗi rỗng → NULL
   SDT     = TRIM số điện thoại; chuỗi rỗng → NULL (NULL là hợp lệ)
   NgaySinh: chỉ nhận đúng khuôn yyyy-MM-dd (kiểu 23) hoặc dd/MM/yyyy (kiểu 103);
             kiểm khuôn chuỗi TRƯỚC rồi mới TRY_CONVERT. */
DROP TABLE IF EXISTS #Chuan;
SELECT st.ImportRowID,
       v.HoTen, v.EmailCH, v.SDT, v.NgaySinhGoc,
       CASE
           WHEN LEN(v.NgaySinhGoc) = 10
                AND v.NgaySinhGoc LIKE N'[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'
               THEN TRY_CONVERT(date, v.NgaySinhGoc, 23)
           WHEN LEN(v.NgaySinhGoc) = 10
                AND v.NgaySinhGoc LIKE N'[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]'
               THEN TRY_CONVERT(date, v.NgaySinhGoc, 103)
       END AS NgaySinh
INTO   #Chuan
FROM   dbo.Staging_CustomerImport AS st
CROSS APPLY (SELECT NULLIF(TRIM(st.FullName), N'')        AS HoTen,
                    NULLIF(LOWER(TRIM(st.Email)), N'')    AS EmailCH,
                    NULLIF(TRIM(st.Phone), N'')           AS SDT,
                    NULLIF(TRIM(st.DateOfBirth), N'')     AS NgaySinhGoc) AS v;

/* ③ Ghi lỗi lý do 1–7: một CASE theo đúng thứ tự ưu tiên, mỗi dòng nhận lý do đầu tiên khớp */
INSERT dbo.s02_ImportErrors (ImportRowID, LyDo)
SELECT x.ImportRowID, x.LyDo
FROM (
    SELECT c.ImportRowID,
           CASE
               WHEN 1 = 0   -- TODO 1: thay 1 = 0 bằng điều kiện "thiếu họ tên" (dùng cột của #Chuan)
                   THEN N'Thiếu họ tên'
               WHEN c.EmailCH IS NULL
                   THEN N'Thiếu email'
               WHEN c.EmailCH NOT LIKE '%_@_%._%'
                   THEN N'Email sai định dạng'
               WHEN 1 = 0   -- TODO 2: thay 1 = 0 bằng điều kiện "email đã có trong dbo.s02_Customers"
                   THEN N'Email đã có trong Customers'
               WHEN c.SDT LIKE N'%[^0-9]%' OR LEN(c.SDT) > 15
                   THEN N'SĐT sai'
               WHEN c.NgaySinhGoc IS NOT NULL AND c.NgaySinh IS NULL
                   THEN N'Ngày sinh không chuyển được'
               WHEN c.NgaySinh > CAST(SYSDATETIME() AS date) OR c.NgaySinh < '19000101'
                   THEN N'Ngày sinh ngoài miền'
           END AS LyDo
    FROM #Chuan AS c
) AS x
WHERE x.LyDo IS NOT NULL;

/* ④ Ghi lỗi lý do 8: chỉ xét các dòng CHƯA bị loại ở ③, so theo email đã chuẩn hóa.
   Giữ dòng đầu (ImportRowID nhỏ nhất), ghi lỗi các dòng sau. */
INSERT dbo.s02_ImportErrors (ImportRowID, LyDo)
SELECT d.ImportRowID, N'Email trùng trong tệp'
FROM (
    SELECT c.ImportRowID,
           1 AS ThuTu   -- TODO 3: thay 1 bằng phép đánh số các dòng cùng EmailCH theo ImportRowID tăng dần
    FROM #Chuan AS c
    WHERE NOT EXISTS (SELECT 1 FROM dbo.s02_ImportErrors AS e WHERE e.ImportRowID = c.ImportRowID)
) AS d
WHERE d.ThuTu > 1;

INSERT @TheoLyDo (LyDo, SoDong)
SELECT LyDo, COUNT(*) FROM dbo.s02_ImportErrors GROUP BY LyDo;

/* Lưới an toàn: tệp có cài sẵn cả ba loại lỗi này. Chưa phát hiện được thì chưa nhập. */
IF NOT EXISTS (SELECT 1 FROM dbo.s02_ImportErrors WHERE LyDo = N'Thiếu họ tên')
   OR NOT EXISTS (SELECT 1 FROM dbo.s02_ImportErrors WHERE LyDo = N'Email đã có trong Customers')
   OR NOT EXISTS (SELECT 1 FROM dbo.s02_ImportErrors WHERE LyDo = N'Email trùng trong tệp')
BEGIN
    SET @SanSang = 0;
    SELECT N'CHƯA ĐIỀN ĐỦ' AS TrangThai,
           N'TODO 1–3 chưa phát hiện được dòng nào. Script không nhập và sẽ ROLLBACK.' AS GhiChu;
END;

IF @SanSang = 1
BEGIN
    /* ⑤ Nhập: một câu INSERT … SELECT cho các dòng không có trong bảng lỗi, OUTPUT vào log */
    SELECT @KyVong = @Nguon - COUNT(DISTINCT ImportRowID) FROM dbo.s02_ImportErrors;

    INSERT dbo.s02_Customers (FullName, Email, Phone, DateOfBirth)
    OUTPUT inserted.CustomerID, inserted.Email INTO dbo.s02_ImportLog (CustomerID, Email)
    SELECT c.HoTen, c.EmailCH, c.SDT, c.NgaySinh
    FROM   #Chuan AS c
    WHERE  NOT EXISTS (SELECT 1 FROM dbo.s02_ImportErrors AS e WHERE e.ImportRowID = c.ImportRowID);
    SET @DaNhap = @@ROWCOUNT;   -- ngay sau INSERT

    /* ⑥ Phép cân: nguồn = đã nhập + bị loại */
    SET @BiLoai = NULL;   -- TODO 4: thay NULL bằng truy vấn đếm số DÒNG NGUỒN bị loại trong dbo.s02_ImportErrors

    /* ⑦ Đối soát định danh (cho sẵn): ánh xạ log mới về ImportRowID ứng viên rồi so tập */
    SELECT @LogMoi = COUNT(*) - @LogTruoc FROM dbo.s02_ImportLog;

    DECLARE @NhapID TABLE (ImportRowID INT PRIMARY KEY);
    INSERT @NhapID (ImportRowID)
    SELECT c.ImportRowID
    FROM   dbo.s02_ImportLog AS l
    JOIN   #Chuan AS c ON c.EmailCH = l.Email
    WHERE  l.LogID > @LastLogID
      AND  NOT EXISTS (SELECT 1 FROM dbo.s02_ImportErrors AS e WHERE e.ImportRowID = c.ImportRowID);

    SELECT @LogKhongKhop = COUNT(*)
    FROM   dbo.s02_ImportLog AS l
    WHERE  l.LogID > @LastLogID
      AND  NOT EXISTS (SELECT 1 FROM #Chuan AS c
                       WHERE c.EmailCH = l.Email
                         AND NOT EXISTS (SELECT 1 FROM dbo.s02_ImportErrors AS e WHERE e.ImportRowID = c.ImportRowID));

    SELECT @ThieuMa = COUNT(*) FROM (
        SELECT ImportRowID FROM dbo.Staging_CustomerImport
        EXCEPT
        (SELECT ImportRowID FROM @NhapID UNION SELECT ImportRowID FROM dbo.s02_ImportErrors)
    ) AS thieu;

    SELECT @GiaoNhau = COUNT(*) FROM (
        SELECT ImportRowID FROM @NhapID
        INTERSECT
        SELECT ImportRowID FROM dbo.s02_ImportErrors
    ) AS giao;

    SELECT @KhachCuDoi = COUNT(*) FROM (
        SELECT CustomerID, CONVERT(VARBINARY(MAX), FullName) AS FullName, CONVERT(VARBINARY(MAX), Email) AS Email,
               CONVERT(VARBINARY(MAX), Phone) AS Phone, DateOfBirth, CreatedAt FROM dbo.Customers
        EXCEPT
        SELECT CustomerID, CONVERT(VARBINARY(MAX), FullName), CONVERT(VARBINARY(MAX), Email),
               CONVERT(VARBINARY(MAX), Phone), DateOfBirth, CreatedAt FROM dbo.s02_Customers
    ) AS doi;

    /* ⑧ Quyết định */
    IF @DaNhap = @KyVong AND @DaNhap > 0 AND @LogMoi = @DaNhap
       AND (SELECT COUNT(*) FROM dbo.s02_Customers) = @KhachTruoc + @DaNhap
       AND @Nguon = @DaNhap + @BiLoai
       AND (SELECT COUNT(*) FROM @NhapID) = @DaNhap
       AND @ThieuMa = 0 AND @GiaoNhau = 0 AND @LogKhongKhop = 0 AND @KhachCuDoi = 0
        SET @Decision = N'COMMIT';
END;

IF @Decision = N'COMMIT'
    COMMIT TRANSACTION;
ELSE IF XACT_STATE() <> 0
    ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT N'B2 · lỗi theo lý do' AS Buoc, LyDo, SoDong FROM @TheoLyDo ORDER BY SoDong DESC;
SELECT N'B2 · tổng hợp' AS Buoc, @Nguon AS Nguon, @KyVong AS KyVong, @DaNhap AS DaNhap,
       @LogMoi AS LogMoi, @BiLoai AS BiLoai,
       CASE WHEN @Nguon = @DaNhap + @BiLoai THEN N'cân' ELSE N'CHƯA CÂN' END AS PhepCan,
       @ThieuMa AS ThieuMa, @GiaoNhau AS GiaoNhau, @LogKhongKhop AS LogKhongKhop,
       @KhachCuDoi AS KhachCuDoi, @Decision AS Decision,
       (SELECT COUNT(*) FROM dbo.s02_Customers) AS KhachSau,
       @@TRANCOUNT AS TranCount, DB_NAME() AS CurrentDatabase, SYSDATETIME() AS RunAt;
GO

/* ⑨ Xuất bảng lỗi ra CSV (cho sẵn): chạy riêng câu dưới, rồi Save as CSV từ lưới kết quả
   vào MSSV_lab02/evidence/s02_import_errors.csv */
SELECT e.ImportRowID, e.LyDo, st.FullName, st.Email, st.Phone, st.DateOfBirth
FROM   dbo.s02_ImportErrors AS e
JOIN   dbo.Staging_CustomerImport AS st ON st.ImportRowID = e.ImportRowID
ORDER BY e.ImportRowID;
