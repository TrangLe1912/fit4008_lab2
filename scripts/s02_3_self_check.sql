/* =====================================================================
   FIT4008 Lab02 | s02_3_self_check.sql — Tự kiểm tra (PASS/FAIL)
   Dùng ở: sau mỗi phần (A, B1, B2) và bất cứ lúc nào bạn muốn biết
   sandbox đang ở trạng thái nào. Chỉ ĐỌC, không sửa gì.

   K1  Đủ 14 bảng nguồn và Staging_CustomerImport không đổi kể từ s02_1
       (SHA-256 dữ liệu đầy đủ cột, thứ tự theo khóa chính).
   K2  Phần A: đáp số bạn ghi trong dbo.s02_Answers (so bằng mã băm,
       script không chứa đáp số dạng đọc được).
   K3  Phần B1: bốn câu cập nhật theo tập hợp trên s02_* và bốn bảng log.
   K4  Phần B2: bảng lỗi, dữ liệu đã nhập và phép cân.
   K5  Cửa sổ truy vấn này không còn giao dịch mở (@@TRANCOUNT = 0).
       Chỉ có ý nghĩa khi chạy self-check trong CÙNG cửa sổ đã chạy DML.

   Kết quả: bảng tổng hợp K1–K5, sau đó là bảng chi tiết của từng phần.
   ===================================================================== */
USE EventPassDB_Core;
GO
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

DECLARE @OpenTran INT = @@TRANCOUNT;   -- đọc trước mọi câu lệnh khác

IF OBJECT_ID(N'dbo.s02_LabConfig', N'U') IS NULL OR OBJECT_ID(N'dbo.s02_SourceBaseline', N'U') IS NULL
    THROW 51200, N'Chưa có sandbox Lab02. Chạy scripts/s02_1_setup_sandbox.sql trước.', 1;

DECLARE @GroupCode sysname = (SELECT GroupCode FROM dbo.s02_LabConfig WHERE ConfigID = 1);
DECLARE @SetupAt DATETIME2(0) = (SELECT SetupAt FROM dbo.s02_LabConfig WHERE ConfigID = 1);

IF @GroupCode IS NULL
    THROW 51201, N'Chưa có mã nhóm. Chạy scripts/s02_1_setup_sandbox.sql trước.', 1;

/* ================= K1: bảng nguồn ================= */
DECLARE @SrcDiff INT, @SrcList NVARCHAR(MAX);

SELECT @SrcDiff = COUNT(*),
       @SrcList = STRING_AGG(CAST(COALESCE(v.ObjectName, b.ObjectName) AS NVARCHAR(MAX)), N', ')
FROM dbo.s02_SourceBaseline AS b
FULL JOIN dbo.s02_vSourceFingerprint AS v ON v.ObjectName = b.ObjectName
WHERE b.ObjectName IS NULL OR v.ObjectName IS NULL
   OR b.RowCnt <> v.RowCnt OR b.Checksum <> v.Checksum;

/* ================= K2: Phần A ================= */
DECLARE @A TABLE (QuestionID VARCHAR(10) PRIMARY KEY, Description NVARCHAR(200),
                  AnswerFormat NVARCHAR(100), ExpectedHash VARBINARY(32));
INSERT @A (QuestionID, Description, AnswerFormat, ExpectedHash) VALUES
    ('A1.1', N'Vé VALID suất 6 theo hạng vé',                       N'VIP;STANDARD;ECONOMY', 0xF3E0FC6082B7D131B68832BB74AF43C7020ACC4555EDBEAEAF4B1D98B49FD640),
    ('A1.2', N'Số đơn và số khách bị ảnh hưởng',                     N'SoDon;SoKhach',        0x0B67A9DAEA559B2C78403B70BE0F7DC45DA2DBB7AAD0270F2DA6FFF91099A412),
    ('A1.3', N'Tổng tiền hoàn (hai cách cho cùng một số)',           N'SoTien',               0x07019E4CEDD82D5C1841A3F7D609B47F509DE03BA21D69F32AD614ED9060B650),
    ('A1.4', N'Khách suất 6 có vé VALID ở suất khác · riêng suất 7', N'SuatKhac;Suat7',       0x1CEA8971A80A1A3EE3B2278162DD45422917EC584AEE7B28F44C23A7124A9BD5),
    ('A1.5', N'Khách chưa có đơn nào',                               N'SoKhach',              0x3E911A999F4FFBC69CEA69CDC16B26A6F614FDF69FBF0B4D309ADE4E13BBF1C8),
    ('A1.6', N'Đơn suất 6 có > 1 lần thanh toán · số dòng sau JOIN', N'SoDon;SoDongJoin',     0xFC7037E234BDA7823131991C12A68089C938CDB2C0FA112CC8E3EB23E2763DD7),
    ('A2',   N'R03: dòng lệch trong SessionSeats · s02_SessionSeats_NoFK', N'Core;NoFK',      0x7D67A944ED8D3041825E6DB52C376BB180EE81196CD834FD890425AAA544088D),
    ('A3.1', N'Số khách khi lọc <= 8: ROW_NUMBER · RANK',            N'RowNumber;Rank',       0x0D37FF6677EE3A6AB0161E2B64A80C5F8668D65545A8C17F77B2956B1F40E992),
    ('A3.2', N'Quỹ 300 triệu: số đơn · lũy kế tại đơn cuối',         N'SoDon;LuyKe',          0xCDF5C96EDB0C9222E59D9B9FBF133451B0EE4DC18CAE69B9EA391CFDC9C6572C),
    ('A3.3', N'Số đơn nhiều nhất · của khách nào · số khách có >= 2 đơn', N'SoDonMax;CustomerID;SoKhach', 0xB95E41FBC83F694EB4559E3167C051E763208AF07F885559E598BFC33173E6B5);

