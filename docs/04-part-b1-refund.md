[← Trang bắt đầu](../README.md)

# Phần IV. Hoàn vé suất 6 (B1)

Làm trên lớp Buổi 3. Sao chép mẫu vào `MSSV_lab02/s02_partB1_refund.sql`, ghi từng lần chạy vào `lab_log.md` và kết quả vào `s02_evidence.md`.

## 16. Thử thách: mỗi bảng một câu lệnh

Hoàn vé là bốn câu `UPDATE` theo tập hợp (không vòng lặp, không con trỏ), mỗi câu một giao dịch, có `OUTPUT … INTO` bảng log riêng:

| Câu | Bảng | Từ → sang | Bạn cần quyết định | Log |
| --- | --- | --- | --- | --- |
| 1 | `s02_Tickets` | `VALID` → `CANCELLED` | Vé nào thuộc diện hủy? | `s02_RefundLog_Tickets` |
| 2 | `s02_OrderItems` | `PAID` → `REFUNDED` | Chi tiết đơn nào, lấy từ đâu? | `s02_RefundLog_OrderItems` |
| 3 | `s02_Payments` | `SUCCEEDED` → `REFUNDED` | Thanh toán nào, **chỉ ở trạng thái nào**? | `s02_RefundLog_Payments` |
| 4 | `s02_Orders` | `PAID` → `REFUNDED` | Đơn nào được chuyển, đơn nào phải giữ? | `s02_RefundLog_Orders` |

**Câu sau lấy nguồn từ log của câu trước** (câu 2 chọn theo `s02_RefundLog_Tickets`, câu 3 và câu 4 theo `s02_RefundLog_OrderItems`). Câu sau không phụ thuộc vào trạng thái vừa bị đổi, và log trở thành danh sách bàn giao giữa các bước.

## 17. Khung có sẵn: bạn chỉ điền tập mục tiêu

Mỗi câu trong mẫu đã viết sẵn nghi thức 4 bước. Bạn điền **một** chỗ: điều kiện `WHERE` của khối ① (dòng có `TODO`). Khối ① đưa mã các dòng cần đổi vào biến bảng `@MucTieu`; mọi bước sau dùng lại đúng tập đó.

| Bước | Trong mẫu | Bạn làm gì |
| --- | --- | --- |
| ① Chọn tập mục tiêu | `INSERT @MucTieu … WHERE 1 = 0` | **Thay `1 = 0` bằng điều kiện đúng** |
| 1. SELECT trước | Xem 10 dòng đầu và phân bố trạng thái trong tập | Đọc: tập có đúng một trạng thái cũ không? |
| 2. Đếm kỳ vọng | `@ExpectedRows = COUNT(*)` của tập | Ghi số vào `lab_log.md` **trước** khi xem bước 3 |
| 3. Giao dịch + DML | `UPDATE … OUTPUT deleted.…, inserted.… INTO log`, lưu `@@ROWCOUNT` ngay sau đó | Đọc: `deleted` và `inserted` là gì? |
| 4. Kiểm sau → quyết định | Đếm log mới; `OutsideRows` = số dòng log nằm ngoài tập hoặc sai cặp trạng thái | Đọc bảng kết quả, giải thích quyết định |

Mẫu chỉ `COMMIT` khi: số dòng đổi bằng kỳ vọng, số dòng log mới bằng số dòng đổi, lớn hơn 0, và `OutsideRows = 0`. Ngược lại `ROLLBACK`. Lỗi giữa chừng được `TRY…CATCH` bắt và rollback.

**Trước khi chạy mỗi câu**, ghi dự đoán số dòng vào `lab_log.md` và giữ nguyên kể cả khi sai. Chạy **cả file**: câu đã làm xong không còn dòng mục tiêu nên tự `ROLLBACK`, vô hại.

Gợi ý cho từng câu:

- Câu 1: vé của suất 6 nằm ở đâu? Nhìn khối ①, bảng `SessionSeats` đã được nối sẵn.
- Câu 2: dùng `EXISTS` vào `s02_RefundLog_Tickets` (khuôn "chỉ cần biết có/không" của Buổi 2). Chi tiết đơn đã hoàn rồi có nên nằm trong tập không?
- Câu 3: một đơn có thể có nhiều lần thanh toán: thành công, thất bại, đang chờ. Hoàn tiền cho lần nào?
- Câu 4: một đơn có thể còn chi tiết khác thuộc suất khác vẫn `PAID`. Dùng `NOT EXISTS`.

Bốn câu là **bốn giao dịch riêng để luyện tập**, không phải giao dịch hoàn tiền nguyên khối của hệ thống thật. Nếu dừng giữa các câu thì B1 chưa hoàn tất; chạy tiếp đúng thứ tự hoặc reset rồi làm lại.

Mỗi lần chạy có `BEGIN TRAN`, kể cả lần `ROLLBACK`, ghi một khối vào `lab_log.md`.

## 18. Đối chiếu tiền

Khối cuối mẫu đã có sẵn: tổng tiền hoàn tính hai cách, từ log chi tiết đơn và từ log thanh toán. Hai số phải bằng nhau và bằng đáp số A1.3. Self-check K3 kiểm số dòng, đúng tập ID, log và tiền.

## 19. Câu hỏi "vì sao" (bắt buộc, ghi trong `s02_evidence.md`)

1. Câu 3: vì sao phải giữ điều kiện trạng thái thanh toán? Nếu bỏ điều kiện đó thì chuyện gì xảy ra với các thanh toán chưa thành công?
2. Câu 4: cho một ví dụ đơn **không** được chuyển `REFUNDED` dù có chi tiết vừa hoàn, và giải thích vì sao.
3. Một lần `ROLLBACK` của bạn (nếu có): `OutsideRows` hoặc số dòng nào cho bạn biết phải dừng?

### 19.1. Nâng cao: câu 3 thiếu lọc trạng thái

**Không bắt buộc.** Cuối câu 3 trong mẫu có một khối thử nghiệm đang để trong chú thích. Sau câu 2 và trước câu 3 đúng, bỏ chú thích, điền điều kiện đơn và **cố ý bỏ** điều kiện trạng thái, chạy riêng khối đó. Khối luôn `ROLLBACK`. Ghi thông báo lỗi (Msg …, tên ràng buộc) và giải thích vì sao bị chặn, vì sao đó là điều tốt. Gợi ý: các thanh toán chưa thành công có `PaidAt = NULL` sẽ vi phạm `CK_s02_Payments_PaidAt` khi bị đổi sang `REFUNDED`. Sau đó kiểm `@@TRANCOUNT = 0`.

Làm sai và đã `COMMIT`: chạy lại `scripts/s02_1_setup_sandbox.sql` rồi làm lại từ câu 1.

[Tiếp: Phần V. Nhập – làm sạch (B2)](05-part-b2-import.md)
