/* FIT4008 Lab01: dòng USE bên dưới được thêm để chạy đúng CSDL trong VS Code.
   Phần còn lại giữ nguyên bản EventPassDB Teaching Edition. */
USE EventPassDB_Core;
GO
/* =====================================================================
   EventPassDB – Teaching Edition | 99_verify.sql
   Kiểm tra cấu trúc và bất biến dữ liệu, in PASS/FAIL cho từng mục.
   Chạy trong EventPassDB_Core hoặc EventPassDB_Benchmark ngay sau khi
   nạp dữ liệu. Chỉ đọc, không thay đổi dữ liệu.

   S.. = cấu trúc (luôn phải PASS).
   D.. = bất biến của DỮ LIỆU GỐC. Sau các bài lab (hoàn vé một phần,
         quét vé thử, đổi trạng thái...) một số mục D có thể FAIL hợp lệ;
         khi đó chạy lại 01 + 02 (hoặc 01 + 03) để về trạng thái gốc.
   B.. = dữ liệu có đủ điều kiện cho sự cố/lab của từng buổi.
         Tự nhận biết CSDL: Core (B1–B3, B5–B9) hay Benchmark (B4).
   T1  = mốc thời gian còn hợp lệ so với ngày hiện tại; nếu FAIL vì đã
         qua nhiều tuần kể từ lần nạp, chạy lại 01 + 02 để dời ngày.
   ===================================================================== */
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;

IF OBJECT_ID(N'dbo.Tickets', N'U') IS NULL
BEGIN
    RAISERROR(N'Không thấy bảng EventPassDB trong CSDL hiện tại. Kiểm tra lệnh USE.', 16, 1);
    RETURN;
END;

DECLARE @R TABLE (CheckID VARCHAR(5) NOT NULL PRIMARY KEY, Area NVARCHAR(20) NOT NULL,
                  Description NVARCHAR(200) NOT NULL, Violations BIGINT NOT NULL);

/* ---------------- Cấu trúc ---------------- */
INSERT INTO @R (CheckID, Area, Description, Violations)
SELECT 'S01', N'Cấu trúc', N'Đủ 14 bảng của EventPassDB', 14 - COUNT_BIG(*)
FROM sys.tables
WHERE schema_id = SCHEMA_ID(N'dbo')
  AND name IN (N'Organizers', N'Venues', N'Seats', N'Events', N'EventSessions', N'TicketTypes', N'Customers',
               N'SessionSeats', N'Orders', N'OrderItems', N'Payments', N'Tickets', N'TicketScans', N'AuditLogs');

INSERT INTO @R (CheckID, Area, Description, Violations)
SELECT 'S02', N'Cấu trúc', N'Có ít nhất 15 khóa ngoại, tất cả đang bật và được tin cậy (trusted)',
       CASE WHEN COUNT_BIG(*) < 15 THEN 15 - COUNT_BIG(*) ELSE 0 END
     + ISNULL(SUM(CASE WHEN fk.is_disabled = 1 OR fk.is_not_trusted = 1 THEN 1 ELSE 0 END), 0)
FROM sys.foreign_keys AS fk
WHERE fk.parent_object_id IN (OBJECT_ID(N'dbo.Seats'), OBJECT_ID(N'dbo.Events'), OBJECT_ID(N'dbo.EventSessions'),
                              OBJECT_ID(N'dbo.TicketTypes'), OBJECT_ID(N'dbo.SessionSeats'), OBJECT_ID(N'dbo.Orders'),
                              OBJECT_ID(N'dbo.OrderItems'), OBJECT_ID(N'dbo.Payments'), OBJECT_ID(N'dbo.Tickets'),
                              OBJECT_ID(N'dbo.TicketScans'));