DECLARE @AR TABLE (QuestionID VARCHAR(10), Description NVARCHAR(200), AnswerFormat NVARCHAR(100),
                   YourAnswer NVARCHAR(200), Result NVARCHAR(20));
INSERT @AR (QuestionID, Description, AnswerFormat, YourAnswer, Result)
SELECT a.QuestionID, a.Description, a.AnswerFormat, s.Answer,
       CASE
           WHEN NULLIF(LTRIM(RTRIM(s.Answer)), N'') IS NULL THEN N'CHƯA NỘP'
           WHEN HASHBYTES('SHA2_256', CAST(CONCAT('FIT4008-L02|', a.QuestionID, '|',
                    REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
                        s.Answer, N' ', N''), N'.', N''), N',', N''), N'đ', N''), N'Đ', N''),
                        NCHAR(9), N''), NCHAR(10), N''), NCHAR(13), N''), N'·', N';')) AS VARCHAR(400)))
                = a.ExpectedHash THEN N'PASS'
           ELSE N'CHƯA ĐÚNG'
       END
FROM @A AS a
LEFT JOIN dbo.s02_Answers AS s ON s.QuestionID = a.QuestionID;

DECLARE @A_Pass INT = (SELECT COUNT(*) FROM @AR WHERE Result = N'PASS');
DECLARE @A_Total INT = (SELECT COUNT(*) FROM @AR);
DECLARE @A_Empty INT = (SELECT COUNT(*) FROM @AR WHERE Result = N'CHƯA NỘP');

/* ================= K3: Phần B1 ================= */
DECLARE @Chg TABLE (Step VARCHAR(5), ID INT, OldS VARCHAR(10), NewS VARCHAR(10));
INSERT @Chg SELECT 'B1.1', s.TicketID, src.Status, s.Status
    FROM dbo.s02_Tickets AS s JOIN dbo.Tickets AS src ON src.TicketID = s.TicketID
    WHERE s.Status <> src.Status;
INSERT @Chg SELECT 'B1.2', s.OrderItemID, src.Status, s.Status
    FROM dbo.s02_OrderItems AS s JOIN dbo.OrderItems AS src ON src.OrderItemID = s.OrderItemID
    WHERE s.Status <> src.Status;
INSERT @Chg SELECT 'B1.3', s.PaymentID, src.PaymentStatus, s.PaymentStatus
    FROM dbo.s02_Payments AS s JOIN dbo.Payments AS src ON src.PaymentID = s.PaymentID
    WHERE s.PaymentStatus <> src.PaymentStatus;
INSERT @Chg SELECT 'B1.4', s.OrderID, src.Status, s.Status
    FROM dbo.s02_Orders AS s JOIN dbo.Orders AS src ON src.OrderID = s.OrderID
    WHERE s.Status <> src.Status;

DECLARE @Log TABLE (Step VARCHAR(5), ID INT, OldS VARCHAR(10), NewS VARCHAR(10));
INSERT @Log SELECT 'B1.1', TicketID,    TrangThaiCu, TrangThaiMoi FROM dbo.s02_RefundLog_Tickets;
INSERT @Log SELECT 'B1.2', OrderItemID, TrangThaiCu, TrangThaiMoi FROM dbo.s02_RefundLog_OrderItems;
INSERT @Log SELECT 'B1.3', PaymentID,   TrangThaiCu, TrangThaiMoi FROM dbo.s02_RefundLog_Payments;
INSERT @Log SELECT 'B1.4', OrderID,     TrangThaiCu, TrangThaiMoi FROM dbo.s02_RefundLog_Orders;

/* Mọi cột ngoài trạng thái phải giữ nguyên; phát hiện cả thêm/xóa/đổi ID. */
DECLARE @B1Payload TABLE (Step VARCHAR(5) PRIMARY KEY, BadRows INT);
DECLARE @B1 TABLE (Step VARCHAR(5), TableName NVARCHAR(60), OldS VARCHAR(10), NewS VARCHAR(10),
                   ExpectedRows INT, ExpectedHash VARBINARY(32), RowDiff INT);
