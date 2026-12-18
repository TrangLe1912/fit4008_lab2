/* =====================================================================
   FIT4008 Lab02 | Phần B1 — Hoàn vé suất 6 trên sandbox (4 câu, mỗi câu có OUTPUT)
   GitHub username: … · Repo cá nhân được cấp: …
   Họ tên: …  · MSSV: …  · Lớp: …  · GroupCode: Gxx  · Ngày chạy: …

   Khung đã viết sẵn nghi thức 4 bước cho cả 4 câu. Mỗi câu bạn chỉ điền MỘT chỗ:
   điều kiện chọn TẬP MỤC TIÊU (dòng có "TODO"). Mọi bước sau dùng lại tập đó:
     ① chọn tập mục tiêu → @MucTieu   (bạn quyết định)
     1. SELECT trước: nhìn tập sẽ bị đổi  (cho sẵn)
     2. đếm kỳ vọng = số dòng của tập     (cho sẵn)
     3. BEGIN TRAN + UPDATE … OUTPUT … INTO log + @@ROWCOUNT (cho sẵn)
     4. kiểm log mới → COMMIT hoặc ROLLBACK (cho sẵn)
   Trước khi chạy mỗi câu: ghi dự đoán số dòng vào lab_log.md, giữ nguyên kể cả khi sai.

   Luật:
   - Mọi DML chỉ trên bảng dbo.s02_*. Bảng gốc chỉ được ĐỌC.
   - Câu sau lấy NGUỒN từ log của câu trước (không tính lại từ đầu).
   - Có thể chạy cả file nhiều lần: câu đã làm xong sẽ không còn dòng mục tiêu và tự ROLLBACK.
   - Làm sai mà đã COMMIT: chạy lại scripts/s02_1_setup_sandbox.sql rồi làm lại từ câu 1.
   ===================================================================== */
USE EventPassDB_Core;
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
SELECT DB_NAME() AS CurrentDatabase, SYSDATETIME() AS RunAt;
GO

/* =====================================================================
   Câu 1. s02_Tickets: VALID → CANCELLED cho vé của suất 6
          Log: dbo.s02_RefundLog_Tickets (TicketID, OrderItemID, TrangThaiCu, TrangThaiMoi, LucGhi)
   ===================================================================== */
IF @@TRANCOUNT <> 0
    THROW 51310, N'Còn giao dịch mở. Kết thúc giao dịch trước khi làm B1.', 1;
DECLARE @MucTieu TABLE (ID INT NOT NULL PRIMARY KEY);
DECLARE @ExpectedRows INT, @AffectedRows INT, @LogRows INT, @OutsideRows INT,
        @LastLogID INT, @Decision NVARCHAR(10);

-- ① Tập mục tiêu: những vé nào phải hủy?
INSERT @MucTieu (ID)
SELECT t.TicketID
FROM   dbo.s02_Tickets AS t
JOIN   dbo.SessionSeats AS ss ON ss.SessionSeatID = t.SessionSeatID
WHERE  1 = 0;   -- TODO câu 1: thay 1 = 0 bằng điều kiện (suất nào? trạng thái vé nào?)

-- 1. SELECT trước: xem vài dòng và phân bố trạng thái của tập sẽ đổi
SELECT TOP (10) N'Câu 1 · xem trước' AS Buoc, t.TicketID, t.OrderItemID, ss.SessionID, t.Status
FROM   @MucTieu AS m
JOIN   dbo.s02_Tickets AS t ON t.TicketID = m.ID
JOIN   dbo.SessionSeats AS ss ON ss.SessionSeatID = t.SessionSeatID
ORDER BY t.TicketID;
SELECT N'Câu 1 · trạng thái trong tập' AS Buoc, t.Status, COUNT(*) AS SoDong
FROM   @MucTieu AS m JOIN dbo.s02_Tickets AS t ON t.TicketID = m.ID
GROUP BY t.Status;

-- 2. Đếm kỳ vọng
SELECT @ExpectedRows = COUNT(*) FROM @MucTieu;
SELECT @LastLogID = ISNULL(MAX(LogID), 0) FROM dbo.s02_RefundLog_Tickets;

-- 3. Giao dịch + DML + OUTPUT
BEGIN TRY
BEGIN TRANSACTION;

