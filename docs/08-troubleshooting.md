[← Trang bắt đầu](../README.md)

# Phần VIII. Xử lý lỗi thường gặp

Lỗi kết nối và dựng CSDL: xem [xử lý lỗi của Lab00](https://github.com/TrangLe1912/fit4008_lab0_set_up) và [của Lab01](https://github.com/TrangLe1912/fit4008_lab1/blob/main/docs/10-troubleshooting.md). Bảng dưới chỉ gồm lỗi riêng của Lab02.

## 28. Lỗi khi chuẩn bị

| Hiện tượng | Nguyên nhân có thể | Cách xử lý |
| --- | --- | --- |
| `04` báo `Hãy chọn CSDL đích…` | Chưa có `EventPassDB_Core` | Chạy `00` → `01` → `02` → `99` trước |
| `04` báo `Chưa có khách 1–15…` | Chạy `04` trước `02` | Chạy `02` rồi chạy lại `04` |
| `04` có mục L2 FAIL | Script bị sửa, hoặc chạy một phần file | Tải lại file từ repo, chạy lại cả file. Còn FAIL: báo CẦN HỖ TRỢ kèm bảng kết quả |
| Lỗi 51000 `Hãy sửa @GroupCode…` | Chưa sửa `N'Gxx'` hoặc sai dạng G + 2 chữ số | Sửa thành mã nhóm, ví dụ `N'G07'` |
| Lỗi 51001 `Chưa có bảng EventPassDB` | Chưa làm Phần 0 | [Phần II §7](02-preparation.md#7-làm-mới-eventpassdb_core) |
| Lỗi 51002 `Chưa có bảng trung gian` | Chưa chạy `04` | Chạy `database/04_seed_lab02_staging.sql` |
| Lỗi 51003 `Bảng nguồn không còn ở trạng thái gốc` | Dữ liệu nguồn đã bị sửa | Chạy lại `01` → `02` → `99` → `04`, rồi `s02_1` |
| Lỗi 51005 / 51006 | Còn giao dịch mở hoặc setup dở dang | Kiểm `@@TRANCOUNT` / `XACT_STATE()` ở cửa sổ đó; rollback nếu cần, rồi chạy lại cả `s02_1` |
| Lỗi 51004 `Phần kiểm tra ở đầu script chưa qua` | Một lỗi 51000–51003 ở phía trên | Sửa lỗi đó, chạy lại **cả** file |

## 29. Lỗi khi làm nhiệm vụ

| Hiện tượng | Nguyên nhân có thể | Cách xử lý |
| --- | --- | --- |
| Lỗi 51200 / 51201 khi chạy self-check | Chưa chạy `s02_1` | Chạy `scripts/s02_1_setup_sandbox.sql` |
| Lỗi 51310 / 51320 | Cửa sổ B1/B2 còn giao dịch mở | Kết thúc giao dịch hiện có trước khi chạy bài |
| Lỗi 51321 | B2 không còn trạng thái ban đầu | Lưu minh chứng; reset `s02_1` rồi chạy lại B1 và B2 |
| B1: một câu báo `ExpectedRows = 0`, `Decision = ROLLBACK` | Điều kiện vẫn là `1 = 0`; câu trước chưa `COMMIT` nên log nguồn còn trống; hoặc câu này đã làm xong ở lần chạy trước | Kiểm dòng `TODO` của câu; xem bảng kết quả của câu trước; câu đã xong thì bỏ qua, vô hại |
| B1: `OutsideRows > 0`, `Decision = ROLLBACK` | Tập mục tiêu có dòng sai trạng thái cũ hoặc ngoài phạm vi | Xem bảng "trạng thái trong tập" của câu đó, sửa điều kiện rồi chạy lại |
| B2: `CHƯA ĐIỀN ĐỦ`, `Decision = ROLLBACK` | TODO 1, 2 hoặc 3 chưa phát hiện được dòng nào | Điền đủ TODO 1–3, chạy lại cả file |
| B2: `PhepCan = CHƯA CÂN`, `Decision = ROLLBACK` | TODO 4 còn `NULL`, hoặc đếm số lỗi thay vì số dòng nguồn bị loại | Đếm theo khóa của dòng nguồn trong bảng lỗi |
| K1 FAIL | Đã sửa bảng nguồn hoặc bảng trung gian | Dừng, ghi lại câu lệnh đã chạy. Làm mới: `01` → `02` → `99` → `04` → `s02_1` |
| K2 `CHƯA NỘP` dù đã chạy khối ghi đáp số | Khối chưa `COMMIT`, hoặc để chuỗi rỗng | Kiểm `RowsInserted` = 10 và `@@TRANCOUNT` = 0 |
| K3 / K4 FAIL và đã `COMMIT` sai | Sai điều kiện, hoặc chạy lại câu đã chạy | Lưu minh chứng; chạy lại `s02_1` rồi làm lại **cả B1 và B2**. Reset xóa kết quả cả hai phần, giữ đáp số A |
| Msg 547 `The UPDATE statement conflicted with the CHECK constraint` | Câu 3 B1 thiếu lọc `SUCCEEDED` (bẫy cố ý), hoặc ghi trạng thái không hợp lệ | Ghi tên ràng buộc vào minh chứng, `ROLLBACK`, thêm điều kiện lọc |
| Msg 2627 `Violation of UNIQUE KEY constraint 'UQ_s02_Customers_Email'` | Nhập dòng có email đã có hoặc trùng trong tệp | Kiểm lại lý do 4 và 8 |
| Msg 2628 `String or binary data would be truncated` | Nhập số điện thoại dài quá 15 ký tự | Kiểm lại lý do 5 |
| B2 ra 196 dòng nhập / 104 dòng loại; thiếu một lỗi ngày | Chỉ TRY_CONVERT mà chưa kiểm khuôn chuỗi; SQL Server có thể nhận dấu phân cách khác | Kiểm LEN = 10 và LIKE đúng yyyy-MM-dd hoặc dd/MM/yyyy trước khi chọn kiểu 23/103; xem §22 Phần B2 |
| Msg 241 `Conversion failed when converting date…` | Dùng `CONVERT` thay vì `TRY_CONVERT`, hoặc sai kiểu ngày | Dùng `TRY_CONVERT(date, …, 23)` và `… 103` |
| Câu lệnh treo | Một cửa sổ khác còn giao dịch chưa kết thúc | Ở cửa sổ đó chạy `SELECT @@TRANCOUNT;` rồi `ROLLBACK TRANSACTION;` nếu > 0 |
| `Invalid object name 'dbo.s02_…'` (208) | Sai database, hoặc chưa chạy `s02_1` | `SELECT DB_NAME();` phải là `EventPassDB_Core` |
| Chỉ thấy một bảng kết quả | VS Code chỉ hiện bảng đầu | Cuộn trong khung Results, mở tab **Messages** |

[Tiếp: Phần IX. Bảng sandbox](09-sandbox-objects.md)
