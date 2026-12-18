# Changelog

## 0.3.0 – Bản dạy CNTT 19-03 sau điều chỉnh học phần (16/12/2026)

- Lộ trình mới: Phần 0 và Phần A làm ở nhà, nộp trước Buổi 3; B1, B2 làm trên lớp Buổi 3. B3 chuyển thành nâng cao.
- Phần A: 8 câu bắt buộc (A1.1–A1.6, A2, A3.3); A3.1, A3.2 nâng cao. Giữ nguyên đáp số và self-check.
- B1: khung viết sẵn nghi thức 4 bước cho cả 4 câu; mỗi câu sinh viên chỉ điền điều kiện chọn tập mục tiêu (`@MucTieu`). Kiểm log mới (`OutsideRows`) và đối chiếu tiền có sẵn. Thử nghiệm câu 3 thiếu lọc chuyển thành khối nâng cao trong chú thích.
- B2: khung chuẩn hóa sẵn vào `#Chuan`, làm sẵn lý do 2, 3, 5, 6, 7, câu `INSERT … OUTPUT`, đối soát định danh và quyết định COMMIT. Sinh viên điền TODO 1–4 (lý do 1, 4, 8 và số dòng bị loại). Có lưới an toàn khi chưa điền đủ.
- B2.0 bắt buộc ba chiều chất lượng; sáu chiều là nâng cao. Thêm câu hỏi "vì sao" bắt buộc cho B1 (§19) và B2 (§23).
- Rubric 10 điểm mới; phần nâng cao không tính vào 10 điểm. Cập nhật mẫu Markdown, checklist, xử lý lỗi.
- Đã kiểm trên SQL Server 2022 (container dùng một lần): khung chưa điền chạy an toàn; khung đã điền cho K3 = PASS, K4 = PASS; chạy lại B1 vô hại; thiếu TODO 4 thì ROLLBACK. Không đổi schema, dữ liệu, setup, self-check.

## 0.2.2 – Đồng bộ tư duy với Bài 2 (15/12/2026)

- Mốc bản đã phát: `feb9588`. Bổ sung B2.0 về sáu chiều chất lượng và giới hạn ràng buộc; câu hỏi A3.2 về ROWS/RANGE và thứ tự.
- Làm rõ chuẩn hóa email, đối soát định danh bằng EXCEPT/INTERSECT. Đồng bộ rubric B2 (giữ 2 điểm), minh chứng, checklist; không hồi tố bất lợi.
- Chỉ sửa Markdown; giữ nguyên schema, dữ liệu, SQL mẫu, setup, self-check, đáp số. Không chép đè bài cá nhân.

## 0.2.1 – Xác minh đầy đủ A/B1/B2 (12/12/2026)

- Chốt hướng dẫn: dùng đúng `PaymentStatus` trong thử nghiệm thanh toán; phân biệt khóa dòng staging `ImportRowID INT` với bốn cột khách hàng dạng chuỗi.

- Đã chạy toàn bộ lời giải tham chiếu trên SQL Server 2022 hai vòng: A 10/10, B1 5/5, B2 12/12; K1–K5 đều PASS, cùng 20 ca kiểm thử và bộ smoke.
- Làm rõ yêu cầu kiểm khuôn chuỗi trước khi đổi ngày trong hướng dẫn, mẫu B2 và xử lý lỗi. Giữ quy tắc và dữ liệu seed; không thay đáp số để bỏ qua sai lệch.
- Sửa mã băm dữ liệu nhập: dùng VARCHAR(10) cho ngày sinh để NULL trở thành chuỗi rỗng, tránh CHAR(10) đệm 10 dấu cách và báo sai bài đúng. Giữ nguyên mã băm kỳ vọng.
- Bộ lời giải và hồi quy được giữ riêng trong nhánh kiểm thử của repo private dành cho giảng viên; kết quả cuối ghi ở báo cáo rà soát.

## 0.2 – Rà soát theo Lab01 (12/12/2026)

- Giữ mô hình thảo luận nhóm 2–4 người, mọi sinh viên tự làm đủ phần và push repo cá nhân; bổ sung phiếu dự đoán, nhận diện và kiểm tra chéo.
- Phần 0 ưu tiên kiểm tra và dùng lại CSDL Lab01; chỉ reset nguồn khi cần. Setup sau dự đoán, thống nhất lộ trình và kiểu khai báo `@GroupCode`.
- Làm rõ A1.6, R03, cách xử lý đồng hạng của `ROW_NUMBER`/`RANK`, lũy kế tiền theo đơn; sửa hướng dẫn nhầm cột số lượng.
- B1/B2 có khung `XACT_ABORT` + `TRY…CATCH`, rollback khi lỗi hoặc chưa hoàn thành; đếm log mới, kiểm đúng tập và phạm vi. Bỏ yêu cầu Msg 547 khỏi điểm bắt buộc; thử nghiệm lỗi vẫn là tùy chọn.
- K1 chụp SHA-256 đủ cột của 14 bảng nguồn + staging. K3 kiểm cả cột không được đổi và nội dung log. K4 kiểm đủ dữ liệu khách cũ, tên khách mới và log không lặp.
- Sửa `.gitignore` để CSV/ảnh trong bài cá nhân được Git theo dõi.
- Thêm kiểm tra tích hợp SQL Server 2022 tự động trên container dùng riêng; không chứa bài giải sinh viên. Lượt chạy #4 PASS sau khi xử lý snapshot bảng rỗng, aggregate scope và thiết lập QUOTED_IDENTIFIER. [Phạm vi và trạng thái xác minh](docs/10-review-and-validation.md).

## 0.1 – Bản dựng thử (12/12/2026)

- Dựng theo khuôn Lab01 v1.1: mỗi sinh viên một repo, nộp `MSSV_lab02/`, `GroupCode` chỉ là nhãn sandbox.
- `database/` 00, 01, 02, 99 chép nguyên từ Lab01; thêm `04_seed_lab02_staging.sql` (bảng `dbo.Staging_CustomerImport` 300 dòng, kiểm L2A–L2I).
- `s02_1_setup_sandbox.sql`: preflight, bản sao `s02_*` của Tickets, OrderItems, Payments, Orders, Customers; 4 bảng log hoàn vé; bảng lỗi và log nhập; `s02_SessionSeats_NoFK` có 3 dòng sai; `s02_Answers` giữ lại khi chạy lại; chụp dấu vân tay bảng nguồn.
- `s02_3_self_check.sql`: K1 bảng nguồn không đổi, K2 đáp số Phần A (so bằng mã băm), K3 B1, K4 B2, K5 `@@TRANCOUNT`.
- Mẫu bài nộp Phần A, B1, B2, safety card v2, nhật ký, minh chứng, checklist.
- Mọi đáp số đã được tái hiện bằng mô phỏng dữ liệu seed; **chưa chạy trên SQL Server**.
