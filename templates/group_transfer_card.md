# DML Safety Card v2 — Chuyển giao sang CSDL đồ án nhóm (B3)

Họ tên: …  · MSSV: …  · Lớp: …
GitHub username: …  · Repo cá nhân được cấp: …
Nhóm thảo luận / `GroupCode`: `Gxx`

CSDL đồ án: …  · Trạng thái: đã chạy thử / `UNVERIFIED` (chưa có dữ liệu, chỉ thiết kế)

Nâng cấp card của Lab01: thêm **ít nhất hai thao tác cập nhật theo tập hợp có `OUTPUT`** và **một quy trình nhập – làm sạch qua bảng trung gian** cho nghiệp vụ của nhóm.

## Thao tác 1 — Cập nhật theo tập hợp

| Mục | Nội dung |
| --- | --- |
| Bảng và nghiệp vụ | |
| Tập cần sửa (bằng lời) | |
| Tập cần sửa (T-SQL, `EXISTS`/CTE nếu cần) | |
| Số dòng kỳ vọng và truy vấn tạo ra nó | |
| `OUTPUT … INTO` bảng log nào, những cột nào | |
| Ràng buộc có thể chặn câu lệnh | |
| Tiêu chí `ROLLBACK` | |
| Câu kiểm chứng sau `COMMIT` (đối chiếu từ log) | |

## Thao tác 2 — Cập nhật theo tập hợp (lấy nguồn từ log của thao tác 1)

| Mục | Nội dung |
| --- | --- |
| Bảng và nghiệp vụ | |
| Nguồn: log của thao tác 1 | |
| Tập cần sửa (T-SQL) | |
| Số dòng kỳ vọng | |
| `OUTPUT … INTO` | |
| Tiêu chí `ROLLBACK` | |
| Câu kiểm chứng sau `COMMIT` | |

## Quy trình nhập – làm sạch

| Bước | Nội dung |
| --- | --- |
| Nguồn dữ liệu ngoài (loại tệp, ai gửi) | |
| Bảng trung gian (cột, kiểu chuỗi thô) | |
| Các lý do loại, theo thứ tự ưu tiên | |
| Chuẩn hóa / biến đổi (TRIM, LOWER, TRY_CONVERT kiểu …) | |
| `INSERT … SELECT` + `OUTPUT` vào log | |
| Phép cân dùng làm tiêu chí `COMMIT` | |

Phần tôi đóng góp vào ý tưởng/card: …

Lý do của tôi khi chọn tập cần sửa, thứ tự lý do loại và tiêu chí rollback: …

Thành viên cùng thảo luận (nếu có): …  · Người kiểm tra chéo (nếu có): …  · Nhận xét / chưa đối chiếu: …

Kết quả chạy ở card là do tôi thực hiện / `UNVERIFIED` (chưa tự chạy).

Không ghi dữ liệu cá nhân thật của khách hàng/người dùng nghiệp vụ, mật khẩu hay chuỗi kết nối. Dữ liệu minh họa phải là dữ liệu giả.
