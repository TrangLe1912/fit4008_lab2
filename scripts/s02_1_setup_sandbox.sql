/* =====================================================================
   FIT4008 Lab02 | s02_1_setup_sandbox.sql — Preflight và tạo sandbox s02_*
   Dùng ở: Nhịp 2, sau dự đoán cá nhân/nhóm và khi Phần 0 đã PASS
   (database/00 → 01 → 02 → 99 và 04_seed_lab02_staging.sql).

   Việc script làm:
     1. In thông tin môi trường (database, phiên bản SQL Server).
     2. Chụp "dấu vân tay" các bảng nguồn để s02_3 biết bảng nguồn có bị sửa không.
     3. Tạo bản sao làm việc (chỉ ĐỌC bảng nguồn, không sửa):
          s02_Tickets, s02_OrderItems, s02_Payments, s02_Orders   (Phần B1)
          s02_Customers (800 khách, giữ PK, UNIQUE Email, CHECK Email) (Phần B2)
          s02_SessionSeats_NoFK (không có khóa ngoại phức hợp, có sẵn 3 dòng sai) (Phần A2)
        và các bảng log/lỗi rỗng:
          s02_RefundLog_Tickets, s02_RefundLog_OrderItems, s02_RefundLog_Payments,
          s02_RefundLog_Orders, s02_ImportErrors, s02_ImportLog.
     4. Tạo bảng s02_Answers (nếu chưa có) để ghi đáp số Phần A.
     5. In bảng SANDBOX_READY để ghi vào nhật ký.

   Bạn chỉ sửa MỘT dòng: @GroupCode (mã nhóm thảo luận do giảng viên cấp,
   giống Lab01; không phải MSSV).
   Chạy lại được: mỗi lần chạy sẽ làm mới mọi bảng s02_* về nguyên trạng,
   TRỪ s02_Answers (đáp số Phần A được giữ lại).
   ===================================================================== */
USE EventPassDB_Core;
GO
SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

EXEC sys.sp_set_session_context @key = N'FIT4008_Lab02_GroupCode', @value = NULL;

DECLARE @GroupCode sysname = N'Gxx';   -- <== SỬA: mã nhóm, ví dụ N'G07'

IF @@TRANCOUNT <> 0
    THROW 51005, N'Cửa sổ này còn giao dịch mở. Kiểm tra và kết thúc giao dịch trước khi setup.', 1;

IF @GroupCode NOT LIKE N'G[0-9][0-9]' OR DATALENGTH(@GroupCode) <> 6
    THROW 51000, N'Hãy sửa @GroupCode thành mã nhóm do giảng viên cấp (ví dụ N''G07''), rồi chạy lại.', 1;

IF OBJECT_ID(N'dbo.Tickets', N'U') IS NULL OR OBJECT_ID(N'dbo.Customers', N'U') IS NULL
    THROW 51001, N'Chưa có bảng EventPassDB. Làm Phần 0 (database/00 → 01 → 02 → 99) trước.', 1;

IF OBJECT_ID(N'dbo.Staging_CustomerImport', N'U') IS NULL
    THROW 51002, N'Chưa có bảng trung gian. Chạy database/04_seed_lab02_staging.sql (L2A–L2I PASS) trước.', 1;

IF (SELECT COUNT(*) FROM dbo.Customers) <> 800
   OR (SELECT COUNT(*) FROM dbo.Tickets AS t
       JOIN dbo.SessionSeats AS ss ON ss.SessionSeatID = t.SessionSeatID
       WHERE ss.SessionID = 6 AND t.Status = 'VALID') <> 568
   OR (SELECT COUNT(*) FROM dbo.Staging_CustomerImport) <> 300
    THROW 51003, N'Bảng nguồn không còn ở trạng thái gốc. Chạy lại database/01 → 02 → 99 → 04 rồi chạy lại script này.', 1;

/* Dấu vân tay bảng nguồn: view dùng chung cho s02_1 và s02_3
   (tạo bằng EXEC vì CREATE VIEW phải đứng riêng một batch). */
