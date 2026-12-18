[← Trang bắt đầu](../README.md)

# Phần III. Truy vấn (Phần A)

Viết truy vấn trong `MSSV_lab02/s02_partA.sql`, ghi dự đoán và kết quả vào `MSSV_lab02/s02_partA.md`. Phần A **chỉ đọc**; câu DML duy nhất là khối ghi đáp số vào `s02_Answers` ở cuối file.

**Làm ở nhà, commit và push trước Buổi 3.** Đầu Buổi 3, lớp ôn phần "đọc đúng" bằng chính đáp số và giải thích của bạn.

| Nhóm | Câu | Khuôn tư duy cần dùng |
| --- | --- | --- |
| **Bắt buộc (8 câu)** | A1.1–A1.6, A2, A3.3 | Mỗi dòng kết quả là cái gì? Chỉ cần biết có/không (`EXISTS`)? Đánh số trong từng nhóm (`ROW_NUMBER`) |
| Nâng cao | A3.1, A3.2 | Đồng hạng (`RANK`), lũy kế theo thứ tự (`SUM() OVER … ROWS`) |

Chưa làm câu nâng cao thì để trống đáp số; K2 sẽ báo hai câu đó chưa nộp hoặc chưa đúng; điều này không ảnh hưởng phần bắt buộc.

## 11. A1 — Truy vấn nhiều bảng

| Câu | Yêu cầu | Ghi đáp số |
| --- | --- | --- |
| A1.1 | Vé `VALID` của suất 6 theo hạng vé | `VIP;STANDARD;ECONOMY` |
| A1.2 | Số đơn và số khách bị ảnh hưởng | `SoDon;SoKhach` |
| A1.3 | Tổng tiền hoàn, tính **hai cách** rồi đối soát: từ vé/chi tiết đơn và từ `Payments` `SUCCEEDED` | `SoTien` |
| A1.4 | Khách suất 6 có vé `VALID` ở suất khác (`EXISTS`); riêng suất 7 | `SuatKhac;Suat7` |
| A1.5 | Khách chưa có đơn nào (`NOT EXISTS`) | `SoKhach` |
| A1.6 | Trong tập đơn có vé `VALID` suất 6: đếm đơn có hơn một bản ghi `Payments` (mọi trạng thái); đếm dòng khi nối các vé `VALID` suất 6 → chi tiết đơn → **mọi** bản ghi `Payments` của đơn | `SoDon;SoDongJoin` |

Gợi ý: nối `TicketTypes` theo cả `TicketTypeID` và `EventID`; đếm đơn, khách bằng `COUNT(DISTINCT …)`. A1.3 cách thứ hai không `JOIN` thẳng `Payments` vào chi tiết đơn; A1.6 giải thích vì sao cách `JOIN` thẳng cho số sai (quy tắc 4).

## 12. A2 — Kiểm tra khóa ngoại ghép (R03)

R03 là rủi ro ghế bị gắn sai suất, địa điểm hoặc sự kiện; các khóa ngoại ghép của Lab01 bảo vệ quan hệ này.

Viết truy vấn `NOT EXISTS` phát hiện dòng `SessionSeats` lệch ở **một trong ba** điều kiện: bộ suất–sự kiện–địa điểm không có trong `EventSessions`; ghế không thuộc địa điểm của suất; hạng vé không thuộc sự kiện của suất. Chạy cùng truy vấn trên `dbo.SessionSeats` và `dbo.s02_SessionSeats_NoFK` (bảng sao không có composite FK, có dòng sai cài sẵn). Ghi `Core;NoFK`, rồi giải thích vì sao bảng gốc sạch.

## 13. A3 — Window function (A3.3 bắt buộc; A3.1, A3.2 nâng cao)

| Câu | Yêu cầu | Ghi đáp số |
| --- | --- | --- |
| A3.1 *(nâng cao)* | Xếp hạng khách suất 6 theo tiền hoàn bằng `ROW_NUMBER` và `RANK`, lọc hạng ≤ 8; viết một câu đề xuất nên chọn ai | `RowNumber;Rank` (số khách) |
| A3.2 *(nâng cao)* | Lũy kế quỹ hoàn 300 triệu theo thứ tự mua (`SUM() OVER (ORDER BY CreatedAt, OrderID ROWS UNBOUNDED PRECEDING)`): bao nhiêu đơn được hoàn đủ | `SoDon;LuyKe` |
| A3.3 | `ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY CreatedAt, OrderID)` trên **toàn bộ** `dbo.Orders` | `SoDonMax;CustomerID;SoKhach` |