INSERT INTO @R (CheckID, Area, Description, Violations)
SELECT 'S03', N'Cấu trúc', N'Có ít nhất 19 ràng buộc CHECK, tất cả đang bật và được tin cậy',
       CASE WHEN COUNT_BIG(*) < 19 THEN 19 - COUNT_BIG(*) ELSE 0 END
     + ISNULL(SUM(CASE WHEN cc.is_disabled = 1 OR cc.is_not_trusted = 1 THEN 1 ELSE 0 END), 0)
FROM sys.check_constraints AS cc
WHERE cc.schema_id = SCHEMA_ID(N'dbo');

INSERT INTO @R (CheckID, Area, Description, Violations)
SELECT 'S04', N'Cấu trúc', N'Có 3 filtered unique index: UX_OrderItems_ActiveSeat, UX_Payments_TransactionRef, UX_Tickets_ValidSeat',
       3 - COUNT_BIG(*)
FROM sys.indexes
WHERE name IN (N'UX_OrderItems_ActiveSeat', N'UX_Payments_TransactionRef', N'UX_Tickets_ValidSeat')
  AND is_unique = 1 AND has_filter = 1;

INSERT INTO @R (CheckID, Area, Description, Violations)
SELECT 'S05', N'Cấu trúc', N'Có kiểu bảng dbo.SeatIdList (truyền danh sách ghế cho procedure)',
       CASE WHEN TYPE_ID(N'dbo.SeatIdList') IS NULL THEN 1 ELSE 0 END;

/* ---------------- Bất biến dữ liệu gốc ---------------- */
WITH a AS (
    SELECT SessionSeatID,
           SUM(CASE WHEN Status = 'PAID' THEN 1 ELSE 0 END) AS NPaid,
           SUM(CASE WHEN Status = 'RESERVED' THEN 1 ELSE 0 END) AS NRes
    FROM dbo.OrderItems
    GROUP BY SessionSeatID)
INSERT INTO @R (CheckID, Area, Description, Violations)
SELECT 'D01', N'Ghế', N'Ghế SOLD có đúng 1 chi tiết đơn PAID; ghế chưa SOLD không có chi tiết PAID', COUNT_BIG(*)
FROM dbo.SessionSeats AS ss
LEFT JOIN a ON a.SessionSeatID = ss.SessionSeatID
WHERE (ss.Status = 'SOLD' AND (ISNULL(a.NPaid, 0) <> 1 OR ISNULL(a.NRes, 0) <> 0))
   OR (ss.Status <> 'SOLD' AND ISNULL(a.NPaid, 0) > 0);

WITH r AS (
    SELECT oi.SessionSeatID, COUNT_BIG(*) AS N, MIN(o.CustomerID) AS CustomerID
    FROM dbo.OrderItems AS oi
    JOIN dbo.Orders AS o ON o.OrderID = oi.OrderID
    WHERE oi.Status = 'RESERVED'
    GROUP BY oi.SessionSeatID)
INSERT INTO @R (CheckID, Area, Description, Violations)
SELECT 'D02', N'Ghế', N'Ghế ON_HOLD có đúng 1 chi tiết RESERVED của chính khách đang giữ; chi tiết RESERVED chỉ trên ghế ON_HOLD',
       (SELECT COUNT_BIG(*) FROM dbo.SessionSeats AS ss LEFT JOIN r ON r.SessionSeatID = ss.SessionSeatID
        WHERE ss.Status = 'ON_HOLD' AND (r.N IS NULL OR r.N <> 1 OR r.CustomerID <> ss.HoldByCustomerID))
     + (SELECT COUNT_BIG(*) FROM r JOIN dbo.SessionSeats AS ss ON ss.SessionSeatID = r.SessionSeatID
        WHERE ss.Status <> 'ON_HOLD');

WITH p AS (
    SELECT OrderID, SUM(Amount) AS Amount FROM dbo.Payments WHERE PaymentStatus = 'SUCCEEDED' GROUP BY OrderID),
i AS (
    SELECT OrderID, SUM(UnitPrice) AS Amount FROM dbo.OrderItems WHERE Status = 'PAID' GROUP BY OrderID)
