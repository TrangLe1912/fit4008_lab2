# Changelog

## 0.1 – Bản dựng thử (12/12/2026)

- Dựng theo khuôn Lab01 v1.1: mỗi sinh viên một repo, nộp `MSSV_lab02/`, `GroupCode` chỉ là nhãn sandbox.
- `database/` 00, 01, 02, 99 chép nguyên từ Lab01; thêm `04_seed_lab02_staging.sql` (bảng `dbo.Staging_CustomerImport` 300 dòng, kiểm L2A–L2I).
- `s02_1_setup_sandbox.sql`: preflight, bản sao `s02_*` của Tickets, OrderItems, Payments, Orders, Customers; 4 bảng log hoàn vé; bảng lỗi và log nhập; `s02_SessionSeats_NoFK` có 3 dòng sai; `s02_Answers` giữ lại khi chạy lại; chụp dấu vân tay bảng nguồn.
- `s02_3_self_check.sql`: K1 bảng nguồn không đổi, K2 đáp số Phần A (so bằng mã băm), K3 B1, K4 B2, K5 `@@TRANCOUNT`.
- Mẫu bài nộp Phần A, B1, B2, safety card v2, nhật ký, minh chứng, checklist.
- Mọi đáp số đã được tái hiện bằng mô phỏng dữ liệu seed; **chưa chạy trên SQL Server**.