INSERT @B1 VALUES
    ('B1.1', N's02_Tickets',    'VALID',     'CANCELLED', 568, 0xCF76455A2FF8B0858D89E637F20B95E539ABEDA1C05D5A28684604693B691D9B,
        (SELECT COUNT(*) FROM dbo.s02_Tickets)    - (SELECT COUNT(*) FROM dbo.Tickets)),
    ('B1.2', N's02_OrderItems', 'PAID',      'REFUNDED',  568, 0x69C7549473172154972A590822AE89F13E8BD08E8B066BFC02DC9D89F88EF725,
        (SELECT COUNT(*) FROM dbo.s02_OrderItems) - (SELECT COUNT(*) FROM dbo.OrderItems)),
    ('B1.3', N's02_Payments',   'SUCCEEDED', 'REFUNDED',  263, 0x7069771DDAED7426C0C7D34F3CC660CF18FF9E46F384EECD67C57E545A01F7A1,
        (SELECT COUNT(*) FROM dbo.s02_Payments)   - (SELECT COUNT(*) FROM dbo.Payments)),
    ('B1.4', N's02_Orders',     'PAID',      'REFUNDED',  263, 0x876F9312571A51FF90956D0DF01FA9285AAA65D615A3F7A9D80E13FB748EA116,
        (SELECT COUNT(*) FROM dbo.s02_Orders)     - (SELECT COUNT(*) FROM dbo.Orders));

INSERT @B1Payload
SELECT 'B1.1',
       (SELECT COUNT(*) FROM (SELECT TicketID, OrderItemID, SessionSeatID, CONVERT(VARBINARY(MAX), TicketCode) AS TicketCode, IssuedAt FROM dbo.s02_Tickets
        EXCEPT SELECT TicketID, OrderItemID, SessionSeatID, CONVERT(VARBINARY(MAX), TicketCode) AS TicketCode, IssuedAt FROM dbo.Tickets) AS a)
     + (SELECT COUNT(*) FROM (SELECT TicketID, OrderItemID, SessionSeatID, CONVERT(VARBINARY(MAX), TicketCode) AS TicketCode, IssuedAt FROM dbo.Tickets
        EXCEPT SELECT TicketID, OrderItemID, SessionSeatID, CONVERT(VARBINARY(MAX), TicketCode) AS TicketCode, IssuedAt FROM dbo.s02_Tickets) AS b);
INSERT @B1Payload
SELECT 'B1.2',
       (SELECT COUNT(*) FROM (SELECT OrderItemID, OrderID, SessionSeatID, UnitPrice FROM dbo.s02_OrderItems
        EXCEPT SELECT OrderItemID, OrderID, SessionSeatID, UnitPrice FROM dbo.OrderItems) AS a)
     + (SELECT COUNT(*) FROM (SELECT OrderItemID, OrderID, SessionSeatID, UnitPrice FROM dbo.OrderItems
        EXCEPT SELECT OrderItemID, OrderID, SessionSeatID, UnitPrice FROM dbo.s02_OrderItems) AS b);
INSERT @B1Payload
SELECT 'B1.3',
       (SELECT COUNT(*) FROM (SELECT PaymentID, OrderID, Amount, CONVERT(VARBINARY(MAX), PaymentMethod) AS PaymentMethod, PaidAt, CONVERT(VARBINARY(MAX), TransactionRef) AS TransactionRef, CONVERT(VARBINARY(MAX), CardLast4) AS CardLast4 FROM dbo.s02_Payments
        EXCEPT SELECT PaymentID, OrderID, Amount, CONVERT(VARBINARY(MAX), PaymentMethod) AS PaymentMethod, PaidAt, CONVERT(VARBINARY(MAX), TransactionRef) AS TransactionRef, CONVERT(VARBINARY(MAX), CardLast4) AS CardLast4 FROM dbo.Payments) AS a)
     + (SELECT COUNT(*) FROM (SELECT PaymentID, OrderID, Amount, CONVERT(VARBINARY(MAX), PaymentMethod) AS PaymentMethod, PaidAt, CONVERT(VARBINARY(MAX), TransactionRef) AS TransactionRef, CONVERT(VARBINARY(MAX), CardLast4) AS CardLast4 FROM dbo.Payments
        EXCEPT SELECT PaymentID, OrderID, Amount, CONVERT(VARBINARY(MAX), PaymentMethod) AS PaymentMethod, PaidAt, CONVERT(VARBINARY(MAX), TransactionRef) AS TransactionRef, CONVERT(VARBINARY(MAX), CardLast4) AS CardLast4 FROM dbo.s02_Payments) AS b);
INSERT @B1Payload
SELECT 'B1.4',
       (SELECT COUNT(*) FROM (SELECT OrderID, CustomerID, CreatedAt FROM dbo.s02_Orders
        EXCEPT SELECT OrderID, CustomerID, CreatedAt FROM dbo.Orders) AS a)
     + (SELECT COUNT(*) FROM (SELECT OrderID, CustomerID, CreatedAt FROM dbo.Orders
        EXCEPT SELECT OrderID, CustomerID, CreatedAt FROM dbo.s02_Orders) AS b);

