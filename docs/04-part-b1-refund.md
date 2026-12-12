[← Trang bắt đầu](../README.md)

# Phần IV. Hoàn vé suất 6 (B1)

Viết trong `MSSV_lab02/s02_partB1_refund.sql`, ghi từng lần chạy vào `lab_log.md` và kết quả vào `s02_evidence.md`.

## 16. Thử thách một câu lệnh

Mỗi bảng **một** câu `UPDATE` theo tập hợp (không vòng lặp, không con trỏ), đúng nghi thức 4 bước, có `OUTPUT … INTO` bảng log riêng:

| Câu | Bảng | Từ → sang | Điều kiện | Log |
| --- | --- | --- | --- | --- |
| 1 | `s02_Tickets` | `VALID` → `CANCELLED` | vé của suất 6 | `s02_RefundLog_Tickets` |
| 2 | `s02_OrderItems` | `PAID` → `REFUNDED` | chi tiết đơn của các vé vừa hủy | `s02_RefundLog_OrderItems` |
| 3 | `s02_Payments` | `SUCCEEDED` → `REFUNDED` | đơn có chi tiết vừa hoàn, **chỉ** thanh toán `SUCCEEDED` | `s02_RefundLog_Payments` |
| 4 | `s02_Orders` | `PAID` → `REFUNDED` | đơn có chi tiết vừa hoàn và **không còn** chi tiết `PAID` nào khác (`NOT EXISTS`) | `s02_RefundLog_Orders` |

**Câu sau lấy nguồn từ log của câu trước** (ví dụ câu 2 chọn theo `s02_RefundLog_Tickets`, câu 4 theo `s02_RefundLog_OrderItems`). Như vậy câu sau không phụ thuộc vào trạng thái vừa bị đổi, và log trở thành danh sách bàn giao giữa các bước.

## 17. Nghi thức 4 bước có OUTPUT

Mẫu câu 1 có sẵn khung:

1. `SELECT` trước: xem tập dòng sẽ bị đổi.
2. `@ExpectedRows`: đếm số dòng kỳ vọng bằng **cùng** điều kiện.
3. `BEGIN TRAN` → `UPDATE … OUTPUT deleted.…, inserted.… INTO log` → lưu `@@ROWCOUNT` vào `@AffectedRows` **ngay** sau câu `UPDATE` → đếm số dòng log mới.
4. Kiểm tra **đúng tập ID và trạng thái trước/sau**, không thay đổi dòng ngoài phạm vi. `COMMIT` chỉ khi các kiểm tra đạt, `@AffectedRows = @ExpectedRows`, số dòng log **mới** bằng `@AffectedRows`, và lớn hơn 0; ngược lại `ROLLBACK`. In quyết định và `@@TRANCOUNT` sau đó.

Đếm log trước và sau để lấy chênh lệch, không dùng tổng log cũ thay cho log của lần chạy. Dùng `SET XACT_ABORT ON` và `TRY…CATCH`; trong `CATCH`, `IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;` rồi báo lại lỗi bằng `THROW`. Chỉ dùng log đã lưu sau một giao dịch thành công làm nguồn bàn giao.

Bốn câu là **bốn giao dịch riêng để luyện tập**, không phải giao dịch hoàn tiền nguyên khối của hệ thống thật. Nếu dừng giữa các câu thì B1 chưa hoàn tất; lưu trạng thái và chạy tiếp đúng thứ tự hoặc reset rồi làm lại.

Mỗi lần chạy có `BEGIN TRAN`, kể cả lần `ROLLBACK`, ghi một khối vào `lab_log.md`.

## 18. Đối chiếu tiền

Sau câu 4, tính tổng tiền hoàn hai cách: từ log chi tiết đơn (nối `dbo.OrderItems` để lấy `UnitPrice`; mỗi dòng là một vé, schema không có cột `Quantity`) và từ log thanh toán. Hai số phải bằng nhau và bằng đáp số A1.3. Self-check K3 kiểm số dòng, đúng tập ID, log và tiền.

## 19. Thử nghiệm: câu 3 thiếu lọc trạng thái

**Tùy chọn, không tính vào điểm bắt buộc.** Sau câu 2 và trước câu 3 đúng, thử một khối riêng có `TRY…CATCH`, `BEGIN TRAN` và luôn `ROLLBACK`: chạy câu 3 **bỏ** điều kiện `PaymentStatus = 'SUCCEEDED'` **trong giao dịch**. Ghi thông báo lỗi (Msg …, tên ràng buộc) và giải thích vì sao bị chặn, vì sao đó là điều tốt. Giữ nguyên `PaidAt`; các thanh toán chưa thành công có `PaidAt = NULL` sẽ vi phạm `CK_s02_Payments_PaidAt` khi bị đổi sang `REFUNDED`. Sau lỗi, chỉ `ROLLBACK` nếu `XACT_STATE() <> 0`, rồi kiểm `@@TRANCOUNT = 0`. Nếu bỏ qua, ghi “không thực hiện — thử nghiệm tùy chọn”.

Làm sai và đã `COMMIT`: chạy lại `scripts/s02_1_setup_sandbox.sql` rồi làm lại từ câu 1.

[Tiếp: Phần V. Nhập – làm sạch (B2)](05-part-b2-import.md)
