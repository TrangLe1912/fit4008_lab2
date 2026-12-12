/* FIT4008 Lab01: dòng USE bên dưới được thêm để chạy đúng CSDL trong VS Code.
   Phần còn lại giữ nguyên bản EventPassDB Teaching Edition. */
USE EventPassDB_Core;
GO
/* =====================================================================
   EventPassDB – Teaching Edition | 01_schema_constraints.sql
   Tạo 14 bảng và toàn bộ ràng buộc nền của CSDL.

   - Chạy trong CSDL đích: EventPassDB_Core, EventPassDB_Benchmark
     hoặc CSDL của nhóm (vd. G01_EventPass).
   - Chạy lại được: script xóa các bảng cũ rồi tạo lại => MẤT DỮ LIỆU.
   - Tương thích SQL Server 2019 trở lên (2022, 2025).
   - CHỦ ĐÍCH: ngoài các index do PRIMARY KEY / UNIQUE tạo ra và 3
     filtered unique index, KHÔNG có nonclustered index nào trên cột
     khóa ngoại. Buổi 4 để sinh viên tự đo và bổ sung.
   ===================================================================== */
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;   -- bắt buộc với bảng có filtered index
GO

IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb')
BEGIN
    RAISERROR(N'Hãy chọn CSDL đích (vd. USE EventPassDB_Core;) trước khi chạy script này.', 16, 1);
    SET NOEXEC ON;   -- các batch phía sau chỉ biên dịch, không thực thi
END
GO

/* ---------- 1. Xóa bảng cũ theo thứ tự phụ thuộc ---------- */
DROP TABLE IF EXISTS dbo.TicketScans;
DROP TABLE IF EXISTS dbo.Tickets;
DROP TABLE IF EXISTS dbo.Payments;
DROP TABLE IF EXISTS dbo.OrderItems;
DROP TABLE IF EXISTS dbo.Orders;
DROP TABLE IF EXISTS dbo.SessionSeats;
DROP TABLE IF EXISTS dbo.TicketTypes;
DROP TABLE IF EXISTS dbo.Seats;
DROP TABLE IF EXISTS dbo.EventSessions;
DROP TABLE IF EXISTS dbo.Events;
DROP TABLE IF EXISTS dbo.Customers;
DROP TABLE IF EXISTS dbo.Venues;
DROP TABLE IF EXISTS dbo.Organizers;
DROP TABLE IF EXISTS dbo.AuditLogs;
GO

/* ---------- 2. Danh mục: đơn vị tổ chức, địa điểm, ghế ---------- */
CREATE TABLE dbo.Organizers
(
    OrganizerID     INT IDENTITY(1,1)   NOT NULL,
    OrganizerName   NVARCHAR(150)       NOT NULL,
    CONSTRAINT PK_Organizers PRIMARY KEY (OrganizerID),
    CONSTRAINT UQ_Organizers_Name UNIQUE (OrganizerName)
);

CREATE TABLE dbo.Venues
(
    VenueID         INT IDENTITY(1,1)   NOT NULL,
    VenueName       NVARCHAR(150)       NOT NULL,
    City            NVARCHAR(100)       NOT NULL,
    CONSTRAINT PK_Venues PRIMARY KEY (VenueID),
    CONSTRAINT UQ_Venues_Name_City UNIQUE (VenueName, City)
);

/* Ghế vật lý của một địa điểm, dùng lại cho mọi suất diễn tại địa điểm đó. */
CREATE TABLE dbo.Seats
(
    SeatID          INT IDENTITY(1,1)   NOT NULL,
    VenueID         INT                 NOT NULL,
    Section         VARCHAR(10)         NOT NULL,   -- VIP, A, B, C
    RowLabel        VARCHAR(5)          NOT NULL,   -- A, B, ..., Z, AA, ...
    SeatNo          SMALLINT            NOT NULL,
    CONSTRAINT PK_Seats PRIMARY KEY (SeatID),
    CONSTRAINT FK_Seats_Venues FOREIGN KEY (VenueID) REFERENCES dbo.Venues (VenueID),
    CONSTRAINT UQ_Seats_Position UNIQUE (VenueID, Section, RowLabel, SeatNo),
    CONSTRAINT UQ_Seats_Seat_Venue UNIQUE (SeatID, VenueID),          -- đích của composite FK
    CONSTRAINT CK_Seats_SeatNo CHECK (SeatNo > 0)
);
GO

