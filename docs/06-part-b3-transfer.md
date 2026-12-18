[← Trang bắt đầu](../README.md)

# Phần VI. Chuyển giao sang CSDL nhóm (B3)

## 24. DML Safety Card v2 (nâng cao)

**Không bắt buộc với bản v0.3 của lớp CNTT 19-03.** Làm sau Buổi 3 nếu muốn chuẩn bị sớm cho đồ án; nội dung này sẽ cần cho mốc M1 của đồ án. Ghi trong `MSSV_lab02/group_transfer_card.md`. Nâng cấp safety card của Lab01 cho CSDL đồ án của nhóm:

1. **Ít nhất hai thao tác cập nhật theo tập hợp có `OUTPUT`** cho nghiệp vụ của nhóm. Thao tác thứ hai lấy nguồn từ log của thao tác thứ nhất, như B1. Mỗi thao tác có số dòng kỳ vọng, ràng buộc có thể chặn, tiêu chí `ROLLBACK` và câu kiểm chứng sau `COMMIT`.
2. **Một quy trình nhập – làm sạch** cho một bảng: bảng trung gian, các lý do loại theo thứ tự ưu tiên, bảng ghi nhận lỗi, chuẩn hóa, `INSERT … SELECT` + `OUTPUT`, phép cân dùng làm tiêu chí `COMMIT`.

Card có thể thống nhất ở mức thiết kế trong nhóm; mỗi người ghi phần đóng góp và giải thích của mình. Chưa tự chạy trên dữ liệu giả của đồ án thì ghi `UNVERIFIED`; có thể đề xuất ví dụ giả định nhưng phải ghi rõ là thiết kế, không dùng làm minh chứng chạy thực tế. Không dùng dữ liệu cá nhân thật. Card này là nền cho các phần đồ án sau.

Exit ticket của Buổi 3 nằm ở cuối `lab_log.md` (bắt buộc, không phụ thuộc B3).

[Tiếp: Phần VII. Nộp bài](07-submission.md)
