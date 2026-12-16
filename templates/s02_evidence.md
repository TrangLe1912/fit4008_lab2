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

- Điều kiện tập mục tiêu tôi đã điền (chép nguyên văn): câu 1 … · câu 2 … · câu 3 … · câu 4 …
- Tiền tính từ log chi tiết đơn: …  · từ log thanh toán: …  · bằng đáp số A1.3 không: …

Câu hỏi "vì sao" (§19, bắt buộc):

1. Câu 3: vì sao phải giữ điều kiện trạng thái thanh toán? Nếu bỏ thì chuyện gì xảy ra với các thanh toán chưa thành công? …
2. Câu 4: một ví dụ đơn **không** được chuyển `REFUNDED` dù có chi tiết vừa hoàn (OrderID …), vì sao: …
3. Một lần `ROLLBACK` của tôi (nếu có): số nào cho tôi biết phải dừng? …

- Nâng cao (nếu làm): thử câu 3 thiếu lọc trạng thái — thông báo lỗi (Msg …, tên ràng buộc …): … · `@@TRANCOUNT` sau đó: …
- Người kiểm tra chéo / nhận xét / chưa đối chiếu: …

## 3. Phần B2 — Nhập – làm sạch

### B2.0 — Dự đoán trước khi chạy

Bắt buộc dùng ba chiều: Đầy đủ · Hợp lệ · Duy nhất. Nâng cao: thêm Nhất quán, Chính xác, Kịp thời.

| Lý do (theo §21) | Chiều chất lượng chính | Bảng đích chặn hay để lọt nếu nhập thẳng? Nhờ cơ chế nào? |
| --- | --- | --- |
| 1. Thiếu họ tên | | |
| 2. Thiếu email | | |
| 3. Email sai định dạng | | |
| 4. Email đã có trong Customers | | |
| 5. SĐT sai | | |
| 6. Ngày sinh không chuyển được | | |
| 7. Ngày sinh ngoài miền | | |
| 8. Email trùng trong tệp | | |

- Dự đoán nào được điều chỉnh sau thảo luận, vì sao (giữ bảng dự đoán): …
- Nâng cao (nếu làm): chiều chưa thể kiểm chứng từ tệp, lý do: …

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

- Bốn chỗ tôi đã điền (chép nguyên văn): TODO 1 … · TODO 2 … · TODO 3 … · TODO 4 …
- Bảng `B2 · tổng hợp`: Nguon … · KyVong … · DaNhap … · LogMoi … · BiLoai … · PhepCan … · ThieuMa … · GiaoNhau … · LogKhongKhop … · KhachCuDoi … · Decision …
- `s02_Customers`: 800 → …
- Một dòng tôi chọn để giải thích kỹ (ImportRowID, giá trị gốc, lý do, vì sao lý do đó đứng trước): …
- CSV bảng lỗi: `evidence/s02_import_errors.csv`

Câu hỏi "vì sao" (§23, bắt buộc):

1. Vì sao lý do 8 phải làm sau khi chuẩn hóa email và sau lý do 1–7? Một dòng sẽ bị xếp sai nếu làm ngược: …
2. Vì sao phép cân đúng số lượng vẫn chưa đủ để COMMIT? Bước đối soát nào bắt được lỗi mà phép cân bỏ sót: …
3. Một lỗi có thể lọt qua ràng buộc của bảng đích nếu không có bảng lỗi: …

## 4. Self-check

Dán bảng tổng hợp K1–K5 và dòng `SELF_CHECK` của lần chạy cuối: …