/* ---------- 3. Sự kiện, suất diễn, hạng vé ---------- */
CREATE TABLE dbo.Events
(
    EventID         INT IDENTITY(1,1)   NOT NULL,
    OrganizerID     INT                 NOT NULL,
    EventName       NVARCHAR(200)       NOT NULL,
    Status          VARCHAR(10)         NOT NULL CONSTRAINT DF_Events_Status DEFAULT ('DRAFT'),
    CreatedAt       DATETIME2(0)        NOT NULL CONSTRAINT DF_Events_CreatedAt DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Events PRIMARY KEY (EventID),
    CONSTRAINT FK_Events_Organizers FOREIGN KEY (OrganizerID) REFERENCES dbo.Organizers (OrganizerID),
    CONSTRAINT CK_Events_Status CHECK (Status IN ('DRAFT', 'PUBLISHED', 'COMPLETED', 'CANCELLED'))
);

CREATE TABLE dbo.EventSessions
(
    SessionID       INT IDENTITY(1,1)   NOT NULL,
    EventID         INT                 NOT NULL,
    VenueID         INT                 NOT NULL,
    StartAt         DATETIME2(0)        NOT NULL,
    Status          VARCHAR(10)         NOT NULL CONSTRAINT DF_EventSessions_Status DEFAULT ('SCHEDULED'),
    CONSTRAINT PK_EventSessions PRIMARY KEY (SessionID),
    CONSTRAINT FK_EventSessions_Events FOREIGN KEY (EventID) REFERENCES dbo.Events (EventID),
    CONSTRAINT FK_EventSessions_Venues FOREIGN KEY (VenueID) REFERENCES dbo.Venues (VenueID),
    CONSTRAINT UQ_EventSessions_Venue_Start UNIQUE (VenueID, StartAt),           -- một địa điểm không có hai suất cùng giờ
    CONSTRAINT UQ_EventSessions_Session_Event_Venue UNIQUE (SessionID, EventID, VenueID),  -- đích của composite FK
    CONSTRAINT CK_EventSessions_Status CHECK (Status IN ('SCHEDULED', 'ON_SALE', 'SOLD_OUT', 'COMPLETED', 'CANCELLED'))
);

CREATE TABLE dbo.TicketTypes
(
    TicketTypeID    INT IDENTITY(1,1)   NOT NULL,
    EventID         INT                 NOT NULL,
    TypeName        NVARCHAR(50)        NOT NULL,   -- VIP, STANDARD, ECONOMY
    BasePrice       DECIMAL(12,0)       NOT NULL,   -- VND
    CONSTRAINT PK_TicketTypes PRIMARY KEY (TicketTypeID),
    CONSTRAINT FK_TicketTypes_Events FOREIGN KEY (EventID) REFERENCES dbo.Events (EventID),
    CONSTRAINT UQ_TicketTypes_Event_Name UNIQUE (EventID, TypeName),
    CONSTRAINT UQ_TicketTypes_Type_Event UNIQUE (TicketTypeID, EventID),         -- đích của composite FK
    CONSTRAINT CK_TicketTypes_BasePrice CHECK (BasePrice >= 0)
);
GO

/* ---------- 4. Khách hàng (dữ liệu giả) ---------- */
CREATE TABLE dbo.Customers
(
    CustomerID      INT IDENTITY(1,1)   NOT NULL,
    FullName        NVARCHAR(100)       NOT NULL,
    Email           VARCHAR(254)        NOT NULL,   -- nhạy cảm
    Phone           VARCHAR(15)         NULL,       -- nhạy cảm
    DateOfBirth     DATE                NULL,       -- nhạy cảm
    CreatedAt       DATETIME2(0)        NOT NULL CONSTRAINT DF_Customers_CreatedAt DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Customers PRIMARY KEY (CustomerID),
    CONSTRAINT UQ_Customers_Email UNIQUE (Email),
    CONSTRAINT CK_Customers_Email CHECK (Email LIKE '%_@_%._%')
);
GO

