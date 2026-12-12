# database/

Nếu nguồn Lab01 còn đúng, chạy `99` → `04`, rồi setup sandbox. Chỉ dựng lại khi cần, theo thứ tự (mỗi file chạy cả file): `00_create_database.sql` (chỉ khi chưa có CSDL) → `01_schema_constraints.sql` → `02_seed_core.sql` → `99_verify.sql` → `04_seed_lab02_staging.sql`. Hướng dẫn: [Phần 0](../docs/02-preparation.md).

| File | Việc |
| --- | --- |
| `00_create_database.sql` | Tạo `EventPassDB_Core` (collation `Vietnamese_100_CI_AS`, RECOVERY FULL) |
| `01_schema_constraints.sql` | Xóa và tạo lại 14 bảng nguồn cùng ràng buộc — **mất dữ liệu cũ**, giữ các bảng `s01_*`, `s02_*` |
| `02_seed_core.sql` | Nạp dữ liệu giả, tất định (SessionSeats 5960 dòng) |
| `99_verify.sql` | Kiểm tra 22 mục, chỉ đọc. Đạt: 22/22 PASS |
| `04_seed_lab02_staging.sql` | Tạo lại `dbo.Staging_CustomerImport` (300 dòng giả) cho Phần B2. Đạt: 9/9 PASS (L2A–L2I) |

`00`, `01`, `02`, `99` giống hệt Lab01 (dòng đầu file vẫn ghi "Lab01"). `04` phải chạy **sau** `02`: 15 dòng của tệp cố ý trùng email với khách 1–15 đã có.
