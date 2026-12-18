# Lab02 Phần A — Tìm đúng tập, đóng R03, xếp hạng và cộng dồn

Họ tên: …  · MSSV: …  · Lớp: …
GitHub username: …  · Repo cá nhân được cấp: …
Nhóm thảo luận / `GroupCode`: `Gxx` (chỉ là mã hoạt động trên lớp).

Truy vấn nằm trong `s02_partA.sql`. Ở đây ghi dự đoán, kết quả tự chạy và nhận xét. Ghi dự đoán **trước** khi chạy và giữ nguyên kể cả khi sai.

Làm ở nhà, push trước Buổi 3. **Bắt buộc:** A1.1–A1.6, A2, A3.3. **Nâng cao:** A3.1, A3.2 (để trống nếu không làm).

## A1. Truy vấn nhiều bảng

| Câu | Dự đoán của tôi | Kết quả tôi chạy được | Self-check | Nhận xét (một câu) |
| --- | --- | --- | --- | --- |
| A1.1 Vé VALID suất 6 theo hạng | | VIP … · STANDARD … · ECONOMY … | | |
| A1.2 Số đơn · số khách | | | | |
| A1.3 Tiền hoàn, cách 1 · cách 2 | | | | |
| A1.4 Khách có vé suất khác · suất 7 | | | | |
| A1.5 Khách chưa có đơn | | | | |
| A1.6 Đơn > 1 lần thanh toán · số dòng JOIN | | | | |

Ở A1.3 và A1.6: vì sao JOIN thẳng vào `Payments` làm sai tổng tiền? Trả lời bằng con số tôi chạy được: …

Ở A1.4: cách JOIN cho bao nhiêu dòng, cách `EXISTS` cho bao nhiêu khách, và vì sao khác nhau: …

## A2. Kiểm tra khóa ngoại ghép (R03)

| Bảng | Số dòng lệch | Dòng nào (SessionSeatID) và lệch kiểu gì |
| --- | --- | --- |
| `dbo.SessionSeats` | | |
| `dbo.s02_SessionSeats_NoFK` | | |

Vì sao bảng gốc ra con số đó mà bản sao thì không? Ràng buộc nào đang bảo vệ bảng gốc: …

## A3. Window functions

| Câu | Dự đoán | Kết quả | Self-check |
| --- | --- | --- | --- |
| A3.1 *(nâng cao)* Lọc ≤ 8: ROW_NUMBER · RANK | | | |
| A3.2 *(nâng cao)* Quỹ 300 triệu: số đơn · lũy kế | | | |
| A3.3 Số đơn nhiều nhất · khách · số khách ≥ 2 đơn | | | |

Ở A3.3, trong cùng một khách, đơn nào nhận số 1 và vì sao cần thêm `OrderID` vào `ORDER BY`: …

*Nâng cao (nếu làm):*

Ở A3.1, nếu ban tổ chức chỉ ưu tiên được 8 khách, tôi đề xuất dùng `ROW_NUMBER` hay `RANK`, vì sao (một câu): …

Ở A3.2, đề xuất của tôi với quỹ 300 triệu (một câu): …

Dự đoán khi hai đơn cùng `CreatedAt` nếu dùng `RANGE` chỉ sắp theo thời điểm, hoặc `ROWS` chưa có thứ tự phân giải đồng hạng: …

Vì sao cần `ROWS` và `OrderID`? Giải thích (2–3 câu): …

## Lỗi tôi đã gặp và cách sửa

- …

Kết quả self-check K2 lần cuối (dán bảng PHẦN A hoặc ảnh có `SELF_CHECK`): …