DECLARE @B1R TABLE (Step VARCHAR(5), TableName NVARCHAR(60), Change NVARCHAR(40), ExpectedRows INT,
                    ChangedRows INT, LogRows INT, State NVARCHAR(20), WhatToDo NVARCHAR(300));
INSERT @B1R (Step, TableName, Change, ExpectedRows, ChangedRows, LogRows, State, WhatToDo)
SELECT e.Step, e.TableName, CONCAT(e.OldS, N' → ', e.NewS), e.ExpectedRows, c.Changed, l.LogRows,
       x.State,
       CASE x.State
            WHEN N'CHƯA LÀM' THEN N'Chưa có thay đổi và log còn trống.'
            WHEN N'PASS'     THEN N'—'
            ELSE CONCAT(x.Reason, N' Chạy lại s02_1 để làm mới sandbox rồi làm lại B1 từ câu đầu.')
       END
FROM @B1 AS e
JOIN @B1Payload AS payload ON payload.Step = e.Step
OUTER APPLY (SELECT COUNT(*) AS Changed,
                    SUM(CASE WHEN y.OldS = rules.OldS AND y.NewS = rules.NewS THEN 0 ELSE 1 END) AS WrongPair,
                    HASHBYTES('SHA2_256', STRING_AGG(CAST(y.ID AS VARCHAR(MAX)), ',') WITHIN GROUP (ORDER BY y.ID)) AS IdHash
             FROM @Chg AS y JOIN @B1 AS rules ON rules.Step = y.Step
             WHERE y.Step = e.Step) AS c
OUTER APPLY (SELECT COUNT(*) AS LogRows, COUNT(DISTINCT y.ID) AS LogDistinct,
                    SUM(CASE WHEN y.OldS = rules.OldS AND y.NewS = rules.NewS THEN 0 ELSE 1 END) AS LogBadPair
             FROM @Log AS y JOIN @B1 AS rules ON rules.Step = y.Step
             WHERE y.Step = e.Step) AS l
OUTER APPLY (SELECT HASHBYTES('SHA2_256', STRING_AGG(CAST(z.ID AS VARCHAR(MAX)), ',') WITHIN GROUP (ORDER BY z.ID)) AS LogHash
             FROM (SELECT DISTINCT y.ID FROM @Log AS y WHERE y.Step = e.Step AND y.ID IS NOT NULL) AS z) AS h
CROSS APPLY (SELECT
       CASE
           WHEN payload.BadRows = 0 AND e.RowDiff = 0 AND c.Changed = 0 AND l.LogRows = 0 THEN N'CHƯA LÀM'
           WHEN payload.BadRows = 0 AND e.RowDiff = 0 AND c.Changed = e.ExpectedRows AND ISNULL(c.WrongPair, 0) = 0 AND c.IdHash = e.ExpectedHash
                AND l.LogRows = e.ExpectedRows AND l.LogDistinct = e.ExpectedRows AND ISNULL(l.LogBadPair, 0) = 0
                AND h.LogHash = e.ExpectedHash THEN N'PASS'
           ELSE N'FAIL'
       END AS State,
       CASE
           WHEN payload.BadRows > 0 OR e.RowDiff <> 0 THEN N'Bảng s02 bị thêm/xóa dòng hoặc sửa cột ngoài trạng thái (B1 chỉ đổi trạng thái).'
           WHEN c.Changed > 0 AND l.LogRows = 0 THEN N'Đã đổi dữ liệu nhưng log trống: câu UPDATE thiếu OUTPUT … INTO.'
           WHEN c.Changed <> e.ExpectedRows THEN CONCAT(N'Đổi ', c.Changed, N' dòng, kỳ vọng ', e.ExpectedRows,
                N': xem lại điều kiện lọc (trạng thái cũ, nguồn lấy từ log của câu trước).')
           WHEN ISNULL(c.WrongPair, 0) > 0 THEN N'Có dòng đổi sai trạng thái (cũ → mới).'
           WHEN c.IdHash <> e.ExpectedHash THEN N'Đúng số dòng nhưng sai tập dòng: xem lại phép JOIN/lọc.'
           ELSE N'Log không khớp dữ liệu đã đổi (thiếu, lặp, hoặc sai cột TrangThaiCu/TrangThaiMoi).'
       END AS Reason) AS x;

DECLARE @MoneyOI DECIMAL(14,0) = (SELECT SUM(oi.UnitPrice) FROM dbo.s02_RefundLog_OrderItems AS r
                                  JOIN dbo.OrderItems AS oi ON oi.OrderItemID = r.OrderItemID);
DECLARE @MoneyPay DECIMAL(14,0) = (SELECT SUM(p.Amount) FROM dbo.s02_RefundLog_Payments AS r
                                   JOIN dbo.Payments AS p ON p.PaymentID = r.PaymentID);
