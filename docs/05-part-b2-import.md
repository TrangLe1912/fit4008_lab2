[← Trang bắt đầu](../README.md)

# Phần V. Nhập – làm sạch (B2)

Làm trên lớp Buổi 3. Sao chép mẫu vào `MSSV_lab02/s02_partB2_import.sql`, ghi kết quả vào `s02_evidence.md`.

## 20. Dữ liệu nguồn

`dbo.Staging_CustomerImport` (do `04` tạo) có 300 dòng. `ImportRowID` là số thứ tự dòng, kiểu `INT`; bốn cột dữ liệu khách hàng `FullName`, `Email`, `Phone`, `DateOfBirth` được giữ dưới dạng chuỗi thô. Bảng này **chỉ đọc**: giữ nguyên, không xóa dòng lỗi, vì đó là bằng chứng. Đích là `dbo.s02_Customers` (800 khách sẵn có, giữ `PRIMARY KEY`, `UNIQUE` email và `CHECK` email như bảng gốc).

Quy tắc của lớp: **vào bảng trung gian trước, bảng chính sau; ra phải cân: nguồn = đã nhập + bị loại.**

## B2.0 — Khởi động: dự đoán trước khi chạy (5 phút, bắt buộc)

Đọc cấu trúc `dbo.s02_Customers` trong `scripts/s02_1_setup_sandbox.sql` (chỉ đọc). Ghi dự đoán vào `s02_evidence.md` trước khi chạy, giữ nguyên dự đoán ban đầu. Bắt buộc dùng ba chiều chất lượng:

| Chiều chất lượng | Câu hỏi tự kiểm |
| --- | --- |
| Đầy đủ (Completeness) | Thông tin bắt buộc có bị thiếu không? |
| Hợp lệ (Validity) | Giá trị có đúng kiểu, khuôn và miền nghiệp vụ không? |
| Duy nhất (Uniqueness) | Có lặp đối tượng theo khóa nghiệp vụ không? |

Với mỗi lý do ở §21, ghi: thuộc chiều nào, và bảng đích **chặn / để lọt** lỗi đó nếu nhập thẳng, nhờ cơ chế nào (kiểu/độ dài, `NOT NULL`, `UNIQUE`, `CHECK`).

**Nâng cao:** thêm ba chiều Nhất quán, Chính xác, Kịp thời; chỉ ra chiều nào chưa kiểm chứng được từ tệp và vì sao.

## 21. Tám lý do loại: khung làm sẵn năm, bạn làm ba

Mỗi dòng bị loại ghi **một** dòng vào `dbo.s02_ImportErrors (ImportRowID, LyDo)`; dòng dính nhiều lỗi ghi lý do đứng trước.

| Ưu tiên | `LyDo` | Định nghĩa | Trong mẫu |
| ---: | --- | --- | --- |
| 1 | `Thiếu họ tên` | họ tên `NULL` hoặc toàn khoảng trắng | **TODO 1** |
| 2 | `Thiếu email` | email `NULL` hoặc rỗng sau `TRIM` | có sẵn |
| 3 | `Email sai định dạng` | sau `TRIM` + `LOWER` vẫn không khớp `'%_@_%._%'` | có sẵn |
| 4 | `Email đã có trong Customers` | email đã chuẩn hóa trùng khách trong `s02_Customers` | **TODO 2** |
| 5 | `SĐT sai` | có ký tự không phải chữ số, hoặc dài quá 15 ký tự (`NULL` hợp lệ) | có sẵn |
| 6 | `Ngày sinh không chuyển được` | có giá trị nhưng không đúng chính xác khuôn `yyyy-MM-dd` hoặc `dd/MM/yyyy`, hoặc đúng khuôn nhưng ngày không tồn tại | có sẵn |
| 7 | `Ngày sinh ngoài miền` | sau hôm nay hoặc trước 1900-01-01 (`NULL` hợp lệ) | có sẵn |
| 8 | `Email trùng trong tệp` | trong các dòng còn lại, email trùng dòng trước: giữ dòng đầu (`ImportRowID` nhỏ hơn), ghi lỗi dòng sau | **TODO 3** |

Mẫu đã chuẩn hóa sẵn mọi cột vào bảng tạm `#Chuan` (một lần, dùng lại ở mọi bước):