UPDATE t
SET    t.Status = 'CANCELLED'
OUTPUT deleted.TicketID, deleted.OrderItemID, deleted.Status, inserted.Status, SYSDATETIME()
INTO   dbo.s02_RefundLog_Tickets (TicketID, OrderItemID, TrangThaiCu, TrangThaiMoi, LucGhi)
FROM   dbo.s02_Tickets AS t
WHERE  t.TicketID IN (SELECT ID FROM @MucTieu);
SET @AffectedRows = @@ROWCOUNT;   -- ngay sau DML, không chen câu nào vào giữa

-- 4. Kiểm log mới: đúng tập mục tiêu, đúng VALID → CANCELLED
SELECT @LogRows = COUNT(*),
       @OutsideRows = ISNULL(SUM(CASE WHEN m.ID IS NOT NULL AND l.TrangThaiCu = 'VALID'
                                       AND l.TrangThaiMoi = 'CANCELLED' THEN 0 ELSE 1 END), 0)
FROM   dbo.s02_RefundLog_Tickets AS l
LEFT JOIN @MucTieu AS m ON m.ID = l.TicketID
WHERE  l.LogID > @LastLogID;

IF @AffectedRows = @ExpectedRows AND @LogRows = @AffectedRows
   AND @AffectedRows > 0 AND @OutsideRows = 0
BEGIN
    COMMIT TRANSACTION;
    SET @Decision = N'COMMIT';
END
ELSE
BEGIN
    ROLLBACK TRANSACTION;
    SET @Decision = N'ROLLBACK';
END;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT N'Câu 1' AS Buoc, @ExpectedRows AS ExpectedRows, @AffectedRows AS AffectedRows,
       @LogRows AS NewLogRows, @OutsideRows AS OutsideRows, @Decision AS Decision,
       @@TRANCOUNT AS TranCount, DB_NAME() AS CurrentDatabase, SYSDATETIME() AS RunAt;
GO

/* =====================================================================
   Câu 2. s02_OrderItems: PAID → REFUNDED cho chi tiết đơn của các vé vừa hủy
          Nguồn: dbo.s02_RefundLog_Tickets (log của câu 1)
          Log:   dbo.s02_RefundLog_OrderItems (OrderItemID, OrderID, UnitPrice, TrangThaiCu, TrangThaiMoi, LucGhi)
   ===================================================================== */
IF @@TRANCOUNT <> 0
    THROW 51311, N'Còn giao dịch mở. Kết thúc giao dịch trước khi làm câu 2.', 1;
DECLARE @MucTieu TABLE (ID INT NOT NULL PRIMARY KEY);
DECLARE @ExpectedRows INT, @AffectedRows INT, @LogRows INT, @OutsideRows INT,
        @LastLogID INT, @Decision NVARCHAR(10);

-- ① Tập mục tiêu: những chi tiết đơn nào phải hoàn?
INSERT @MucTieu (ID)
SELECT oi.OrderItemID
FROM   dbo.s02_OrderItems AS oi
WHERE  1 = 0;   -- TODO câu 2: thay 1 = 0 bằng điều kiện (lấy nguồn từ log câu 1; trạng thái cũ nào?)

-- 1. SELECT trước
SELECT TOP (10) N'Câu 2 · xem trước' AS Buoc, oi.OrderItemID, oi.OrderID, oi.UnitPrice, oi.Status
FROM   @MucTieu AS m JOIN dbo.s02_OrderItems AS oi ON oi.OrderItemID = m.ID
ORDER BY oi.OrderItemID;
SELECT N'Câu 2 · trạng thái trong tập' AS Buoc, oi.Status, COUNT(*) AS SoDong, SUM(oi.UnitPrice) AS TongTien
FROM   @MucTieu AS m JOIN dbo.s02_OrderItems AS oi ON oi.OrderItemID = m.ID
GROUP BY oi.Status;

-- 2. Đếm kỳ vọng
SELECT @ExpectedRows = COUNT(*) FROM @MucTieu;
SELECT @LastLogID = ISNULL(MAX(LogID), 0) FROM dbo.s02_RefundLog_OrderItems;

-- 3. Giao dịch + DML + OUTPUT
BEGIN TRY
BEGIN TRANSACTION;