EXEC (N'CREATE OR ALTER VIEW dbo.s02_vSourceFingerprint
AS
SELECT N''Organizers'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.Organizers) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.Organizers ORDER BY OrganizerID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum
UNION ALL
SELECT N''Venues'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.Venues) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.Venues ORDER BY VenueID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum
UNION ALL
SELECT N''Seats'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.Seats) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.Seats ORDER BY SeatID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum
UNION ALL
SELECT N''Events'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.Events) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.Events ORDER BY EventID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum
UNION ALL
SELECT N''EventSessions'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.EventSessions) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.EventSessions ORDER BY SessionID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum
UNION ALL
SELECT N''TicketTypes'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.TicketTypes) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.TicketTypes ORDER BY TicketTypeID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum
UNION ALL
SELECT N''Customers'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.Customers) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.Customers ORDER BY CustomerID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum
UNION ALL
SELECT N''SessionSeats'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.SessionSeats) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.SessionSeats ORDER BY SessionSeatID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum
UNION ALL
SELECT N''Orders'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.Orders) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.Orders ORDER BY OrderID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum
UNION ALL
SELECT N''OrderItems'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.OrderItems) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.OrderItems ORDER BY OrderItemID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum
UNION ALL
SELECT N''Payments'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.Payments) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.Payments ORDER BY PaymentID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum
UNION ALL
SELECT N''Tickets'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.Tickets) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.Tickets ORDER BY TicketID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum
UNION ALL
SELECT N''TicketScans'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.TicketScans) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.TicketScans ORDER BY ScanID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum
UNION ALL
SELECT N''AuditLogs'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.AuditLogs) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.AuditLogs ORDER BY AuditID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum
UNION ALL
SELECT N''Staging_CustomerImport'' AS ObjectName,
       (SELECT COUNT_BIG(*) FROM dbo.Staging_CustomerImport) AS RowCnt,
       HASHBYTES(''SHA2_256'', COALESCE((SELECT * FROM dbo.Staging_CustomerImport ORDER BY ImportRowID
                 FOR JSON PATH, INCLUDE_NULL_VALUES), N''[]'')) AS Checksum;');

/* Xóa bản sao cũ ngay trong batch này, để batch sau tạo lại theo đúng cấu trúc mới
   (không có khóa ngoại giữa các bảng s02_*, xóa theo thứ tự nào cũng được). */
BEGIN TRY
BEGIN TRANSACTION;

DROP TABLE IF EXISTS dbo.s02_Tickets, dbo.s02_OrderItems, dbo.s02_Payments, dbo.s02_Orders,
                     dbo.s02_Customers, dbo.s02_SessionSeats_NoFK,
                     dbo.s02_RefundLog_Tickets, dbo.s02_RefundLog_OrderItems,
                     dbo.s02_RefundLog_Payments, dbo.s02_RefundLog_Orders,
                     dbo.s02_ImportErrors, dbo.s02_ImportLog, dbo.s02_SourceBaseline;

/* Mọi kiểm tra đã qua: chuyển mã nhóm sang batch sau */
EXEC sys.sp_set_session_context @key = N'FIT4008_Lab02_GroupCode', @value = @GroupCode;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO

DECLARE @GroupCode sysname = CAST(SESSION_CONTEXT(N'FIT4008_Lab02_GroupCode') AS sysname);
IF @GroupCode IS NULL
    THROW 51004, N'Phần kiểm tra ở đầu script chưa qua (xem thông báo lỗi phía trên). Sửa lỗi đó rồi chạy lại CẢ file.', 1;

BEGIN TRY
IF XACT_STATE() <> 1
    THROW 51006, N'Giao dịch setup không còn hợp lệ. Chạy lại cả file sau khi xử lý lỗi.', 1;

/* 1. Preflight: môi trường đang dùng */
SELECT N'PREFLIGHT'                       AS Stage,
       DB_NAME()                          AS CurrentDatabase,
       @GroupCode                         AS GroupCode,
       CAST(SERVERPROPERTY('ProductVersion') AS nvarchar(30)) AS ProductVersion,
       CAST(SERVERPROPERTY('Edition') AS nvarchar(60))        AS Edition,
       SYSDATETIME()                      AS RunAt;

/* 2. Cấu hình lab và dấu vân tay bảng nguồn */
IF OBJECT_ID(N'dbo.s02_LabConfig', N'U') IS NULL
    CREATE TABLE dbo.s02_LabConfig
    (
        ConfigID  TINYINT       NOT NULL
            CONSTRAINT PK_s02_LabConfig PRIMARY KEY
            CONSTRAINT CK_s02_LabConfig_One CHECK (ConfigID = 1),
        GroupCode sysname       NOT NULL,
        SetupAt   DATETIME2(0)  NOT NULL
    );

DELETE FROM dbo.s02_LabConfig;
INSERT dbo.s02_LabConfig (ConfigID, GroupCode, SetupAt)
VALUES (1, @GroupCode, SYSDATETIME());

CREATE TABLE dbo.s02_SourceBaseline
(
    ObjectName  NVARCHAR(60)  NOT NULL CONSTRAINT PK_s02_SourceBaseline PRIMARY KEY,
    RowCnt      BIGINT        NOT NULL,
    Checksum    VARBINARY(32) NOT NULL
);
INSERT dbo.s02_SourceBaseline (ObjectName, RowCnt, Checksum)
SELECT ObjectName, RowCnt, Checksum FROM dbo.s02_vSourceFingerprint;

/* 3b. Bản sao cho Phần B1 (giữ PK và CHECK trạng thái; không có khóa ngoại) */
CREATE TABLE dbo.s02_Tickets
(
    TicketID        INT             NOT NULL CONSTRAINT PK_s02_Tickets PRIMARY KEY,
    OrderItemID     INT             NOT NULL,
    SessionSeatID   INT             NOT NULL,
    TicketCode      VARCHAR(20)     NOT NULL,
    Status          VARCHAR(10)     NOT NULL
        CONSTRAINT CK_s02_Tickets_Status CHECK (Status IN ('VALID', 'USED', 'CANCELLED')),
    IssuedAt        DATETIME2(0)    NOT NULL
);
INSERT dbo.s02_Tickets (TicketID, OrderItemID, SessionSeatID, TicketCode, Status, IssuedAt)
SELECT TicketID, OrderItemID, SessionSeatID, TicketCode, Status, IssuedAt FROM dbo.Tickets;

CREATE TABLE dbo.s02_OrderItems
(
    OrderItemID     INT             NOT NULL CONSTRAINT PK_s02_OrderItems PRIMARY KEY,
    OrderID         INT             NOT NULL,
    SessionSeatID   INT             NOT NULL,
    UnitPrice       DECIMAL(12,0)   NOT NULL,
    Status          VARCHAR(10)     NOT NULL
        CONSTRAINT CK_s02_OrderItems_Status CHECK (Status IN ('RESERVED', 'PAID', 'CANCELLED', 'REFUNDED'))
);
INSERT dbo.s02_OrderItems (OrderItemID, OrderID, SessionSeatID, UnitPrice, Status)
SELECT OrderItemID, OrderID, SessionSeatID, UnitPrice, Status FROM dbo.OrderItems;

CREATE TABLE dbo.s02_Payments
(
    PaymentID       INT             NOT NULL CONSTRAINT PK_s02_Payments PRIMARY KEY,
    OrderID         INT             NOT NULL,
    Amount          DECIMAL(12,0)   NOT NULL,
    PaymentMethod   VARCHAR(20)     NOT NULL,
    PaymentStatus   VARCHAR(10)     NOT NULL
        CONSTRAINT CK_s02_Payments_Status CHECK (PaymentStatus IN ('PENDING', 'SUCCEEDED', 'FAILED', 'REFUNDED')),
    PaidAt          DATETIME2(0)    NULL,
    TransactionRef  VARCHAR(30)     NULL,
    CardLast4       CHAR(4)         NULL,
    -- Giữ đúng luật của bảng gốc CK_Payments_PaidAt: đã thanh toán / đã hoàn thì phải có PaidAt
    CONSTRAINT CK_s02_Payments_PaidAt CHECK (PaymentStatus NOT IN ('SUCCEEDED', 'REFUNDED') OR PaidAt IS NOT NULL)
);
INSERT dbo.s02_Payments (PaymentID, OrderID, Amount, PaymentMethod, PaymentStatus, PaidAt, TransactionRef, CardLast4)
SELECT PaymentID, OrderID, Amount, PaymentMethod, PaymentStatus, PaidAt, TransactionRef, CardLast4 FROM dbo.Payments;

CREATE TABLE dbo.s02_Orders
(
    OrderID         INT             NOT NULL CONSTRAINT PK_s02_Orders PRIMARY KEY,
    CustomerID      INT             NOT NULL,
    CreatedAt       DATETIME2(0)    NOT NULL,
    Status          VARCHAR(10)     NOT NULL
        CONSTRAINT CK_s02_Orders_Status CHECK (Status IN ('PENDING', 'PAID', 'CANCELLED', 'REFUNDED'))
);
INSERT dbo.s02_Orders (OrderID, CustomerID, CreatedAt, Status)
SELECT OrderID, CustomerID, CreatedAt, Status FROM dbo.Orders;

/* 3c. Bảng log cho B1: không CHECK, không khóa ngoại (log ghi lại, không chặn) */
CREATE TABLE dbo.s02_RefundLog_Tickets
(
    LogID         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_s02_RefundLog_Tickets PRIMARY KEY,
    TicketID      INT           NULL,
    OrderItemID   INT           NULL,
    TrangThaiCu   VARCHAR(10)   NULL,
    TrangThaiMoi  VARCHAR(10)   NULL,
    LucGhi        DATETIME2(0)  NOT NULL CONSTRAINT DF_s02_RefundLog_Tickets_LucGhi DEFAULT (SYSDATETIME())
);
CREATE TABLE dbo.s02_RefundLog_OrderItems
(
    LogID         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_s02_RefundLog_OrderItems PRIMARY KEY,
    OrderItemID   INT           NULL,
    OrderID       INT           NULL,
    UnitPrice     DECIMAL(12,0) NULL,
    TrangThaiCu   VARCHAR(10)   NULL,
    TrangThaiMoi  VARCHAR(10)   NULL,
    LucGhi        DATETIME2(0)  NOT NULL CONSTRAINT DF_s02_RefundLog_OrderItems_LucGhi DEFAULT (SYSDATETIME())
);
CREATE TABLE dbo.s02_RefundLog_Payments
(
    LogID         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_s02_RefundLog_Payments PRIMARY KEY,
    PaymentID     INT           NULL,
    OrderID       INT           NULL,
    Amount        DECIMAL(12,0) NULL,
    TrangThaiCu   VARCHAR(10)   NULL,
    TrangThaiMoi  VARCHAR(10)   NULL,
    LucGhi        DATETIME2(0)  NOT NULL CONSTRAINT DF_s02_RefundLog_Payments_LucGhi DEFAULT (SYSDATETIME())
);
CREATE TABLE dbo.s02_RefundLog_Orders
(
    LogID         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_s02_RefundLog_Orders PRIMARY KEY,
    OrderID       INT           NULL,
    TrangThaiCu   VARCHAR(10)   NULL,
    TrangThaiMoi  VARCHAR(10)   NULL,
    LucGhi        DATETIME2(0)  NOT NULL CONSTRAINT DF_s02_RefundLog_Orders_LucGhi DEFAULT (SYSDATETIME())
);

/* 3d. Bản sao Customers cho B2: giữ PK, UNIQUE Email, CHECK Email; IDENTITY tiếp tục từ 801 */
CREATE TABLE dbo.s02_Customers
(
    CustomerID      INT IDENTITY(1,1)   NOT NULL CONSTRAINT PK_s02_Customers PRIMARY KEY,
    FullName        NVARCHAR(100)       NOT NULL,
    Email           VARCHAR(254)        NOT NULL CONSTRAINT UQ_s02_Customers_Email UNIQUE,
    Phone           VARCHAR(15)         NULL,
    DateOfBirth     DATE                NULL,
    CreatedAt       DATETIME2(0)        NOT NULL CONSTRAINT DF_s02_Customers_CreatedAt DEFAULT (SYSDATETIME()),
    CONSTRAINT CK_s02_Customers_Email CHECK (Email LIKE '%_@_%._%')
);
SET IDENTITY_INSERT dbo.s02_Customers ON;
INSERT dbo.s02_Customers (CustomerID, FullName, Email, Phone, DateOfBirth, CreatedAt)
SELECT CustomerID, FullName, Email, Phone, DateOfBirth, CreatedAt FROM dbo.Customers;
SET IDENTITY_INSERT dbo.s02_Customers OFF;

CREATE TABLE dbo.s02_ImportErrors
(
    ErrorID       INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_s02_ImportErrors PRIMARY KEY,
    ImportRowID   INT            NULL,
    LyDo          NVARCHAR(100)  NULL,
    LucGhi        DATETIME2(0)   NOT NULL CONSTRAINT DF_s02_ImportErrors_LucGhi DEFAULT (SYSDATETIME())
);
CREATE TABLE dbo.s02_ImportLog
(
    LogID         INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_s02_ImportLog PRIMARY KEY,
    CustomerID    INT            NULL,
    Email         VARCHAR(254)   NULL,
    LucGhi        DATETIME2(0)   NOT NULL CONSTRAINT DF_s02_ImportLog_LucGhi DEFAULT (SYSDATETIME())
);

/* 3e. SessionSeats không có khóa ngoại phức hợp cho A2 (đóng rủi ro R03).
       Có sẵn 3 dòng "đối tác nhập tay" cho suất 6 (sự kiện 4, địa điểm 2), mỗi dòng sai một kiểu. */
CREATE TABLE dbo.s02_SessionSeats_NoFK
(
    SessionSeatID       INT             NOT NULL CONSTRAINT PK_s02_SessionSeats_NoFK PRIMARY KEY,
    SessionID           INT             NOT NULL,
    EventID             INT             NOT NULL,
    VenueID             INT             NOT NULL,
    SeatID              INT             NOT NULL,
    TicketTypeID        INT             NOT NULL,
    Price               DECIMAL(12,0)   NOT NULL,
    Status              VARCHAR(10)     NOT NULL,
    HoldByCustomerID    INT             NULL,
    HoldUntil           DATETIME2(0)    NULL
);
INSERT dbo.s02_SessionSeats_NoFK
    (SessionSeatID, SessionID, EventID, VenueID, SeatID, TicketTypeID, Price, Status, HoldByCustomerID, HoldUntil)
SELECT SessionSeatID, SessionID, EventID, VenueID, SeatID, TicketTypeID, Price, Status, HoldByCustomerID, HoldUntil
FROM dbo.SessionSeats;

INSERT dbo.s02_SessionSeats_NoFK
    (SessionSeatID, SessionID, EventID, VenueID, SeatID, TicketTypeID, Price, Status, HoldByCustomerID, HoldUntil)
VALUES
    (5961, 6, 4, 3, 1321, 10, 2800000, 'AVAILABLE', NULL, NULL),   -- suất 6 nhưng ghi địa điểm 3 (bộ suất–sự kiện–địa điểm không tồn tại)
    (5962, 6, 4, 2,    5, 11, 1400000, 'AVAILABLE', NULL, NULL),   -- ghế 5 thuộc địa điểm 1, không thuộc địa điểm 2
    (5963, 6, 4, 2,  700, 16, 3500000, 'AVAILABLE', NULL, NULL);   -- hạng vé 16 thuộc sự kiện 6, không thuộc sự kiện 4

/* 4. Bảng đáp số Phần A: tạo một lần, không xóa khi chạy lại */
IF OBJECT_ID(N'dbo.s02_Answers', N'U') IS NULL
    CREATE TABLE dbo.s02_Answers
    (
        QuestionID  VARCHAR(10)    NOT NULL CONSTRAINT PK_s02_Answers PRIMARY KEY,
        Answer      NVARCHAR(200)  NULL,
        UpdatedAt   DATETIME2(0)   NOT NULL CONSTRAINT DF_s02_Answers_UpdatedAt DEFAULT (SYSDATETIME())
    );

COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    EXEC sys.sp_set_session_context @key = N'FIT4008_Lab02_GroupCode', @value = NULL;
    THROW;
END CATCH;

/* 5. Tổng kết để ghi vào nhật ký */
SELECT N'SANDBOX_READY' AS Stage, t.TableName, t.RowsNow, t.Expected,
       CASE WHEN t.RowsNow = t.Expected THEN N'OK' ELSE N'KHÁC' END AS Result
FROM (VALUES
    (N'dbo.s02_Tickets',              (SELECT COUNT(*) FROM dbo.s02_Tickets),              3568),
    (N'dbo.s02_OrderItems',           (SELECT COUNT(*) FROM dbo.s02_OrderItems),           3862),
    (N'dbo.s02_Payments',             (SELECT COUNT(*) FROM dbo.s02_Payments),             1962),
    (N'dbo.s02_Orders',               (SELECT COUNT(*) FROM dbo.s02_Orders),               1816),
    (N'dbo.s02_Customers',            (SELECT COUNT(*) FROM dbo.s02_Customers),             800),
    (N'dbo.s02_SessionSeats_NoFK',    (SELECT COUNT(*) FROM dbo.s02_SessionSeats_NoFK),    5963),
    (N'dbo.s02_RefundLog_* (4 bảng)', (SELECT COUNT(*) FROM dbo.s02_RefundLog_Tickets)
                                    + (SELECT COUNT(*) FROM dbo.s02_RefundLog_OrderItems)
                                    + (SELECT COUNT(*) FROM dbo.s02_RefundLog_Payments)
                                    + (SELECT COUNT(*) FROM dbo.s02_RefundLog_Orders),        0),
    (N'dbo.s02_ImportErrors',         (SELECT COUNT(*) FROM dbo.s02_ImportErrors),            0),
    (N'dbo.s02_ImportLog',            (SELECT COUNT(*) FROM dbo.s02_ImportLog),               0),
    (N'dbo.Staging_CustomerImport',   (SELECT COUNT(*) FROM dbo.Staging_CustomerImport),    300)
) AS t (TableName, RowsNow, Expected);

SELECT N'SANDBOX_READY' AS Stage, @GroupCode AS GroupCode, DB_NAME() AS CurrentDatabase,
       (SELECT COUNT(*) FROM dbo.s02_Answers) AS AnswersKept,
       IDENT_CURRENT(N'dbo.s02_Customers') AS CustomersIdentityNow,
       @@TRANCOUNT AS TranCount, SYSDATETIME() AS SetupAt;
GO