| Cột của `#Chuan` | Ý nghĩa |
| --- | --- |
| `HoTen` | `TRIM` họ tên; chuỗi rỗng thành `NULL` |
| `EmailCH` | email đã `TRIM` + `LOWER`; chuỗi rỗng thành `NULL` |
| `SDT` | `TRIM` số điện thoại; chuỗi rỗng thành `NULL` |
| `NgaySinhGoc`, `NgaySinh` | chuỗi gốc đã `TRIM`; ngày đã đổi (chỉ khi đúng khuôn và ngày tồn tại) |

Lý do 1–7 nằm trong **một** `CASE` theo đúng thứ tự ưu tiên: mỗi dòng nhận lý do đầu tiên khớp. Lý do 8 làm sau, chỉ xét các dòng chưa bị loại.

| Chỗ điền | Câu hỏi cần trả lời | Khuôn tư duy |
| --- | --- | --- |
| TODO 1 | Họ tên "thiếu" khi nào, sau khi đã `TRIM`? | Phân biệt `NULL` với chuỗi trống |
| TODO 2 | So email với bảng nào, bằng cột nào của `#Chuan`? | Chỉ cần biết có/không: `EXISTS` |
| TODO 3 | Trong các dòng cùng email, dòng nào giữ, dòng nào loại? | Đánh số trong từng nhóm: `ROW_NUMBER() OVER (PARTITION BY … ORDER BY …)` |
| TODO 4 | Số dòng bị loại đếm theo gì? | Đếm theo khóa của cái cần đếm |

Chưa điền đủ TODO 1–3 thì mẫu báo `CHƯA ĐIỀN ĐỦ`, không nhập và `ROLLBACK`.

## 22. Nhập và quyết định (có sẵn trong mẫu)

- Một câu `INSERT … SELECT` vào `s02_Customers` cho các dòng không có trong bảng lỗi, kèm `OUTPUT inserted.CustomerID, inserted.Email INTO dbo.s02_ImportLog`. Ghi lỗi và nhập cùng nằm trong một giao dịch có `TRY…CATCH`, `SET XACT_ABORT ON`.
- Đối soát định danh: ánh xạ email trong log mới về `ImportRowID` ứng viên, rồi dùng `EXCEPT` và `INTERSECT` để tìm mã nguồn bị thiếu (`ThieuMa`) và mã vừa nhập vừa bị loại (`GiaoNhau`). Kiểm thêm log không khớp ứng viên (`LogKhongKhop`) và khách cũ bị đổi (`KhachCuDoi`).
- `COMMIT` chỉ khi: số dòng nhập bằng kỳ vọng và bằng số dòng log mới, số khách tăng đúng, phép cân đúng, và bốn số đối soát đều bằng 0.

Đọc bảng `B2 · tổng hợp` ở cuối lần chạy, ghi vào `s02_evidence.md`. Khi chạy lại B2, reset sandbox theo [§10](02-preparation.md#10-chạy-lại-khi-cần); không phân loại lại trên bảng khách đã nhập.

## 23. Phép cân, minh chứng và câu hỏi "vì sao"

- Cân: **số dòng nguồn = số dòng đã nhập + số dòng bị loại**. TODO 4 quyết định đếm số dòng bị loại theo gì.
- `s02_Customers` tăng đúng bằng số dòng đã nhập; 800 khách cũ không đổi.
- Chạy riêng câu cuối mẫu (⑨) và **Save as CSV** từ khung kết quả vào `MSSV_lab02/evidence/s02_import_errors.csv`. Dữ liệu là dữ liệu giả, được phép đưa lên repo.

Câu hỏi "vì sao" (bắt buộc, ghi trong `s02_evidence.md`):

1. Vì sao lý do 8 phải làm **sau** khi chuẩn hóa email và sau lý do 1–7? Nêu một dòng bị xếp sai nếu làm ngược.
2. Vì sao phép cân đúng số lượng vẫn **chưa đủ** để COMMIT? Bước đối soát nào trong mẫu bắt được lỗi mà phép cân bỏ sót?
3. Nêu một lỗi có thể **lọt qua** ràng buộc của bảng đích nếu không có bảng lỗi.

Self-check K4 kiểm số dòng và đúng tập dòng của từng lý do, dữ liệu đã nhập (email, ngày sinh, số điện thoại, họ tên đã `TRIM`) và phép cân. Làm sai: chạy lại `s02_1` (xóa cả kết quả B1, xem [§10](02-preparation.md#10-chạy-lại-khi-cần)).

[Tiếp: Phần VI. Chuyển giao (B3)](06-part-b3-transfer.md)