/* ---------- 5. Trạng thái của một ghế trong một suất ----------
   Composite FK bảo đảm ghế thuộc ĐÚNG địa điểm của suất (R03)
   và hạng vé thuộc ĐÚNG sự kiện của suất. EventID, VenueID ở đây
   là dư thừa có chủ đích để khai báo các composite FK đó.          */
CREATE TABLE dbo.SessionSeats
(
    SessionSeatID       INT IDENTITY(1,1)   NOT NULL,
    SessionID           INT                 NOT NULL,
    EventID             INT                 NOT NULL,
    VenueID             INT                 NOT NULL,
    SeatID              INT                 NOT NULL,
    TicketTypeID        INT                 NOT NULL,
    Price               DECIMAL(12,0)       NOT NULL,   -- VND, giá hiện hành của ghế trong suất
    Status              VARCHAR(10)         NOT NULL CONSTRAINT DF_SessionSeats_Status DEFAULT ('AVAILABLE'),
    HoldByCustomerID    INT                 NULL,
    HoldUntil           DATETIME2(0)        NULL,
    CONSTRAINT PK_SessionSeats PRIMARY KEY (SessionSeatID),
    CONSTRAINT UQ_SessionSeats_Session_Seat UNIQUE (SessionID, SeatID),
    CONSTRAINT FK_SessionSeats_EventSessions FOREIGN KEY (SessionID, EventID, VenueID)
        REFERENCES dbo.EventSessions (SessionID, EventID, VenueID),
    CONSTRAINT FK_SessionSeats_Seats FOREIGN KEY (SeatID, VenueID)
        REFERENCES dbo.Seats (SeatID, VenueID),
    CONSTRAINT FK_SessionSeats_TicketTypes FOREIGN KEY (TicketTypeID, EventID)
        REFERENCES dbo.TicketTypes (TicketTypeID, EventID),
    CONSTRAINT FK_SessionSeats_HoldCustomer FOREIGN KEY (HoldByCustomerID)
        REFERENCES dbo.Customers (CustomerID),
    CONSTRAINT CK_SessionSeats_Price CHECK (Price >= 0),
    CONSTRAINT CK_SessionSeats_Status CHECK (Status IN ('AVAILABLE', 'ON_HOLD', 'SOLD')),
    CONSTRAINT CK_SessionSeats_Hold CHECK (
        (Status = 'ON_HOLD'  AND HoldByCustomerID IS NOT NULL AND HoldUntil IS NOT NULL)
     OR (Status <> 'ON_HOLD' AND HoldByCustomerID IS NULL     AND HoldUntil IS NULL))
);
GO

/* ---------- 6. Đơn hàng, chi tiết, thanh toán ---------- */
CREATE TABLE dbo.Orders
(
    OrderID         INT IDENTITY(1,1)   NOT NULL,
    CustomerID      INT                 NOT NULL,
    CreatedAt       DATETIME2(0)        NOT NULL CONSTRAINT DF_Orders_CreatedAt DEFAULT (SYSDATETIME()),
    Status          VARCHAR(10)         NOT NULL CONSTRAINT DF_Orders_Status DEFAULT ('PENDING'),
    CONSTRAINT PK_Orders PRIMARY KEY (OrderID),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID) REFERENCES dbo.Customers (CustomerID),
    CONSTRAINT CK_Orders_Status CHECK (Status IN ('PENDING', 'PAID', 'CANCELLED', 'REFUNDED'))
);

