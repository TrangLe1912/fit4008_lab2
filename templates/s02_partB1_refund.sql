/* =====================================================================
   FIT4008 Lab02 | Phần B1 — Hoàn vé suất 6 trên sandbox (4 câu, mỗi câu có OUTPUT)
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
SELECT DB_NAME() AS CurrentDatabase;
GO

/* =====================================================================
   Câu 1. s02_Tickets: VALID → CANCELLED cho vé của suất 6
          Log: dbo.s02_RefundLog_Tickets (TicketID, OrderItemID, TrangThaiCu, TrangThaiMoi, LucGhi)
   ===================================================================== */
DECLARE @ExpectedRows INT, @AffectedRows INT, @LogRows INT;

-- 1. SELECT trước: những vé nào? (xem vài dòng, kiểm điều kiện lọc)
-- TODO

-- 2. Đếm kỳ vọng (cùng điều kiện lọc với bước 1)
-- TODO: SELECT @ExpectedRows = COUNT(*) FROM …

-- 3. Giao dịch + DML + OUTPUT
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
SELECT @LogRows = COUNT(*) FROM dbo.s02_RefundLog_Tickets;

IF @AffectedRows = @ExpectedRows AND @LogRows = @AffectedRows AND @AffectedRows > 0
    COMMIT TRANSACTION;
ELSE
    ROLLBACK TRANSACTION;

SELECT N'Câu 1' AS Buoc, @ExpectedRows AS ExpectedRows, @AffectedRows AS AffectedRows,
       @LogRows AS LogRows, @@TRANCOUNT AS TranCount;
GO

/* =====================================================================
   Câu 2. s02_OrderItems: PAID → REFUNDED cho chi tiết đơn của các vé vừa hủy
          Nguồn: dbo.s02_RefundLog_Tickets
          Log:   dbo.s02_RefundLog_OrderItems (OrderItemID, OrderID, UnitPrice, TrangThaiCu, TrangThaiMoi, LucGhi)
   Sau câu này: tính tổng tiền từ log chi tiết đơn, so với đáp số A1.3.
   ===================================================================== */
-- TODO: đủ 4 bước như câu 1


/* =====================================================================
   Câu 3. s02_Payments: SUCCEEDED → REFUNDED cho các đơn có chi tiết vừa hoàn
          Nguồn: dbo.s02_RefundLog_OrderItems
          Log:   dbo.s02_RefundLog_Payments (PaymentID, OrderID, Amount, TrangThaiCu, TrangThaiMoi, LucGhi)
   Thử trước (trong giao dịch, rồi ROLLBACK): bỏ điều kiện PaymentStatus = 'SUCCEEDED'.
   Ghi lại thông báo lỗi và tên ràng buộc vào s02_evidence.md, giải thích vì sao bị chặn.
   ===================================================================== */
-- TODO: thử nghiệm thiếu lọc (ghi Msg …)

-- TODO: câu đúng, đủ 4 bước


/* =====================================================================
   Câu 4. s02_Orders: PAID → REFUNDED cho đơn KHÔNG còn chi tiết PAID nào
          Nguồn: dbo.s02_RefundLog_OrderItems (hoặc s02_RefundLog_Payments)
          Log:   dbo.s02_RefundLog_Orders (OrderID, TrangThaiCu, TrangThaiMoi, LucGhi)
          Gợi ý: NOT EXISTS chi tiết đơn còn PAID trong dbo.s02_OrderItems.
   ===================================================================== */
-- TODO: đủ 4 bước


/* ---------- Đối chiếu cuối B1 ---------- */
-- TODO: số dòng của 4 bảng log; tiền từ log chi tiết đơn và từ log thanh toán; SELECT @@TRANCOUNT;
