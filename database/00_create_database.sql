/* =====================================================================
   FIT4008 Lab01 | 00_create_database.sql
   Tạo CSDL EventPassDB_Core trên SQL Server của máy bạn (localhost).

   - Chạy khi đang kết nối HQTCSDL-Local (database nào cũng được, script tự USE master).
   - Collation Vietnamese_100_CI_AS để sắp xếp/tìm kiếm tiếng Việt đúng.
   - RECOVERY FULL để Buổi 8 thực hành được log backup.
   - Chạy lại an toàn: nếu CSDL đã có, script không tạo lại và không xóa dữ liệu.
   - CSDL EventPassDB_Benchmark (dữ liệu lớn) chỉ cần từ Buổi 4, chưa tạo ở đây.
   ===================================================================== */
SET NOCOUNT ON;
USE master;
GO

IF DB_ID(N'EventPassDB_Core') IS NULL
    CREATE DATABASE EventPassDB_Core COLLATE Vietnamese_100_CI_AS;
ELSE
    PRINT N'EventPassDB_Core đã có — không tạo lại. Muốn làm mới dữ liệu: chạy lại 01 rồi 02.';
GO

ALTER DATABASE EventPassDB_Core SET RECOVERY FULL;
GO

SELECT name             AS DatabaseName,
       collation_name   AS Collation,
       recovery_model_desc AS RecoveryModel,
       state_desc       AS State
FROM sys.databases
WHERE name = N'EventPassDB_Core';
GO
