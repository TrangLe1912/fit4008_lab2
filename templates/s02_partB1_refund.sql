/* =====================================================================
   FIT4008 Lab02 | Phần B1 — Hoàn vé suất 6 trên sandbox (4 câu, mỗi câu có OUTPUT)
   GitHub username: … · Repo cá nhân được cấp: …
   Họ tên: …  · MSSV: …  · Lớp: …  · GroupCode: Gxx  · Ngày chạy: …

   Luật:
   - Mọi DML chỉ trên bảng dbo.s02_*. Bảng gốc chỉ được ĐỌC.
   - Mỗi câu theo nghi thức 4 bước: SELECT trước → đếm kỳ vọng →
     BEGIN TRAN + DML + @@ROWCOUNT → kiểm sau rồi COMMIT hoặc ROLLBACK.
   - Mỗi câu UPDATE có OUTPUT … INTO bảng log tương ứng.
   - Câu sau lấy NGUỒN từ log của câu trước (không tính lại từ đầu).
   - Làm xong một câu: SELECT @@TRANCOUNT; phải là 0 rồi mới sang câu sau.
   Làm sai: chạy lại scripts/s02_1_setup_sandbox.sql để làm mới sandbox, rồi làm lại từ câu 1.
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
DECLARE @ExpectedRows INT, @AffectedRows INT, @LogRows INT,
        @LogRowsBefore INT, @LastLogID INT, @OutsideRows INT = NULL,
        @Decision NVARCHAR(10);
SELECT @LogRowsBefore = COUNT(*), @LastLogID = ISNULL(MAX(LogID), 0)
FROM dbo.s02_RefundLog_Tickets;

-- 1. SELECT trước: những vé nào? (xem vài dòng, kiểm điều kiện lọc)
-- TODO

-- 2. Đếm kỳ vọng (cùng điều kiện lọc với bước 1)
-- TODO: SELECT @ExpectedRows = COUNT(*) FROM …

-- 3. Giao dịch + DML + OUTPUT
BEGIN TRY
BEGIN TRANSACTION;

UPDATE t
SET    t.Status = 'CANCELLED'
OUTPUT deleted.TicketID, deleted.OrderItemID, deleted.Status, inserted.Status, SYSDATETIME()
INTO   dbo.s02_RefundLog_Tickets (TicketID, OrderItemID, TrangThaiCu, TrangThaiMoi, LucGhi)
FROM   dbo.s02_Tickets AS t
JOIN   dbo.SessionSeats AS ss ON ss.SessionSeatID = t.SessionSeatID
WHERE  1 = 0;   -- TODO: thay bằng điều kiện lọc đúng
SET @AffectedRows = @@ROWCOUNT;   -- ngay sau DML, không chen câu nào vào giữa

-- 4. Kiểm sau → quyết định
SELECT @LogRows = COUNT(*) - @LogRowsBefore FROM dbo.s02_RefundLog_Tickets;
-- TODO: SELECT @OutsideRows = COUNT(*) ... kiểm log có LogID > @LastLogID:
-- vé thuộc suất 6, trạng thái cũ VALID, mới CANCELLED và ID đúng tập mục tiêu.
-- Giữ NULL khi chưa kiểm; mẫu sẽ ROLLBACK cho đến khi hoàn thành kiểm này.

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
          Nguồn: dbo.s02_RefundLog_Tickets
          Log:   dbo.s02_RefundLog_OrderItems (OrderItemID, OrderID, UnitPrice, TrangThaiCu, TrangThaiMoi, LucGhi)
   Sau câu này: tính tổng tiền từ log chi tiết đơn, so với đáp số A1.3.
   ===================================================================== */
-- TODO: đủ 4 bước, kiểm đúng tập ID và trạng thái; TRY/CATCH và rollback khi lỗi như câu 1


/* =====================================================================
   Câu 3. s02_Payments: SUCCEEDED → REFUNDED cho các đơn có chi tiết vừa hoàn
          Nguồn: dbo.s02_RefundLog_OrderItems
          Log:   dbo.s02_RefundLog_Payments (PaymentID, OrderID, Amount, TrangThaiCu, TrangThaiMoi, LucGhi)
   Tùy chọn, thử riêng sau câu 2 và trước câu 3 đúng (luôn ROLLBACK): bỏ điều kiện PaymentStatus = 'SUCCEEDED'.
   Ghi lại thông báo lỗi và tên ràng buộc vào s02_evidence.md, giải thích vì sao bị chặn.
   ===================================================================== */
-- TODO tùy chọn: thử thiếu lọc trong TRY/CATCH; ghi Msg và constraint.
-- Trong CATCH: IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
-- Không chèn thử nghiệm lỗi vào giao dịch của câu 3 đúng.

-- TODO: câu đúng, đủ 4 bước


/* =====================================================================
   Câu 4. s02_Orders: PAID → REFUNDED cho đơn KHÔNG còn chi tiết PAID nào
          Nguồn: dbo.s02_RefundLog_OrderItems (hoặc s02_RefundLog_Payments)
          Log:   dbo.s02_RefundLog_Orders (OrderID, TrangThaiCu, TrangThaiMoi, LucGhi)
          Gợi ý: NOT EXISTS chi tiết đơn còn PAID trong dbo.s02_OrderItems.
   ===================================================================== */
-- TODO: đủ 4 bước, kiểm đúng tập ID và trạng thái; TRY/CATCH và rollback khi lỗi


/* ---------- Đối chiếu cuối B1 ---------- */
-- TODO: số dòng của 4 bảng log; tiền từ log chi tiết đơn và từ log thanh toán; SELECT @@TRANCOUNT;
