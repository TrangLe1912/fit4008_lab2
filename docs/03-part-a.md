[← Trang bắt đầu](../README.md)

# Phần III. Truy vấn (Phần A)

Viết truy vấn trong `MSSV_lab02/s02_partA.sql`, ghi dự đoán và kết quả vào `MSSV_lab02/s02_partA.md`. Phần A **chỉ đọc**; câu DML duy nhất là khối ghi đáp số vào `s02_Answers` ở cuối file.

## 11. A1 — Truy vấn nhiều bảng

| Câu | Yêu cầu | Ghi đáp số |
| --- | --- | --- |
| A1.1 | Vé `VALID` của suất 6 theo hạng vé | `VIP;STANDARD;ECONOMY` |
| A1.2 | Số đơn và số khách bị ảnh hưởng | `SoDon;SoKhach` |
| A1.3 | Tổng tiền hoàn, tính **hai cách** rồi đối soát: từ vé/chi tiết đơn và từ `Payments` `SUCCEEDED` | `SoTien` |
| A1.4 | Khách suất 6 có vé `VALID` ở suất khác (`EXISTS`); riêng suất 7 | `SuatKhac;Suat7` |
| A1.5 | Khách chưa có đơn nào (`NOT EXISTS`) | `SoKhach` |
| A1.6 | Đơn suất 6 có hơn một lần thanh toán; số dòng khi `JOIN` thẳng `Payments` | `SoDon;SoDongJoin` |

Gợi ý: nối `TicketTypes` theo cả `TicketTypeID` và `EventID`; đếm đơn, khách bằng `COUNT(DISTINCT …)`. A1.3 cách thứ hai không `JOIN` thẳng `Payments` vào chi tiết đơn; A1.6 giải thích vì sao cách `JOIN` thẳng cho số sai (quy tắc 4).

## 12. A2 — Đóng R03

Viết truy vấn `NOT EXISTS` phát hiện dòng `SessionSeats` lệch ở **một trong ba** điều kiện: bộ suất–sự kiện–địa điểm không có trong `EventSessions`; ghế không thuộc địa điểm của suất; hạng vé không thuộc sự kiện của suất. Chạy cùng truy vấn trên `dbo.SessionSeats` và `dbo.s02_SessionSeats_NoFK` (bảng sao không có composite FK, có dòng sai cài sẵn). Ghi `Core;NoFK`, rồi giải thích vì sao bảng gốc sạch.

## 13. A3 — Window function

| Câu | Yêu cầu | Ghi đáp số |
| --- | --- | --- |
| A3.1 | Xếp hạng khách suất 6 theo tiền hoàn bằng `ROW_NUMBER` và `RANK`, lọc hạng ≤ 8; viết một câu đề xuất nên chọn ai | `RowNumber;Rank` (số khách) |
| A3.2 | Lũy kế quỹ hoàn 300 triệu theo thứ tự mua (`SUM() OVER (ORDER BY CreatedAt, OrderID ROWS UNBOUNDED PRECEDING)`): bao nhiêu đơn được hoàn đủ | `SoDon;LuyKe` |
| A3.3 | `ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY CreatedAt, OrderID)` trên **toàn bộ** `dbo.Orders` | `SoDonMax;CustomerID;SoKhach` |

Window function được tính sau `WHERE`: muốn lọc theo hạng, bọc trong CTE rồi lọc ở câu ngoài. Thêm `OrderID` vào `ORDER BY` để thứ tự là duy nhất.

Tự học, không chấm: báo cáo cho ban tổ chức theo hạng vé (số vé, số khách, tiền hoàn, số khách đã có vé suất 7).

## 14. Ghi đáp số

Cuối `s02_partA.sql` có khối `BEGIN TRANSACTION … DELETE … INSERT … COMMIT` vào `dbo.s02_Answers`. Điền số theo định dạng trong chú thích, ngăn bằng dấu `;`. Dấu chấm, phẩy phân cách hàng nghìn và chữ `đ` được bỏ qua khi chấm. Sửa và chạy lại khối này bao nhiêu lần cũng được; `RowsInserted` phải là 10.

## 15. Tự kiểm tra bằng s02_3_self_check

Chạy cả file `scripts/s02_3_self_check.sql` (chỉ đọc) sau mỗi phần. Bảng tổng hợp:

| Mục | Kiểm tra |
| --- | --- |
| K1 | Bảng nguồn và bảng trung gian không đổi kể từ lúc chạy `s02_1` |
| K2 | Đáp số Phần A: số câu PASS / 10 |
| K3 | B1: số dòng, đúng tập dòng, log khớp, tiền hoàn |
| K4 | B2: số dòng theo từng lý do, đúng tập dòng, dữ liệu đã nhập, phép cân |
| K5 | `@@TRANCOUNT` = 0 |

Các bảng chi tiết sau đó cho biết câu nào `CHƯA ĐÚNG` và gợi ý cần làm. Self-check so đáp số bằng mã băm, nên chỉ báo đúng hoặc chưa đúng, không cho biết đáp án. Dán kết quả K2 vào `s02_partA.md`.

[Tiếp: Phần IV. Hoàn vé suất 6 (B1)](04-part-b1-refund.md)