INSERT INTO @R (CheckID, Area, Description, Violations)
SELECT 'D03', N'Thanh toán', N'Đơn PAID: tổng thanh toán SUCCEEDED = tổng UnitPrice; đơn khác PAID không có thanh toán SUCCEEDED',
       COUNT_BIG(*)
FROM dbo.Orders AS o
LEFT JOIN p ON p.OrderID = o.OrderID
LEFT JOIN i ON i.OrderID = o.OrderID
WHERE (o.Status = 'PAID' AND (p.Amount IS NULL OR i.Amount IS NULL OR p.Amount <> i.Amount))
   OR (o.Status <> 'PAID' AND p.Amount IS NOT NULL);

INSERT INTO @R (CheckID, Area, Description, Violations)
SELECT 'D04', N'Đơn hàng', N'Mỗi đơn có ít nhất 1 chi tiết; trạng thái chi tiết khớp trạng thái đơn (PENDING ↔ RESERVED)', COUNT_BIG(*)
FROM dbo.Orders AS o
WHERE NOT EXISTS (SELECT 1 FROM dbo.OrderItems AS oi WHERE oi.OrderID = o.OrderID)
   OR EXISTS (SELECT 1 FROM dbo.OrderItems AS oi
              WHERE oi.OrderID = o.OrderID
                AND oi.Status <> CASE o.Status WHEN 'PENDING' THEN 'RESERVED' ELSE o.Status END);

INSERT INTO @R (CheckID, Area, Description, Violations)
SELECT 'D05', N'Vé', N'Chi tiết PAID có 1 vé VALID/USED; REFUNDED có 1 vé CANCELLED; RESERVED/CANCELLED không có vé', COUNT_BIG(*)
FROM dbo.OrderItems AS oi
LEFT JOIN dbo.Tickets AS t ON t.OrderItemID = oi.OrderItemID
WHERE (oi.Status = 'PAID' AND (t.TicketID IS NULL OR t.Status NOT IN ('VALID', 'USED')))
   OR (oi.Status = 'REFUNDED' AND (t.TicketID IS NULL OR t.Status <> 'CANCELLED'))
   OR (oi.Status IN ('RESERVED', 'CANCELLED') AND t.TicketID IS NOT NULL);

WITH a AS (
    SELECT TicketID,
           SUM(CASE WHEN Result = 'ACCEPTED' THEN 1 ELSE 0 END) AS NAcc,
           SUM(CASE WHEN Result = 'DUPLICATE' THEN 1 ELSE 0 END) AS NDup,
           SUM(CASE WHEN Result = 'INVALID' THEN 1 ELSE 0 END) AS NInv
    FROM dbo.TicketScans
    GROUP BY TicketID)
INSERT INTO @R (CheckID, Area, Description, Violations)
SELECT 'D06', N'Quét vé', N'Vé USED có đúng 1 lượt ACCEPTED; DUPLICATE chỉ trên vé USED; INVALID chỉ trên vé CANCELLED', COUNT_BIG(*)
FROM dbo.Tickets AS t
LEFT JOIN a ON a.TicketID = t.TicketID
WHERE (t.Status = 'USED' AND ISNULL(a.NAcc, 0) <> 1)
   OR (t.Status <> 'USED' AND ISNULL(a.NAcc, 0) + ISNULL(a.NDup, 0) > 0)
   OR (t.Status <> 'CANCELLED' AND ISNULL(a.NInv, 0) > 0);

INSERT INTO @R (CheckID, Area, Description, Violations)
SELECT 'D07', N'Thời gian', N'Đơn được tạo trước giờ diễn của mọi ghế trong đơn', COUNT_BIG(*)
FROM dbo.OrderItems AS oi
JOIN dbo.Orders AS o ON o.OrderID = oi.OrderID
JOIN dbo.SessionSeats AS ss ON ss.SessionSeatID = oi.SessionSeatID
JOIN dbo.EventSessions AS es ON es.SessionID = ss.SessionID
WHERE o.CreatedAt >= es.StartAt;