/* UnitPrice là giá tại thời điểm đặt, không đổi khi giá ghế thay đổi về sau. */
CREATE TABLE dbo.OrderItems
(
    OrderItemID     INT IDENTITY(1,1)   NOT NULL,
    OrderID         INT                 NOT NULL,
    SessionSeatID   INT                 NOT NULL,
    UnitPrice       DECIMAL(12,0)       NOT NULL,
    Status          VARCHAR(10)         NOT NULL CONSTRAINT DF_OrderItems_Status DEFAULT ('RESERVED'),
    CONSTRAINT PK_OrderItems PRIMARY KEY (OrderItemID),
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderID) REFERENCES dbo.Orders (OrderID),
    CONSTRAINT FK_OrderItems_SessionSeats FOREIGN KEY (SessionSeatID) REFERENCES dbo.SessionSeats (SessionSeatID),
    CONSTRAINT UQ_OrderItems_Order_Seat UNIQUE (OrderID, SessionSeatID),
    CONSTRAINT UQ_OrderItems_Item_Seat UNIQUE (OrderItemID, SessionSeatID),    -- đích của composite FK từ Tickets
    CONSTRAINT CK_OrderItems_UnitPrice CHECK (UnitPrice >= 0),
    CONSTRAINT CK_OrderItems_Status CHECK (Status IN ('RESERVED', 'PAID', 'CANCELLED', 'REFUNDED'))
);

/* Lưới an toàn: một ghế của một suất chỉ nằm trong tối đa một chi tiết đơn còn hiệu lực. */
CREATE UNIQUE NONCLUSTERED INDEX UX_OrderItems_ActiveSeat
    ON dbo.OrderItems (SessionSeatID)
    WHERE Status IN ('RESERVED', 'PAID');

/* Thanh toán chỉ là bản ghi mô phỏng trong DB, không gắn cổng thanh toán thật. */
CREATE TABLE dbo.Payments
(
    PaymentID       INT IDENTITY(1,1)   NOT NULL,
    OrderID         INT                 NOT NULL,
    Amount          DECIMAL(12,0)       NOT NULL,
    PaymentMethod   VARCHAR(20)         NOT NULL,
    PaymentStatus   VARCHAR(10)         NOT NULL CONSTRAINT DF_Payments_Status DEFAULT ('PENDING'),
    PaidAt          DATETIME2(0)        NULL,
    TransactionRef  VARCHAR(30)         NULL,       -- nhạy cảm (giả lập)
    CardLast4       CHAR(4)             NULL,       -- nhạy cảm (giả lập)
    CONSTRAINT PK_Payments PRIMARY KEY (PaymentID),
    CONSTRAINT FK_Payments_Orders FOREIGN KEY (OrderID) REFERENCES dbo.Orders (OrderID),
    CONSTRAINT CK_Payments_Amount CHECK (Amount >= 0),
    CONSTRAINT CK_Payments_Method CHECK (PaymentMethod IN ('CARD', 'EWALLET', 'BANK_TRANSFER')),
    CONSTRAINT CK_Payments_Status CHECK (PaymentStatus IN ('PENDING', 'SUCCEEDED', 'FAILED', 'REFUNDED')),
    CONSTRAINT CK_Payments_PaidAt CHECK (PaymentStatus NOT IN ('SUCCEEDED', 'REFUNDED') OR PaidAt IS NOT NULL),
    CONSTRAINT CK_Payments_CardLast4 CHECK (CardLast4 IS NULL
        OR (PaymentMethod = 'CARD' AND CardLast4 LIKE '[0-9][0-9][0-9][0-9]'))
);

CREATE UNIQUE NONCLUSTERED INDEX UX_Payments_TransactionRef
    ON dbo.Payments (TransactionRef)
    WHERE TransactionRef IS NOT NULL;
GO