Window function được tính sau `WHERE`: muốn lọc theo hạng, bọc trong CTE rồi lọc ở câu ngoài. A3.1: cộng tiền hoàn **theo khách** trước khi xếp hạng. Dùng `ROW_NUMBER() OVER (ORDER BY TienHoan DESC, CustomerID)` để chọn đúng 8 người; dùng `RANK() OVER (ORDER BY TienHoan DESC)` để giữ đồng hạng theo tiền. Không thêm `CustomerID` vào `RANK`, vì khi đó người cùng tiền sẽ không còn đồng hạng.

A3.2: chỉ xét các đơn có vé `VALID` suất 6, cộng tiền hoàn theo đơn trước khi tính lũy kế; hoàn theo thứ tự `CreatedAt, OrderID`, dừng ở đơn đầu tiên vượt quỹ, không bỏ qua đơn lớn để chọn đơn sau. A3.3 xét toàn bộ `Orders`.

**Tư duy A3.2 (nâng cao):** trước khi chạy, dự đoán điều gì xảy ra khi hai đơn cùng `CreatedAt` nếu dùng `RANGE` chỉ sắp theo thời điểm, hoặc dùng `ROWS` nhưng chưa quy định thứ tự giữa các đơn đồng thời. Vì sao cần `ROWS` và `OrderID` để hoàn từng đơn theo thứ tự nghiệp vụ? Ghi 2–3 câu trong `s02_partA.md`; không cần thêm truy vấn hay đáp số K2.

Tự học, không chấm: báo cáo cho ban tổ chức theo hạng vé (số vé, số khách, tiền hoàn, số khách đã có vé suất 7).

## 14. Ghi đáp số

Cuối `s02_partA.sql` có khối `BEGIN TRANSACTION … DELETE … INSERT … COMMIT` vào `dbo.s02_Answers`. Điền số theo định dạng trong chú thích, ngăn bằng dấu `;`. Dấu chấm, phẩy phân cách hàng nghìn và chữ `đ` được bỏ qua khi chấm. Sửa và chạy lại khối này bao nhiêu lần cũng được; `RowsInserted` phải là 10.

## 15. Tự kiểm tra bằng s02_3_self_check

Chạy cả file `scripts/s02_3_self_check.sql` (chỉ đọc) sau mỗi phần. Bảng tổng hợp:

| Mục | Kiểm tra |
| --- | --- |
| K1 | Bảng nguồn và bảng trung gian không đổi kể từ lúc chạy `s02_1` |
| K2 | Đáp số Phần A: số câu PASS / 10 (đạt yêu cầu bắt buộc khi 8 câu A1.1–A1.6, A2, A3.3 đều đúng) |
| K3 | B1: số dòng, đúng tập dòng, log khớp, tiền hoàn |
| K4 | B2: số dòng theo từng lý do, đúng tập dòng, dữ liệu đã nhập, phép cân |
| K5 | `@@TRANCOUNT` = 0 |

Các bảng chi tiết sau đó cho biết câu nào `CHƯA ĐÚNG` và gợi ý cần làm. Self-check so đáp số bằng mã băm và báo đúng hoặc chưa đúng. Đây là công cụ phản hồi; điểm còn dựa trên truy vấn, giải thích và minh chứng tự chạy, không chỉ chuỗi đáp số. K3/K4 báo `CHƯA LÀM` khi chưa thực hiện B1/B2 là bình thường. K5 chỉ phản ánh kết nối đang chạy self-check; vẫn kiểm tra `@@TRANCOUNT` ở từng cửa sổ đã DML. Dán kết quả K2 vào `s02_partA.md`.

[Tiếp: Phần IV. Hoàn vé suất 6 (B1)](04-part-b1-refund.md)