INSERT INTO @R (CheckID, Area, Description, Violations)
SELECT 'D08', N'Thời gian', N'Thời điểm thanh toán và phát hành vé không sớm hơn thời điểm tạo đơn',
       (SELECT COUNT_BIG(*) FROM dbo.Payments AS p JOIN dbo.Orders AS o ON o.OrderID = p.OrderID
        WHERE p.PaidAt < o.CreatedAt)
     + (SELECT COUNT_BIG(*) FROM dbo.Tickets AS t
        JOIN dbo.OrderItems AS oi ON oi.OrderItemID = t.OrderItemID
        JOIN dbo.Orders AS o ON o.OrderID = oi.OrderID
        WHERE t.IssuedAt < o.CreatedAt);

/* ---------------- Sẵn sàng cho từng buổi ---------------- */
DECLARE @Profile VARCHAR(10) = CASE WHEN (SELECT COUNT_BIG(*) FROM dbo.Orders) >= 50000 THEN 'BENCHMARK' ELSE 'CORE' END;
DECLARE @Now DATETIME2(0) = SYSDATETIME();

IF @Profile = 'CORE'
BEGIN
    INSERT INTO @R (CheckID, Area, Description, Violations)
    SELECT 'B1', N'Buổi 1', N'Có ghế VIP của suất đang bán (sự cố "tăng 10% giá VIP", bài DML an toàn)',
           CASE WHEN EXISTS (SELECT 1 FROM dbo.SessionSeats AS ss
                             JOIN dbo.Seats AS st ON st.SeatID = ss.SeatID
                             JOIN dbo.EventSessions AS es ON es.SessionID = ss.SessionID
                             WHERE st.Section = 'VIP' AND es.Status = 'ON_SALE') THEN 0 ELSE 1 END;

    INSERT INTO @R (CheckID, Area, Description, Violations)
    SELECT 'B2', N'Buổi 2', N'Có suất đang bán với ít nhất 500 vé VALID (hoàn vé hàng loạt theo tập hợp)',
           CASE WHEN EXISTS (SELECT ss.SessionID
                             FROM dbo.Tickets AS t
                             JOIN dbo.SessionSeats AS ss ON ss.SessionSeatID = t.SessionSeatID
                             JOIN dbo.EventSessions AS es ON es.SessionID = ss.SessionID
                             WHERE t.Status = 'VALID' AND es.Status = 'ON_SALE'
                             GROUP BY ss.SessionID
                             HAVING COUNT_BIG(*) >= 500) THEN 0 ELSE 1 END;

    INSERT INTO @R (CheckID, Area, Description, Violations)
    SELECT 'B3', N'Buổi 3', N'Có sự kiện DRAFT, PUBLISHED, COMPLETED và dữ liệu nhạy cảm (SĐT, ngày sinh, 4 số cuối thẻ)',
           CASE WHEN EXISTS (SELECT 1 FROM dbo.Events WHERE Status = 'DRAFT') THEN 0 ELSE 1 END
         + CASE WHEN EXISTS (SELECT 1 FROM dbo.Events WHERE Status = 'PUBLISHED') THEN 0 ELSE 1 END
         + CASE WHEN EXISTS (SELECT 1 FROM dbo.Events WHERE Status = 'COMPLETED') THEN 0 ELSE 1 END
         + CASE WHEN EXISTS (SELECT 1 FROM dbo.Customers WHERE Phone IS NOT NULL AND DateOfBirth IS NOT NULL) THEN 0 ELSE 1 END
         + CASE WHEN EXISTS (SELECT 1 FROM dbo.Payments WHERE CardLast4 IS NOT NULL) THEN 0 ELSE 1 END;

    INSERT INTO @R (CheckID, Area, Description, Violations)
    SELECT 'B5', N'Buổi 5', N'Có kiểu dbo.SeatIdList và ghế ON_HOLD đã quá hạn để procedure dọn',
           CASE WHEN TYPE_ID(N'dbo.SeatIdList') IS NULL THEN 1 ELSE 0 END
         + CASE WHEN EXISTS (SELECT 1 FROM dbo.SessionSeats WHERE Status = 'ON_HOLD' AND HoldUntil < @Now) THEN 0 ELSE 1 END;

    INSERT INTO @R (CheckID, Area, Description, Violations)
    SELECT 'B6', N'Buổi 6', N'Có nhóm ≥100 ghế cùng suất cùng hạng (UPDATE đa dòng) và có lượt quét DUPLICATE, INVALID',
           CASE WHEN EXISTS (SELECT SessionID, TicketTypeID FROM dbo.SessionSeats
                             GROUP BY SessionID, TicketTypeID HAVING COUNT_BIG(*) >= 100) THEN 0 ELSE 1 END
         + CASE WHEN EXISTS (SELECT 1 FROM dbo.TicketScans WHERE Result = 'DUPLICATE') THEN 0 ELSE 1 END
         + CASE WHEN EXISTS (SELECT 1 FROM dbo.TicketScans WHERE Result = 'INVALID') THEN 0 ELSE 1 END;

    INSERT INTO @R (CheckID, Area, Description, Violations)
    SELECT 'B7', N'Buổi 7', N'Có suất tương lai với ≥20 ghế VIP còn trống và chưa bán ghế VIP nào (đêm mở bán)',
           CASE WHEN EXISTS (
                SELECT 1
                FROM dbo.EventSessions AS es
                WHERE es.StartAt > @Now
                  AND (SELECT COUNT_BIG(*) FROM dbo.SessionSeats AS ss JOIN dbo.Seats AS st ON st.SeatID = ss.SeatID
                       WHERE ss.SessionID = es.SessionID AND st.Section = 'VIP' AND ss.Status = 'AVAILABLE') >= 20
                  AND NOT EXISTS (SELECT 1 FROM dbo.SessionSeats AS ss JOIN dbo.Seats AS st ON st.SeatID = ss.SeatID
                                  WHERE ss.SessionID = es.SessionID AND st.Section = 'VIP' AND ss.Status <> 'AVAILABLE'))
                THEN 0 ELSE 1 END;

    INSERT INTO @R (CheckID, Area, Description, Violations)
    SELECT 'B8', N'Buổi 8', N'CSDL ở RECOVERY FULL và có suất tương lai có vé VALID chưa bị quét (sự cố xóa nhầm không vướng FK)',
           CASE WHEN (SELECT recovery_model_desc FROM sys.databases WHERE database_id = DB_ID()) = 'FULL' THEN 0 ELSE 1 END
         + CASE WHEN EXISTS (
                SELECT 1
                FROM dbo.EventSessions AS es
                WHERE es.StartAt > @Now
                  AND EXISTS (SELECT 1 FROM dbo.Tickets AS t JOIN dbo.SessionSeats AS ss ON ss.SessionSeatID = t.SessionSeatID
                              WHERE ss.SessionID = es.SessionID AND t.Status = 'VALID')
                  AND NOT EXISTS (SELECT 1 FROM dbo.TicketScans AS sc
                                  JOIN dbo.Tickets AS t ON t.TicketID = sc.TicketID
                                  JOIN dbo.SessionSeats AS ss ON ss.SessionSeatID = t.SessionSeatID
                                  WHERE ss.SessionID = es.SessionID))
                THEN 0 ELSE 1 END;

    INSERT INTO @R (CheckID, Area, Description, Violations)
    SELECT 'B9', N'Buổi 9', N'Có suất chiều (trước 18:00) đang bán; chưa có hạng vé STUDENT (để dành cho yêu cầu thay đổi)',
           CASE WHEN EXISTS (SELECT 1 FROM dbo.EventSessions WHERE Status = 'ON_SALE' AND DATEPART(HOUR, StartAt) < 18) THEN 0 ELSE 1 END
         + CASE WHEN EXISTS (SELECT 1 FROM dbo.TicketTypes WHERE TypeName = N'STUDENT') THEN 1 ELSE 0 END;
