[← Trang bắt đầu](../README.md)

# Phần I. Tổng quan

## 1. Mục tiêu

Sau Lab02, bạn có thể:

1. Tìm đúng tập dữ liệu cần xử lý bằng truy vấn nhiều bảng, `EXISTS` / `NOT EXISTS`, và đối soát một con số bằng hai cách tính.
2. Giải thích vì sao một phép `JOIN` làm phình số dòng và số tiền, và đếm theo khóa trước khi tin con số đó.
3. Dùng `ROW_NUMBER() OVER (PARTITION BY … ORDER BY …)` để đánh số trong từng nhóm (nâng cao: `RANK`, lũy kế `SUM() OVER`).
4. Chọn đúng tập dòng cần sửa, rồi sửa theo tập hợp trong nghi thức 4 bước, có `OUTPUT … INTO` bảng log làm bằng chứng.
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

Giữ ba vai của Lab01 (**Operator**, **Verifier**, **Scribe**), luân phiên giữa các phần. Vai chỉ phục vụ thảo luận và kiểm tra chéo; **mỗi người tự làm và tự nộp Phần 0, A, B1, B2** (B3 và câu nâng cao là tùy chọn). Mỗi lượt: **tự dự đoán → thảo luận nhóm → tự chạy → đối chiếu**, giữ lại dự đoán ban đầu kể cả khi sai.

`GroupCode` (G + 2 chữ số) là mã nhóm thảo luận, chỉ dùng làm nhãn trong `s02_LabConfig`. Sandbox thuộc máy cá nhân, không chia dữ liệu theo `GroupCode`; chạy setup sẽ reset toàn bộ sandbox Lab02 trên máy đó. Họ tên, MSSV và GitHub username mới xác định người nộp.

## 5. Lộ trình (CNTT 19-03)

Phần A làm **ở nhà** vì Buổi 2 đã học phần truy vấn. Buổi 3 dành cho phần **ghi**: B1 và B2 trên khung có sẵn.

| Thời điểm | Việc | Tài liệu |
| --- | --- | --- |
| Trước Buổi 3 (ở nhà) | Phần 0 (kiểm `99`, nạp `04`, chạy `s02_1`); Phần A 8 câu bắt buộc; commit và push | [Phần II](02-preparation.md), [Phần III](03-part-a.md) |
| Buổi 3 · 0′–20′ | Ôn "đọc đúng" qua đáp số Phần A của chính mình: nhân dòng khi JOIN, `EXISTS`, NULL | `s02_partA.md` |
| 20′–30′ | Sự cố: hoàn vé bằng vòng lặp, rớt kết nối giữa chừng. Ghi dự đoán B1 vào phiếu sự cố | [Phiếu sự cố](../templates/lab_log.md#phiếu-sự-cố--hủy-suất-6) |
| 30′–80′ | Lý thuyết: sửa theo tập hợp có bằng chứng | — |
| 80′–120′ | **B1** trên khung: điền 4 điều kiện, chạy, đọc log, tự kiểm K3 | [Phần IV](04-part-b1-refund.md) |
| 120′–170′ | Lý thuyết: nhập dữ liệu ngoài qua bảng trung gian, phép cân | — |
| 170′–220′ | **B2** trên khung: điền 4 chỗ TODO, chạy, xuất CSV, tự kiểm K4 | [Phần V](05-part-b2-import.md) |
| 220′–240′ | Commit và push; exit ticket | [Phần VII](07-submission.md) |
| Sau buổi (tùy chọn) | Nâng cao: A3.1, A3.2, B2.0 đủ sáu chiều, thử nghiệm câu 3 thiếu lọc, B3 | Phần III–VI |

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
