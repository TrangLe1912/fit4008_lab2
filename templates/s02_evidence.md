# Lab02 — Minh chứng tự chạy

Họ tên: …  · MSSV: …  · Lớp: …  · `GroupCode`: `Gxx`
GitHub username: …  · Repo cá nhân được cấp: …

Mỗi con số phải có lần chạy của chính tôi. Dán kết quả dạng bảng hoặc chèn ảnh đặt trong `evidence/` (ảnh phải thấy tên database và thời điểm). Chưa chạy thì ghi `UNVERIFIED`.

## 1. Sandbox

- Bảng `SANDBOX_READY` của `s02_1_setup_sandbox.sql`: …

## 2. Phần B1 — Hoàn vé suất 6

| Câu | Bảng | Từ → sang | Kỳ vọng | `@@ROWCOUNT` | Số dòng log mới | Quyết định |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | `s02_Tickets` | VALID → CANCELLED | | | | |
| 2 | `s02_OrderItems` | PAID → REFUNDED | | | | |
| 3 | `s02_Payments` | SUCCEEDED → REFUNDED | | | | |
| 4 | `s02_Orders` | PAID → REFUNDED | | | | |

- Tiền tính từ log chi tiết đơn: …  · từ log thanh toán: …  · bằng đáp số A1.3 không: …
- Thử câu 3 thiếu lọc trạng thái (tùy chọn; nếu bỏ qua ghi rõ): thông báo lỗi (Msg …, tên ràng buộc …): …
- Giải thích của tôi về điều kiện lọc trạng thái, ràng buộc PaidAt và cách rollback khi lỗi: …
- Kết quả `@@TRANCOUNT` sau thử nghiệm (nếu có): …
- Người kiểm tra chéo / nhận xét / chưa đối chiếu: …

## 3. Phần B2 — Nhập – làm sạch

### B2.0 — Dự đoán trước khi chạy

| Lý do (theo §21) | Chiều chất lượng chính | Bảng đích chặn / chặn một phần / để lọt? Vì sao? |
| --- | --- | --- |
| 1. Thiếu họ tên | | |
| 2. Thiếu email | | |
| 3. Email sai định dạng | | |
| 4. Email đã có trong Customers | | |
| 5. SĐT sai | | |
| 6. Ngày sinh không chuyển được | | |
| 7. Ngày sinh ngoài miền | | |
| 8. Email trùng trong tệp | | |

- Chiều chưa thể kiểm chứng, lý do: …
- Dự đoán nào được điều chỉnh sau thảo luận, vì sao (giữ bảng dự đoán): …

### Kết quả thực chạy

| Lý do | Số dòng |
| --- | --- |
| Thiếu họ tên | |
| Thiếu email | |
| Email sai định dạng | |
| Email đã có trong Customers | |
| SĐT sai | |
| Ngày sinh không chuyển được | |
| Ngày sinh ngoài miền | |
| Email trùng trong tệp | |
| **Tổng (DISTINCT ImportRowID)** | |

- Phép cân: nguồn … = đã nhập … + bị loại …
- Đối soát trước COMMIT: ánh xạ email log mới về ImportRowID hợp lệ …; mã thiếu …; mã thừa …; mã giao nhau …; kiểm số lần xuất hiện …
- `s02_Customers`: 800 → …
- Vì sao đủ số lượng vẫn có thể sai tập dòng? Ví dụ/kết quả của tôi: …
- Vì sao kiểm tra trước không thay thế ràng buộc? Nêu một lỗi có thể lọt qua ràng buộc: …
- Một dòng tôi chọn để giải thích kỹ (ImportRowID, giá trị gốc, lý do, vì sao lý do đó đứng trước): …
- CSV bảng lỗi: `evidence/s02_import_errors.csv`

## 4. Self-check

Dán bảng tổng hợp K1–K5 và dòng `SELF_CHECK` của lần chạy cuối: …