UPDATE oi
SET    oi.Status = 'REFUNDED'
OUTPUT deleted.OrderItemID, deleted.OrderID, deleted.UnitPrice, deleted.Status, inserted.Status, SYSDATETIME()
INTO   dbo.s02_RefundLog_OrderItems (OrderItemID, OrderID, UnitPrice, TrangThaiCu, TrangThaiMoi, LucGhi)
FROM   dbo.s02_OrderItems AS oi
WHERE  oi.OrderItemID IN (SELECT ID FROM @MucTieu);
SET @AffectedRows = @@ROWCOUNT;

-- 4. Kiểm log mới: đúng tập mục tiêu, đúng PAID → REFUNDED
SELECT @LogRows = COUNT(*),
       @OutsideRows = ISNULL(SUM(CASE WHEN m.ID IS NOT NULL AND l.TrangThaiCu = 'PAID'
                                       AND l.TrangThaiMoi = 'REFUNDED' THEN 0 ELSE 1 END), 0)
FROM   dbo.s02_RefundLog_OrderItems AS l
LEFT JOIN @MucTieu AS m ON m.ID = l.OrderItemID
WHERE  l.LogID > @LastLogID;

IF @AffectedRows = @ExpectedRows AND @LogRows = @AffectedRows
   AND @AffectedRows > 0 AND @OutsideRows = 0
BEGIN
    COMMIT TRANSACTION;
    SET @Decision = N'COMMIT';
END
ELSE
BEGIN
    ROLLBACK TRANSACTION;
    SET @Decision = N'ROLLBACK';
END;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT N'Câu 2' AS Buoc, @ExpectedRows AS ExpectedRows, @AffectedRows AS AffectedRows,
       @LogRows AS NewLogRows, @OutsideRows AS OutsideRows, @Decision AS Decision,
       @@TRANCOUNT AS TranCount, DB_NAME() AS CurrentDatabase, SYSDATETIME() AS RunAt;
GO

/* =====================================================================
   Câu 3. s02_Payments: SUCCEEDED → REFUNDED cho các đơn có chi tiết vừa hoàn
          Nguồn: dbo.s02_RefundLog_OrderItems (log của câu 2)
          Log:   dbo.s02_RefundLog_Payments (PaymentID, OrderID, Amount, TrangThaiCu, TrangThaiMoi, LucGhi)
   ===================================================================== */
IF @@TRANCOUNT <> 0
    THROW 51312, N'Còn giao dịch mở. Kết thúc giao dịch trước khi làm câu 3.', 1;
DECLARE @MucTieu TABLE (ID INT NOT NULL PRIMARY KEY);
DECLARE @ExpectedRows INT, @AffectedRows INT, @LogRows INT, @OutsideRows INT,
        @LastLogID INT, @Decision NVARCHAR(10);

-- ① Tập mục tiêu: những thanh toán nào phải hoàn?
INSERT @MucTieu (ID)
SELECT p.PaymentID
FROM   dbo.s02_Payments AS p
WHERE  1 = 0;   -- TODO câu 3: thay 1 = 0 bằng điều kiện (đơn lấy từ log câu 2; chỉ thanh toán ở trạng thái nào? vì sao?)

-- 1. SELECT trước: một đơn có thể có nhiều lần thanh toán ở các trạng thái khác nhau
SELECT TOP (10) N'Câu 3 · xem trước' AS Buoc, p.PaymentID, p.OrderID, p.Amount, p.PaymentStatus, p.PaidAt
FROM   @MucTieu AS m JOIN dbo.s02_Payments AS p ON p.PaymentID = m.ID
ORDER BY p.PaymentID;
SELECT N'Câu 3 · trạng thái trong tập' AS Buoc, p.PaymentStatus, COUNT(*) AS SoDong, SUM(p.Amount) AS TongTien
FROM   @MucTieu AS m JOIN dbo.s02_Payments AS p ON p.PaymentID = m.ID
GROUP BY p.PaymentStatus;

-- 2. Đếm kỳ vọng
SELECT @ExpectedRows = COUNT(*) FROM @MucTieu;
SELECT @LastLogID = ISNULL(MAX(LogID), 0) FROM dbo.s02_RefundLog_Payments;