DECLARE @BadLogPayload INT =
    (SELECT COUNT(*) FROM dbo.s02_RefundLog_Tickets AS l
     LEFT JOIN dbo.Tickets AS t ON t.TicketID = l.TicketID
     WHERE t.TicketID IS NULL OR l.OrderItemID IS NULL OR l.OrderItemID <> t.OrderItemID)
  + (SELECT COUNT(*) FROM dbo.s02_RefundLog_OrderItems AS l
     LEFT JOIN dbo.OrderItems AS i ON i.OrderItemID = l.OrderItemID
     WHERE i.OrderItemID IS NULL OR l.OrderID IS NULL OR l.OrderID <> i.OrderID
        OR l.UnitPrice IS NULL OR l.UnitPrice <> i.UnitPrice)
  + (SELECT COUNT(*) FROM dbo.s02_RefundLog_Payments AS l
     LEFT JOIN dbo.Payments AS p ON p.PaymentID = l.PaymentID
     WHERE p.PaymentID IS NULL OR l.OrderID IS NULL OR l.OrderID <> p.OrderID
        OR l.Amount IS NULL OR l.Amount <> p.Amount);
DECLARE @MoneyState NVARCHAR(20) =
    CASE WHEN @MoneyOI IS NULL AND @MoneyPay IS NULL THEN N'CHƯA LÀM'
         WHEN @MoneyOI = 786740000 AND @MoneyPay = 786740000 AND @BadLogPayload = 0 THEN N'PASS'
         ELSE N'FAIL' END;

INSERT @B1R (Step, TableName, Change, ExpectedRows, ChangedRows, LogRows, State, WhatToDo)
VALUES ('B1.5', N'Đối chiếu tiền từ log', N'log chi tiết đơn = log thanh toán', NULL, NULL, NULL, @MoneyState,
        CASE @MoneyState WHEN N'PASS' THEN N'—'
             WHEN N'CHƯA LÀM' THEN N'Chưa có log chi tiết đơn / log thanh toán.'
             ELSE CONCAT(N'Tiền theo log chi tiết đơn = ', FORMAT(ISNULL(@MoneyOI, 0), N'N0'),
                         N'; theo log thanh toán = ', FORMAT(ISNULL(@MoneyPay, 0), N'N0'),
                         N'. Hai số phải bằng nhau và bằng tiền hoàn ở Phần A; kiểm cả OrderID, OrderItemID và số tiền ghi trong log.') END);

DECLARE @B1_Pass INT = (SELECT COUNT(*) FROM @B1R WHERE State = N'PASS');
DECLARE @B1_NotYet INT = (SELECT COUNT(*) FROM @B1R WHERE State = N'CHƯA LÀM');

/* ================= K4: Phần B2 ================= */
DECLARE @E TABLE (LyDo NVARCHAR(100) PRIMARY KEY, SortNo INT, ExpectedRows INT, ExpectedHash VARBINARY(32));
INSERT @E VALUES
    (N'Thiếu họ tên',                1, 10, 0x6033EF2535D48594C031EBABD6CF8EE6A7AC2E0622A1A2F31ABD05230914EDF8),
    (N'Thiếu email',                 2, 15, 0x695AF2DF8FE1518AE6983C88E26ACF3CD439BF6CAB604AF944EDBB2E49DD620F),
    (N'Email sai định dạng',         3, 15, 0x8A8974F640087F7F4E812F20BD478A280A141F54A05A968AB64C77A0E14A9247),
    (N'Email đã có trong Customers', 4, 15, 0xFE2A8F23C5FC302B25250D29945A2B0EDED04B16B6B54666E13FF5EDF140DF23),
    (N'SĐT sai',                     5, 15, 0xF9929E38D0C86799F6C426454302A057978164C5ECA7229D44C53493170C637B),
    (N'Ngày sinh không chuyển được', 6, 10, 0xE8BD98472E8D56DD75640543F00BFCE5F9635B906F019EE03EB97D09EF519100),
    (N'Ngày sinh ngoài miền',        7, 10, 0x74FA6EA030BA675FE1100AB0A79C69EC86821236174A767EC7E87544489A34BF),
    (N'Email trùng trong tệp',       8, 15, 0x460D3B01986BE82F0FBD749C4B71E98203DEAA5D0D4140BBCC91BF73247AC880);

DECLARE @ErrRows INT = (SELECT COUNT(*) FROM dbo.s02_ImportErrors);
DECLARE @ErrDistinct INT = (SELECT COUNT(DISTINCT ImportRowID) FROM dbo.s02_ImportErrors);
DECLARE @ErrUnknown INT = (SELECT COUNT(*) FROM dbo.s02_ImportErrors AS x
                           WHERE NOT EXISTS (SELECT 1 FROM @E AS e WHERE e.LyDo = LTRIM(RTRIM(x.LyDo))));