END
ELSE
BEGIN
    INSERT INTO @R (CheckID, Area, Description, Violations)
    SELECT 'B4', N'Buổi 4', N'Benchmark đủ lớn: ≥100.000 đơn, ≥200.000 chi tiết đơn, có khách ≥100 đơn (dữ liệu lệch)',
           CASE WHEN (SELECT COUNT_BIG(*) FROM dbo.Orders) >= 100000 THEN 0 ELSE 1 END
         + CASE WHEN (SELECT COUNT_BIG(*) FROM dbo.OrderItems) >= 200000 THEN 0 ELSE 1 END
         + CASE WHEN EXISTS (SELECT CustomerID FROM dbo.Orders GROUP BY CustomerID HAVING COUNT_BIG(*) >= 100) THEN 0 ELSE 1 END;

    INSERT INTO @R (CheckID, Area, Description, Violations)
    SELECT 'B4X', N'Buổi 4', N'Chưa có nonclustered index ngoài thiết kế (FAIL = đã có index do người dùng tạo; reset trước buổi 4)',
           COUNT_BIG(*)
    FROM sys.indexes AS i
    JOIN sys.tables AS tb ON tb.object_id = i.object_id
    WHERE tb.schema_id = SCHEMA_ID(N'dbo')
      AND i.type_desc = 'NONCLUSTERED'
      AND i.is_primary_key = 0
      AND i.is_unique_constraint = 0
      AND i.name NOT IN (N'UX_OrderItems_ActiveSeat', N'UX_Payments_TransactionRef', N'UX_Tickets_ValidSeat');