-- 3. Giao dịch + DML + OUTPUT
BEGIN TRY
BEGIN TRANSACTION;

UPDATE p
SET    p.PaymentStatus = 'REFUNDED'
OUTPUT deleted.PaymentID, deleted.OrderID, deleted.Amount, deleted.PaymentStatus, inserted.PaymentStatus, SYSDATETIME()
INTO   dbo.s02_RefundLog_Payments (PaymentID, OrderID, Amount, TrangThaiCu, TrangThaiMoi, LucGhi)
FROM   dbo.s02_Payments AS p
WHERE  p.PaymentID IN (SELECT ID FROM @MucTieu);
SET @AffectedRows = @@ROWCOUNT;

-- 4. Kiểm log mới: đúng tập mục tiêu, đúng SUCCEEDED → REFUNDED
SELECT @LogRows = COUNT(*),
       @OutsideRows = ISNULL(SUM(CASE WHEN m.ID IS NOT NULL AND l.TrangThaiCu = 'SUCCEEDED'
                                       AND l.TrangThaiMoi = 'REFUNDED' THEN 0 ELSE 1 END), 0)
FROM   dbo.s02_RefundLog_Payments AS l
LEFT JOIN @MucTieu AS m ON m.ID = l.PaymentID
WHERE  l.LogID > @LastLogID;

IF @AffectedRows = @ExpectedRows AND @LogRows = @AffectedRows
   AND @AffectedRows > 0 AND @OutsideRows = 0
BEGIN
    COMMIT TRANSACTION;
    SET @Decision = N'COMMIT';
END
ELSE
BEGIN
    ROLLBACK TRANSACTION;
    SET @Decision = N'ROLLBACK';
END;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT N'Câu 3' AS Buoc, @ExpectedRows AS ExpectedRows, @AffectedRows AS AffectedRows,
       @LogRows AS NewLogRows, @OutsideRows AS OutsideRows, @Decision AS Decision,
       @@TRANCOUNT AS TranCount, DB_NAME() AS CurrentDatabase, SYSDATETIME() AS RunAt;
GO

/* ---------- Nâng cao, không bắt buộc: câu 3 thiếu lọc trạng thái ----------
   Làm SAU câu 2 và TRƯỚC câu 3 đúng. Khối này luôn ROLLBACK.
   Bỏ dấu chú thích, thay điều kiện lấy đơn từ log câu 2 vào chỗ "…", chạy riêng khối này,
   rồi ghi thông báo lỗi (Msg …, tên ràng buộc) và giải thích vào s02_evidence.md.

BEGIN TRY
BEGIN TRANSACTION;
UPDATE p SET p.PaymentStatus = 'REFUNDED'
FROM   dbo.s02_Payments AS p
WHERE  …;   -- chỉ điều kiện đơn, CỐ Ý bỏ điều kiện trạng thái thanh toán
ROLLBACK TRANSACTION;
END TRY
BEGIN CATCH
    SELECT ERROR_NUMBER() AS Msg, ERROR_MESSAGE() AS ThongBao;
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
END CATCH;
SELECT @@TRANCOUNT AS TranCount;
*/

/* =====================================================================
   Câu 4. s02_Orders: PAID → REFUNDED cho đơn KHÔNG còn chi tiết PAID nào
          Nguồn: dbo.s02_RefundLog_OrderItems (log của câu 2)
          Log:   dbo.s02_RefundLog_Orders (OrderID, TrangThaiCu, TrangThaiMoi, LucGhi)
   ===================================================================== */
IF @@TRANCOUNT <> 0
    THROW 51313, N'Còn giao dịch mở. Kết thúc giao dịch trước khi làm câu 4.', 1;
DECLARE @MucTieu TABLE (ID INT NOT NULL PRIMARY KEY);
DECLARE @ExpectedRows INT, @AffectedRows INT, @LogRows INT, @OutsideRows INT,
        @LastLogID INT, @Decision NVARCHAR(10);

-- ① Tập mục tiêu: những đơn nào chuyển REFUNDED?
INSERT @MucTieu (ID)
SELECT o.OrderID
FROM   dbo.s02_Orders AS o
WHERE  1 = 0;   -- TODO câu 4: thay 1 = 0 bằng điều kiện (đơn lấy từ log câu 2; đơn còn chi tiết PAID khác thì sao?)