DECLARE @StagingRows INT = (SELECT COUNT(*) FROM dbo.Staging_CustomerImport);
DECLARE @ImportLogRows INT = (SELECT COUNT(*) FROM dbo.s02_ImportLog);
DECLARE @CustomersNow INT = (SELECT COUNT(*) FROM dbo.s02_Customers);
DECLARE @NewCustomers INT = (SELECT COUNT(*) FROM dbo.s02_Customers WHERE CustomerID > 800);
DECLARE @LogNotMatch INT = (SELECT COUNT(*) FROM dbo.s02_ImportLog AS l
                            WHERE NOT EXISTS (SELECT 1 FROM dbo.s02_Customers AS c
                                              WHERE c.CustomerID = l.CustomerID AND c.Email = l.Email AND c.CustomerID > 800));
DECLARE @OldChanged INT = (SELECT COUNT(*) FROM
    (SELECT CustomerID, CONVERT(VARBINARY(MAX), FullName) AS FullName, CONVERT(VARBINARY(MAX), Email) AS Email, CONVERT(VARBINARY(MAX), Phone) AS Phone, DateOfBirth, CreatedAt FROM dbo.Customers
     EXCEPT SELECT CustomerID, CONVERT(VARBINARY(MAX), FullName) AS FullName, CONVERT(VARBINARY(MAX), Email) AS Email, CONVERT(VARBINARY(MAX), Phone) AS Phone, DateOfBirth, CreatedAt FROM dbo.s02_Customers) AS changed);
DECLARE @ImportLogDistinct INT = (SELECT COUNT(DISTINCT CustomerID) FROM dbo.s02_ImportLog);
DECLARE @NewNameMismatch INT =
    (SELECT COUNT(*) FROM dbo.s02_Customers AS c WHERE c.CustomerID > 800
     AND NOT EXISTS
         (SELECT 1 FROM dbo.Staging_CustomerImport AS st
          WHERE LOWER(TRIM(st.Email)) = c.Email
            AND NOT EXISTS (SELECT 1 FROM dbo.s02_ImportErrors AS e WHERE e.ImportRowID = st.ImportRowID)
            AND CONVERT(VARBINARY(MAX), TRIM(st.FullName)) = CONVERT(VARBINARY(MAX), c.FullName)));
DECLARE @DirtyName INT = (SELECT COUNT(*) FROM dbo.s02_Customers
                          WHERE CustomerID > 800 AND (FullName <> LTRIM(RTRIM(FullName)) OR LTRIM(RTRIM(FullName)) = N''
                                OR DATALENGTH(FullName) <> DATALENGTH(LTRIM(RTRIM(FullName)))));
DECLARE @NewFp VARBINARY(32) =
    (SELECT HASHBYTES('SHA2_256',
            STRING_AGG(CAST(CONCAT(c.Email, '|', ISNULL(CONVERT(CHAR(10), c.DateOfBirth, 23), ''), '|', ISNULL(c.Phone, '')) AS VARCHAR(MAX)), CHAR(10))
            WITHIN GROUP (ORDER BY CAST(c.Email AS VARBINARY(254))))
     FROM dbo.s02_Customers AS c WHERE c.CustomerID > 800);

DECLARE @B2R TABLE (SortNo INT, Item NVARCHAR(100), Expected NVARCHAR(40), Observed NVARCHAR(80),
                    State NVARCHAR(20), WhatToDo NVARCHAR(300));

INSERT @B2R (SortNo, Item, Expected, Observed, State, WhatToDo)
SELECT e.SortNo, CONCAT(N'Lỗi: ', e.LyDo), CONCAT(e.ExpectedRows, N''), CONCAT(o.Cnt, N''),
       CASE WHEN @ErrRows = 0 THEN N'CHƯA LÀM'
            WHEN o.Cnt = e.ExpectedRows AND o.IdHash = e.ExpectedHash THEN N'PASS'
            ELSE N'FAIL' END,
       CASE WHEN @ErrRows = 0 THEN N'Bảng lỗi còn trống.'
            WHEN o.Cnt = e.ExpectedRows AND o.IdHash = e.ExpectedHash THEN N'—'
            WHEN o.Cnt = e.ExpectedRows THEN N'Đúng số dòng nhưng sai tập dòng: xem lại thứ tự ưu tiên và cách chuẩn hóa trước khi kiểm.'
            ELSE N'Lệch số dòng: xem lại điều kiện của lý do này và thứ tự ưu tiên (mỗi dòng chỉ một lý do).' END
FROM @E AS e
OUTER APPLY (SELECT COUNT(*) AS Cnt,
                    HASHBYTES('SHA2_256', STRING_AGG(CAST(x.ImportRowID AS VARCHAR(MAX)), ',') WITHIN GROUP (ORDER BY x.ImportRowID)) AS IdHash
             FROM dbo.s02_ImportErrors AS x WHERE LTRIM(RTRIM(x.LyDo)) = e.LyDo) AS o;

