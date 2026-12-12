[← Trang bắt đầu](../README.md)

# Phần I. Tổng quan

## 1. Mục tiêu

Sau Lab02, bạn có thể:

1. Tìm đúng tập dữ liệu cần xử lý bằng truy vấn nhiều bảng, `EXISTS` / `NOT EXISTS`, và đối soát một con số bằng hai cách tính.
2. Giải thích vì sao một phép `JOIN` làm phình số dòng và số tiền, và đếm theo khóa trước khi tin con số đó.
3. Dùng window function (`ROW_NUMBER`, `RANK`, `SUM() OVER`) cho xếp hạng và lũy kế.
4. Sửa dữ liệu theo tập hợp bằng `UPDATE … FROM` trong nghi thức 4 bước, có `OUTPUT … INTO` bảng log làm bằng chứng.
5. Nhập dữ liệu ngoài qua bảng trung gian: ghi lỗi theo lý do, làm sạch, `INSERT … SELECT`, và cân nguồn = hợp lệ + bị loại.

## 2. Bối cảnh: hủy suất 6

Ban tổ chức báo hủy **suất 6** (sự kiện 4, địa điểm 2). Mọi vé còn hiệu lực của suất này phải được hoàn: vé chuyển sang `CANCELLED`, chi tiết đơn và thanh toán chuyển sang `REFUNDED`, đơn chỉ chuyển `REFUNDED` khi không còn chi tiết nào khác đang `PAID`. Cùng lúc, một đối tác gửi tệp 300 khách hàng cần nhập vào hệ thống.

Lab02 làm cả hai việc trên **sandbox** `s02_*`; 14 bảng nguồn vẫn chỉ đọc như Lab01.

## 3. Mô hình thực hành

Giống Lab01: **SQL Server 2022 và VS Code trên cùng một máy Windows x64**, kết nối `localhost` (profile **HQTCSDL-Local**). Mỗi sinh viên một repo, bài nộp trong `MSSV_lab02/`. Với cùng dữ liệu gốc và cùng trạng thái sandbox, các máy phải cho cùng số liệu nghiệp vụ. Nếu số khác nhau, kiểm tra database, điều kiện lọc và bước đã chạy; thời điểm trong minh chứng có thể khác nhau.

```text
VS Code (MSSQL) ──localhost──► SQL Server 2022 ──► EventPassDB_Core
                                                     ├─ 14 bảng nguồn (chỉ đọc)
                                                     ├─ dbo.Staging_CustomerImport (300 dòng, chỉ đọc)
                                                     └─ dbo.s02_* (sandbox: nơi duy nhất được sửa)
```

## 4. Vai trò trong nhóm

Giữ ba vai của Lab01 (**Operator**, **Verifier**, **Scribe**), luân phiên giữa các phần. Vai chỉ phục vụ thảo luận và kiểm tra chéo; **mỗi người tự làm và tự nộp toàn bộ Phần 0, A, B1, B2, B3**. Mỗi lượt: **tự dự đoán → thảo luận nhóm → tự chạy → đối chiếu**, giữ lại dự đoán ban đầu kể cả khi sai.

`GroupCode` (G + 2 chữ số) là mã nhóm thảo luận, chỉ dùng làm nhãn trong `s02_LabConfig`. Sandbox thuộc máy cá nhân, không chia dữ liệu theo `GroupCode`; chạy setup sẽ reset toàn bộ sandbox Lab02 trên máy đó. Họ tên, MSSV và GitHub username mới xác định người nộp.

## 5. Lộ trình trong Buổi 2

| Thời điểm | Việc | Tài liệu |
| --- | --- | --- |
| Trước buổi học | Kiểm tra `99`, nạp `04`; chỉ dựng lại nguồn nếu cần | [Phần II](02-preparation.md) |
| Nhịp 1 (0′–20′) | Nghe tình huống hủy suất 6, nhận vai; chưa chạy truy vấn tìm đáp số | [Phiếu sự cố](../templates/lab_log.md#phiếu-sự-cố--hủy-suất-6) |
| Nhịp 2 (20′–30′) | Ghi dự đoán cá nhân → chốt dự đoán nhóm → chạy `s02_1` và ghi preflight | [Phần II §9](02-preparation.md#9-tạo-sandbox) |
| Nhịp 3 (30′–80′) | Lý thuyết: tìm đúng tập cần xử lý | — |
| Nhịp 4 (80′–140′) | **Phần A** và tự kiểm tra K2 | [Phần III](03-part-a.md) |
| Nhịp 5 (140′–190′) | Lý thuyết: sửa theo tập hợp có dấu vết, nhập – làm sạch | — |
| Nhịp 6 (190′–250′) | **B1** (≈18′), **B2** (≈27′), **B3** (≈7′, hoàn thiện ở nhà), exit ticket | Phần IV–VI |

## 6. Quy tắc lớp

Tiếp tục ba quy tắc an toàn của Lab01:

1. **Nguồn chỉ đọc**; thực hành trên sandbox.
2. **Luôn có đường lui**: giao dịch và điều kiện COMMIT/ROLLBACK rõ ràng.
3. **Luôn ghi trước/sau**: kỳ vọng, `@@ROWCOUNT`, kết quả kiểm chứng.

Lab02 bổ sung:

4. **Đếm theo khóa trước khi tin một con số từ `JOIN`.**
5. **DML hàng loạt phải có `OUTPUT` (hoặc bảng log) làm bằng chứng.**
6. **Dữ liệu ngoài vào qua bảng trung gian, ra phải cân: nguồn = hợp lệ + bị loại.**

Quy tắc vận hành riêng của Lab02:

- Chỉ chạy `INSERT` / `UPDATE` / `DELETE` trên bảng `dbo.s02_*`. K1 đối chiếu dấu vân tay đủ 14 bảng nguồn và bảng trung gian với thời điểm setup. K1 không chứng minh dữ liệu đã đúng trước setup và không thay thế việc đọc câu SQL.
- Việc dựng/nạp dữ liệu ở Phần 0 là ngoại lệ có hướng dẫn; chỉ thực hiện trên CSDL lab cục bộ.
- Mọi thay đổi khi làm bài nằm trong `BEGIN TRAN`, lưu `@@ROWCOUNT` ngay sau câu DML, quyết định `COMMIT` / `ROLLBACK` có lý do.
- Chạy cả file trừ khi được dặn khác; bỏ bôi đen trước khi bấm **Run Query**.
- `SELECT @@TRANCOUNT;` phải bằng 0 trên mọi cửa sổ trước khi rời máy.
- Làm hỏng sandbox: chạy lại `scripts/s02_1_setup_sandbox.sql`. Đáp số Phần A trong `s02_Answers` được giữ lại.

[Tiếp: Phần II. Chuẩn bị](02-preparation.md)
