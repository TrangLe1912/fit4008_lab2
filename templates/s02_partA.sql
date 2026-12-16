/* =====================================================================
   FIT4008 Lab02 | Phần A — Truy vấn nhiều bảng, đóng R03, window functions
   GitHub username: … · Repo cá nhân được cấp: …
   Họ tên: …  · MSSV: …  · Lớp: …  · GroupCode: Gxx
   Ngày chạy: …  · Máy: máy thực hành của tôi (localhost)

   Chỉ ĐỌC dữ liệu (SELECT). Riêng khối cuối ghi đáp số vào dbo.s02_Answers
   để s02_3_self_check.sql chấm PASS/FAIL.
   Trước mỗi câu: ghi dự đoán cá nhân vào s02_partA.md, rồi mới chạy.

   BẮT BUỘC (8 câu, làm ở nhà trước Buổi 3): A1.1–A1.6, A2, A3.3.
   NÂNG CAO (không bắt buộc): A3.1, A3.2. Chưa làm thì để trống đáp số; K2 sẽ báo hai câu này chưa đúng.
   ===================================================================== */
USE EventPassDB_Core;
GO
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;
SELECT DB_NAME() AS CurrentDatabase;   -- phải là EventPassDB_Core
GO

/* ---------- A1.1 Vé VALID của suất 6, chia theo hạng vé ----------
   Gợi ý: Tickets → SessionSeats → TicketTypes. Hạng vé thuộc một sự kiện:
   nối TicketTypes theo CẢ TicketTypeID và EventID. Nhớ lọc Status. */
-- TODO


/* ---------- A1.2 Số đơn và số khách bị ảnh hưởng ----------
   Đếm theo khóa: COUNT(DISTINCT …), không đếm dòng sau JOIN. */
-- TODO


/* ---------- A1.3 Tổng tiền hoàn, làm theo HAI cách ----------
   Cách 1: cộng UnitPrice (mỗi dòng là một vé, không có Quantity) của chi tiết đơn ứng với các vé VALID suất 6.
   Cách 2: cộng Payments.Amount có PaymentStatus = 'SUCCEEDED' của các đơn đó
           (dùng EXISTS hoặc IN, không JOIN thẳng vào Payments). Hai số phải bằng nhau. */
-- TODO cách 1

-- TODO cách 2


/* ---------- A1.4 Khách suất 6 có vé VALID ở suất khác; riêng suất 7 ----------
   Dùng CTE cho tập "khách suất 6", rồi EXISTS. So với cách JOIN: bao nhiêu dòng? */
-- TODO


/* ---------- A1.5 Khách chưa có đơn nào ---------- (NOT EXISTS) */
-- TODO


/* ---------- A1.6 Đơn suất 6 có hơn một lần thanh toán ----------
   Đếm số đơn; rồi đếm số dòng khi JOIN chi tiết đơn với Payments để thấy vì sao tổng tiền bị đội lên. */
-- TODO


/* ---------- A2 Đóng R03: dòng SessionSeats lệch suất – sự kiện – địa điểm ----------
   Viết MỘT truy vấn NOT EXISTS phát hiện dòng mà:
     (SessionID, EventID, VenueID) không có trong EventSessions, HOẶC
     (SeatID, VenueID) không có trong Seats, HOẶC
     (TicketTypeID, EventID) không có trong TicketTypes.
   Chạy trên dbo.SessionSeats rồi trên dbo.s02_SessionSeats_NoFK. Giải thích vì sao hai số khác nhau. */
-- TODO trên dbo.SessionSeats

-- TODO trên dbo.s02_SessionSeats_NoFK


/* ---------- [NÂNG CAO] A3.1 Xếp hạng khách suất 6 theo tiền hoàn ----------
   Lọc "top 8" bằng ROW_NUMBER và bằng RANK. Window function không đặt trong WHERE được:
   tính tổng tiền theo khách trong CTE rồi xếp hạng/lọc ở ngoài.
   ROW_NUMBER: ORDER BY TienHoan DESC, CustomerID.
   RANK: chỉ ORDER BY TienHoan DESC để giữ đồng hạng. */
-- TODO


/* ---------- [NÂNG CAO] A3.2 Quỹ hoàn 300 triệu, hoàn theo thứ tự đơn đặt trước ----------
   SUM(…) OVER (ORDER BY CreatedAt, OrderID ROWS UNBOUNDED PRECEDING). Bao nhiêu đơn hoàn được? Lũy kế tại đơn cuối? */
-- TODO


/* ---------- A3.3 Đơn thứ mấy của khách ----------
   ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY CreatedAt, OrderID) trên TOÀN BỘ dbo.Orders.
   Số đơn nhiều nhất của một khách là bao nhiêu, của khách nào? Bao nhiêu khách có từ 2 đơn? */
-- TODO


/* ---------- Tự học (không chấm): báo cáo theo hạng vé ---------- */


/* =====================================================================
   GHI ĐÁP SỐ để self-check chấm. Chỉ ghi số, ngăn cách bằng dấu ; theo thứ tự
   trong ngoặc. Dấu chấm/phẩy phân cách hàng nghìn được bỏ qua khi chấm.
   Sửa lại và chạy lại khối này bao nhiêu lần cũng được.
   ===================================================================== */
IF @@TRANCOUNT <> 0
    THROW 51300, N'Còn giao dịch mở. Kết thúc giao dịch trước khi ghi đáp số.', 1;
BEGIN TRY
BEGIN TRANSACTION;

DELETE FROM dbo.s02_Answers;

INSERT INTO dbo.s02_Answers (QuestionID, Answer) VALUES
    ('A1.1', N''),   -- VIP;STANDARD;ECONOMY
    ('A1.2', N''),   -- SoDon;SoKhach
    ('A1.3', N''),   -- SoTien (một số, hai cách phải ra cùng số này)
    ('A1.4', N''),   -- SuatKhac;Suat7
    ('A1.5', N''),   -- SoKhach
    ('A1.6', N''),   -- SoDon;SoDongJoin
    ('A2',   N''),   -- Core;NoFK
    ('A3.1', N''),   -- RowNumber;Rank      (nâng cao, có thể để trống)
    ('A3.2', N''),   -- SoDon;LuyKe         (nâng cao, có thể để trống)
    ('A3.3', N'');   -- SoDonMax;CustomerID;SoKhach

DECLARE @RowsInserted INT = @@ROWCOUNT;
IF @RowsInserted <> 10
    THROW 51301, N'Khối ghi đáp số phải có đủ 10 câu.', 1;
COMMIT TRANSACTION;
SELECT @RowsInserted AS RowsInserted, @@TRANCOUNT AS TranCount,
       DB_NAME() AS CurrentDatabase, SYSDATETIME() AS RunAt;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