INSERT @B2R (SortNo, Item, Expected, Observed, State, WhatToDo) VALUES
    (9, N'Bảng lỗi: mỗi ImportRowID một dòng, lý do đúng tên',
        CONCAT(105, N' dòng · 0 lặp · 0 lạ'),
        CONCAT(@ErrRows, N' dòng · ', @ErrRows - @ErrDistinct, N' lặp · ', @ErrUnknown, N' lạ'),
        CASE WHEN @ErrRows = 0 THEN N'CHƯA LÀM'
             WHEN @ErrRows = 105 AND @ErrDistinct = 105 AND @ErrUnknown = 0 THEN N'PASS' ELSE N'FAIL' END,
        CASE WHEN @ErrRows = 0 THEN N'Bảng lỗi còn trống.'
             WHEN @ErrRows = 105 AND @ErrDistinct = 105 AND @ErrUnknown = 0 THEN N'—'
             WHEN @ErrUnknown > 0 THEN N'Có LyDo không đúng tên trong danh sách ở templates/s02_partB2_import.sql.'
             ELSE N'Một dòng chỉ ghi một lý do (lý do đứng trước trong thứ tự ưu tiên). Xóa bảng lỗi bằng cách chạy lại s02_1.' END),
    (10, N'Nhập: ImportLog · Customers · khách mới', CONCAT(195, N' · ', 800 + 195, N' · ', 195),
        CONCAT(@ImportLogRows, N' · ', @CustomersNow, N' · ', @NewCustomers),
        CASE WHEN @OldChanged > 0 THEN N'FAIL'
             WHEN @ImportLogRows = 0 AND @NewCustomers = 0 THEN N'CHƯA LÀM'
             WHEN @ImportLogRows = 195 AND @CustomersNow = 800 + 195 AND @NewCustomers = 195
                  AND @LogNotMatch = 0 AND @ImportLogDistinct = 195 AND @OldChanged = 0 THEN N'PASS' ELSE N'FAIL' END,
        CASE WHEN @OldChanged > 0 THEN N'Khách cũ đã bị sửa/xóa; chạy lại s02_1.'
             WHEN @ImportLogRows = 0 AND @NewCustomers = 0 THEN N'Chưa nhập dòng nào.'
             WHEN @ImportLogRows = 195 AND @CustomersNow = 800 + 195 AND @NewCustomers = 195
                  AND @LogNotMatch = 0 AND @ImportLogDistinct = 195 AND @OldChanged = 0 THEN N'—'
             WHEN @OldChanged > 0 THEN N'800 khách cũ trong s02_Customers đã bị sửa/xóa. Chạy lại s02_1.'
             WHEN @NewCustomers > 0 AND @ImportLogRows = 0 THEN N'Đã nhập nhưng log trống: câu INSERT thiếu OUTPUT … INTO s02_ImportLog.'
             WHEN @LogNotMatch > 0 OR @ImportLogDistinct <> @ImportLogRows THEN N'Log nhập không khớp hoặc lặp khách mới (CustomerID/Email).'
             ELSE N'Số dòng nhập lệch kỳ vọng. Chạy lại s02_1 rồi làm lại B2 từ đầu.' END),
    (11, N'Dữ liệu đã làm sạch (email, ngày sinh, SĐT, họ tên)', N'khớp · 0 họ tên bẩn',
        CONCAT(CASE WHEN @NewFp = 0x5B3F149826C4A9E6017A153D4D4FC8A7DCC709A31D5EAED06843D13DDC5A6295 THEN N'khớp' WHEN @NewFp IS NULL THEN N'chưa có' ELSE N'lệch' END,
               N' · ', @DirtyName, N' họ tên bẩn'),
        CASE WHEN @NewCustomers = 0 THEN N'CHƯA LÀM'
             WHEN @NewFp = 0x5B3F149826C4A9E6017A153D4D4FC8A7DCC709A31D5EAED06843D13DDC5A6295 AND @DirtyName = 0 AND @NewNameMismatch = 0 THEN N'PASS' ELSE N'FAIL' END,
        CASE WHEN @NewCustomers = 0 THEN N'Chưa nhập dòng nào.'
             WHEN @NewFp = 0x5B3F149826C4A9E6017A153D4D4FC8A7DCC709A31D5EAED06843D13DDC5A6295 AND @DirtyName = 0 AND @NewNameMismatch = 0 THEN N'—'
             WHEN @DirtyName > 0 OR @NewNameMismatch > 0 THEN N'Họ tên chưa TRIM, rỗng hoặc không khớp dòng nguồn hợp lệ.'
             ELSE N'Email/ngày sinh/SĐT đã nhập khác kỳ vọng: email phải TRIM + LOWER; ngày dd/MM/yyyy đọc theo kiểu 103; giữ NULL khi trống.' END),
    (12, N'Phép cân: nguồn = đã nhập + bị loại', CONCAT(@StagingRows, N' = ', 195, N' + ', 105),
        CONCAT(@StagingRows, N' = ', @ImportLogRows, N' + ', @ErrDistinct),
        CASE WHEN @ImportLogRows = 0 AND @ErrRows = 0 THEN N'CHƯA LÀM'
             WHEN @StagingRows = @ImportLogRows + @ErrDistinct AND @ImportLogRows = 195 THEN N'PASS' ELSE N'FAIL' END,
        CASE WHEN @ImportLogRows = 0 AND @ErrRows = 0 THEN N'Chưa có dữ liệu để cân.'
             WHEN @StagingRows = @ImportLogRows + @ErrDistinct AND @ImportLogRows = 195 THEN N'—'
             ELSE N'Không cân: đếm dòng bị loại theo DISTINCT ImportRowID; dòng đã ghi lỗi không được nhập.' END);