-- 1. SELECT trước: so số đơn trong log câu 2 với số đơn sẽ đổi
SELECT N'Câu 4 · xem trước' AS Buoc,
       (SELECT COUNT(DISTINCT OrderID) FROM dbo.s02_RefundLog_OrderItems) AS SoDonTrongLogCau2,
       (SELECT COUNT(*) FROM @MucTieu) AS SoDonSeDoi;
SELECT N'Câu 4 · trạng thái trong tập' AS Buoc, o.Status, COUNT(*) AS SoDong
FROM   @MucTieu AS m JOIN dbo.s02_Orders AS o ON o.OrderID = m.ID
GROUP BY o.Status;

-- 2. Đếm kỳ vọng
SELECT @ExpectedRows = COUNT(*) FROM @MucTieu;
SELECT @LastLogID = ISNULL(MAX(LogID), 0) FROM dbo.s02_RefundLog_Orders;

-- 3. Giao dịch + DML + OUTPUT
BEGIN TRY
BEGIN TRANSACTION;

UPDATE o
SET    o.Status = 'REFUNDED'
OUTPUT deleted.OrderID, deleted.Status, inserted.Status, SYSDATETIME()
INTO   dbo.s02_RefundLog_Orders (OrderID, TrangThaiCu, TrangThaiMoi, LucGhi)
FROM   dbo.s02_Orders AS o
WHERE  o.OrderID IN (SELECT ID FROM @MucTieu);
SET @AffectedRows = @@ROWCOUNT;

-- 4. Kiểm log mới: đúng tập mục tiêu, đúng PAID → REFUNDED
SELECT @LogRows = COUNT(*),
       @OutsideRows = ISNULL(SUM(CASE WHEN m.ID IS NOT NULL AND l.TrangThaiCu = 'PAID'
                                       AND l.TrangThaiMoi = 'REFUNDED' THEN 0 ELSE 1 END), 0)
FROM   dbo.s02_RefundLog_Orders AS l
LEFT JOIN @MucTieu AS m ON m.ID = l.OrderID
WHERE  l.LogID > @LastLogID;

IF @AffectedRows = @ExpectedRows AND @LogRows = @AffectedRows
   AND @AffectedRows > 0 AND @OutsideRows = 0
BEGIN
    COMMIT TRANSACTION;
    SET @Decision = N'COMMIT';
END
ELSE
BEGIN
    ROLLBACK TRANSACTION;
    SET @Decision = N'ROLLBACK';
END;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

SELECT N'Câu 4' AS Buoc, @ExpectedRows AS ExpectedRows, @AffectedRows AS AffectedRows,
       @LogRows AS NewLogRows, @OutsideRows AS OutsideRows, @Decision AS Decision,
       @@TRANCOUNT AS TranCount, DB_NAME() AS CurrentDatabase, SYSDATETIME() AS RunAt;
GO

/* ---------- Đối chiếu cuối B1 (cho sẵn) ----------
   Hai cách tính tiền hoàn phải bằng nhau và bằng đáp số A1.3. */
SELECT N'Đối chiếu B1' AS Buoc,
       (SELECT COUNT(*) FROM dbo.s02_RefundLog_Tickets)    AS LogVe,
       (SELECT COUNT(*) FROM dbo.s02_RefundLog_OrderItems) AS LogChiTietDon,
       (SELECT COUNT(*) FROM dbo.s02_RefundLog_Payments)   AS LogThanhToan,
       (SELECT COUNT(*) FROM dbo.s02_RefundLog_Orders)     AS LogDon,
       (SELECT SUM(oi.UnitPrice) FROM dbo.s02_RefundLog_OrderItems AS r
        JOIN dbo.OrderItems AS oi ON oi.OrderItemID = r.OrderItemID) AS TienTheoChiTietDon,
       (SELECT SUM(p.Amount) FROM dbo.s02_RefundLog_Payments AS r
        JOIN dbo.Payments AS p ON p.PaymentID = r.PaymentID)     AS TienTheoThanhToan,
       @@TRANCOUNT AS TranCount, SYSDATETIME() AS RunAt;