END;

INSERT INTO @R (CheckID, Area, Description, Violations)
SELECT 'T1', N'Thời gian', N'Mốc thời gian còn hợp lệ: suất ON_SALE ở tương lai, suất COMPLETED ở quá khứ (FAIL: nạp lại để dời ngày)',
       COUNT_BIG(*)
FROM dbo.EventSessions
WHERE (Status = 'ON_SALE' AND StartAt <= @Now)
   OR (Status = 'COMPLETED' AND StartAt > @Now);

/* ---------------- Kết quả ---------------- */
SELECT CheckID, Area, Description, Violations,
       CASE WHEN Violations = 0 THEN 'PASS' ELSE 'FAIL' END AS Result
FROM @R
ORDER BY CheckID;

DECLARE @pass INT = (SELECT COUNT(*) FROM @R WHERE Violations = 0),
        @total INT = (SELECT COUNT(*) FROM @R);
RAISERROR(N'EventPassDB verify (%s): %d/%d mục PASS.', 0, 1, @Profile, @pass, @total) WITH NOWAIT;

/* Thông tin tham khảo (không chấm PASS/FAIL) */
SELECT es.SessionID, e.EventName, es.StartAt, es.Status AS SessionStatus,
       SUM(CASE WHEN ss.Status = 'AVAILABLE' THEN 1 ELSE 0 END) AS Available,
       SUM(CASE WHEN ss.Status = 'ON_HOLD' THEN 1 ELSE 0 END)   AS OnHold,
       SUM(CASE WHEN ss.Status = 'SOLD' THEN 1 ELSE 0 END)      AS Sold
FROM dbo.EventSessions AS es
JOIN dbo.Events AS e ON e.EventID = es.EventID
LEFT JOIN dbo.SessionSeats AS ss ON ss.SessionID = es.SessionID
GROUP BY es.SessionID, e.EventName, es.StartAt, es.Status
ORDER BY es.SessionID;