DECLARE @B2_Pass INT = (SELECT COUNT(*) FROM @B2R WHERE State = N'PASS');
DECLARE @B2_Total INT = (SELECT COUNT(*) FROM @B2R);
DECLARE @B2_NotYet INT = (SELECT COUNT(*) FROM @B2R WHERE State = N'CHƯA LÀM');

/* ================= Bảng tổng hợp ================= */
SELECT CheckID, Description, Observed, Result, WhatToDo
FROM (VALUES
    (N'K1', N'Bảng nguồn không đổi so với lúc chạy s02_1',
         CASE WHEN @SrcDiff = 0 THEN N'15/15 bảng khớp' ELSE CONCAT(N'lệch: ', @SrcList) END,
         CASE WHEN @SrcDiff = 0 THEN N'PASS' ELSE N'FAIL' END,
         CASE WHEN @SrcDiff = 0 THEN N'—'
              ELSE N'Bảng nguồn đã bị sửa (Lab02 chỉ DML trên s02_*). Dừng lại, ghi vào nhật ký, báo giảng viên; dựng lại bằng database/01 → 02 → 99 → 04 rồi s02_1.' END),
    (N'K2', N'Phần A: đáp số trong dbo.s02_Answers',
         CONCAT(@A_Pass, N'/', @A_Total, N' PASS · ', @A_Empty, N' chưa nộp'),
         CASE WHEN @A_Pass = @A_Total THEN N'PASS' WHEN @A_Empty = @A_Total THEN N'CHƯA LÀM' ELSE N'CHƯA ĐỦ' END,
         CASE WHEN @A_Pass = @A_Total THEN N'—'
              ELSE N'Xem bảng chi tiết Phần A; ghi đáp số theo đúng định dạng cột AnswerFormat (ngăn cách bằng dấu ;).' END),
    (N'K3', N'Phần B1: hoàn vé suất 6 trên sandbox (4 câu + đối chiếu tiền)',
         CONCAT(@B1_Pass, N'/5 PASS'),
         CASE WHEN @B1_Pass = 5 THEN N'PASS' WHEN @B1_NotYet = 5 THEN N'CHƯA LÀM' ELSE N'CHƯA ĐỦ' END,
         CASE WHEN @B1_Pass = 5 THEN N'—' ELSE N'Xem bảng chi tiết Phần B1.' END),
    (N'K4', N'Phần B2: nhập – làm sạch 300 dòng',
         CONCAT(@B2_Pass, N'/', @B2_Total, N' PASS'),
         CASE WHEN @B2_Pass = @B2_Total THEN N'PASS' WHEN @B2_NotYet = @B2_Total THEN N'CHƯA LÀM' ELSE N'CHƯA ĐỦ' END,
         CASE WHEN @B2_Pass = @B2_Total THEN N'—' ELSE N'Xem bảng chi tiết Phần B2.' END),
    (N'K5', N'Cửa sổ này không còn giao dịch mở',
         CONCAT(N'@@TRANCOUNT = ', @OpenTran),
         CASE WHEN @OpenTran = 0 THEN N'PASS' ELSE N'FAIL' END,
         CASE WHEN @OpenTran = 0 THEN N'— (chỉ đúng cho cửa sổ đang chạy self-check)'
              ELSE N'Còn giao dịch mở: quyết định COMMIT hoặc ROLLBACK theo nghi thức 4 bước trước khi làm tiếp.' END)
) AS r (CheckID, Description, Observed, Result, WhatToDo);

SELECT N'PHẦN A' AS Part, QuestionID, Description, AnswerFormat, YourAnswer, Result
FROM @AR ORDER BY QuestionID;

SELECT N'PHẦN B1' AS Part, Step, TableName, Change, ExpectedRows, ChangedRows, LogRows, State, WhatToDo
FROM @B1R ORDER BY Step;

SELECT N'PHẦN B2' AS Part, Item, Expected, Observed, State, WhatToDo
FROM @B2R ORDER BY SortNo;

SELECT N'SELF_CHECK' AS Stage, @GroupCode AS GroupCode, DB_NAME() AS CurrentDatabase,
       @SetupAt AS SandboxSetupAt, SYSDATETIME() AS CheckedAt;
GO