/* ---------- 7. Vé điện tử và lượt quét ---------- */
CREATE TABLE dbo.Tickets
(
    TicketID        INT IDENTITY(1,1)   NOT NULL,
    OrderItemID     INT                 NOT NULL,
    SessionSeatID   INT                 NOT NULL,
    TicketCode      VARCHAR(20)         NOT NULL,
    Status          VARCHAR(10)         NOT NULL CONSTRAINT DF_Tickets_Status DEFAULT ('VALID'),
    IssuedAt        DATETIME2(0)        NOT NULL CONSTRAINT DF_Tickets_IssuedAt DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_Tickets PRIMARY KEY (TicketID),
    CONSTRAINT UQ_Tickets_OrderItem UNIQUE (OrderItemID),        -- mỗi chi tiết đơn phát hành tối đa một vé
    CONSTRAINT UQ_Tickets_Code UNIQUE (TicketCode),
    CONSTRAINT FK_Tickets_OrderItems FOREIGN KEY (OrderItemID, SessionSeatID)
        REFERENCES dbo.OrderItems (OrderItemID, SessionSeatID),   -- ghế của vé phải khớp ghế của chi tiết đơn
    CONSTRAINT CK_Tickets_Status CHECK (Status IN ('VALID', 'USED', 'CANCELLED'))
);

/* Lưới an toàn cuối cùng chống bán trùng (R10): mỗi ghế của suất chỉ có một vé VALID. */
CREATE UNIQUE NONCLUSTERED INDEX UX_Tickets_ValidSeat
    ON dbo.Tickets (SessionSeatID)
    WHERE Status = 'VALID';

CREATE TABLE dbo.TicketScans
(
    ScanID          INT IDENTITY(1,1)   NOT NULL,
    TicketID        INT                 NOT NULL,
    ScannedAt       DATETIME2(0)        NOT NULL CONSTRAINT DF_TicketScans_ScannedAt DEFAULT (SYSDATETIME()),
    Gate            VARCHAR(10)         NOT NULL,
    Result          VARCHAR(10)         NOT NULL,
    CONSTRAINT PK_TicketScans PRIMARY KEY (ScanID),
    CONSTRAINT FK_TicketScans_Tickets FOREIGN KEY (TicketID) REFERENCES dbo.Tickets (TicketID),
    CONSTRAINT CK_TicketScans_Result CHECK (Result IN ('ACCEPTED', 'DUPLICATE', 'INVALID'))
);
GO

/* ---------- 8. Nhật ký thay đổi (để trống; trigger buổi 6 ghi vào) ---------- */
CREATE TABLE dbo.AuditLogs
(
    AuditID         BIGINT IDENTITY(1,1) NOT NULL,
    TableName       SYSNAME              NOT NULL,
    RecordID        NVARCHAR(100)        NOT NULL,
    Action          VARCHAR(6)           NOT NULL,
    OldValue        NVARCHAR(MAX)        NULL,
    NewValue        NVARCHAR(MAX)        NULL,
    ChangedAt       DATETIME2(0)         NOT NULL CONSTRAINT DF_AuditLogs_ChangedAt DEFAULT (SYSDATETIME()),
    ChangedBy       SYSNAME              NOT NULL CONSTRAINT DF_AuditLogs_ChangedBy DEFAULT (USER_NAME()),
    CONSTRAINT PK_AuditLogs PRIMARY KEY (AuditID),
    CONSTRAINT CK_AuditLogs_Action CHECK (Action IN ('INSERT', 'UPDATE', 'DELETE'))
);
GO

/* ---------- 9. Kiểu bảng truyền danh sách ghế cho procedure (buổi 5, 7) ----------
   Vd. CREATE PROCEDURE dbo.usp_HoldSeats @CustomerID INT, @Seats dbo.SeatIdList READONLY ...
   Không xóa/tạo lại khi reset: procedure của sinh viên có thể đang dùng kiểu này.
   User khác muốn gọi procedure có tham số kiểu này cần: GRANT EXECUTE ON TYPE::dbo.SeatIdList TO <role>; */
IF TYPE_ID(N'dbo.SeatIdList') IS NULL
    CREATE TYPE dbo.SeatIdList AS TABLE (SessionSeatID INT NOT NULL PRIMARY KEY);
GO

PRINT N'EventPassDB: đã tạo 14 bảng, ràng buộc và kiểu dbo.SeatIdList trong CSDL ' + DB_NAME() + N'.';
GO
SET NOEXEC OFF;
GO
