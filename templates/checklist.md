# Checklist Lab02 — Cá nhân

## Nhận diện và nhận bài

- [ ] Đã điền họ tên, MSSV, lớp, GitHub username và link repo cá nhân trong các mẫu
- [ ] Đã dùng Git clone repo Lab02 được cấp cho chính mình; `git remote -v` trỏ đúng repo trong Organization
- [ ] `GroupCode` đúng mã nhóm thảo luận; không dùng nó thay MSSV hoặc tên thư mục bài nộp
- [ ] Thư mục bài nộp là `MSSV_lab02/` ở gốc repo, đã thay `MSSV` bằng mã sinh viên của mình

## Thực hành của tôi

- [ ] `99_verify.sql` → 22/22 PASS trên máy mình (ưu tiên dùng lại CSDL Lab01; chỉ dựng lại khi cần theo Phần 0)
- [ ] `04_seed_lab02_staging.sql` → 9/9 PASS (L2A–L2I)
- [ ] `s02_1_setup_sandbox.sql` với đúng mã nhóm; `SANDBOX_READY` mọi bảng OK
- [ ] A (ở nhà, trước Buổi 3): tự dự đoán → tự chạy → đối chiếu cho 8 câu bắt buộc; ghi đáp số vào `s02_Answers`; push
- [ ] Self-check K2: 8 câu bắt buộc PASS (A1.1–A1.6, A2, A3.3) hoặc ghi rõ câu chưa đúng và lý do
- [ ] (Nâng cao) A3.1, A3.2 và giải thích ROWS/OrderID
- [ ] B1: điền 4 điều kiện tập mục tiêu; câu sau lấy nguồn từ log câu trước; ghi dự đoán số dòng trước mỗi câu
- [ ] B1: trả lời 3 câu hỏi "vì sao" (§19)
- [ ] (Nâng cao) thử câu 3 thiếu lọc trạng thái, ghi Msg và tên ràng buộc
- [ ] Self-check K3 = PASS (5/5)
- [ ] B2.0: dự đoán theo ba chiều Đầy đủ · Hợp lệ · Duy nhất, giữ dự đoán ban đầu
- [ ] B2: điền TODO 1–4; bảng `B2 · tổng hợp` có Decision = COMMIT; xuất CSV bảng lỗi
- [ ] B2: trả lời 3 câu hỏi "vì sao" (§23)
- [ ] Self-check K4 = PASS
- [ ] (Nâng cao) B3: safety card v2 có ≥ 2 thao tác cập nhật có `OUTPUT` + 1 quy trình nhập – làm sạch
- [ ] Self-check K1 = PASS (không DML trên bảng nguồn)
- [ ] `SELECT @@TRANCOUNT;` = 0 trên mọi cửa sổ trước khi đóng VS Code (K5)
- [ ] Nhật ký và minh chứng từ lần chạy của tôi; chưa chạy thì ghi `UNVERIFIED`

## Nộp bằng Git

- [ ] `MSSV_lab02/` đủ 6 file bắt buộc (và `group_transfer_card.md` nếu làm B3), minh chứng liên quan, không có dữ liệu thật hay thông tin kết nối riêng
- [ ] Đã `git add`, `git commit` và `git push origin main` thành công
- [ ] Đã mở repo **cá nhân** trên GitHub, chọn `main`, kiểm tra nội dung, ảnh và liên kết
- [ ] Commit mới nhất trên GitHub khớp `git log -1 --oneline` của bản đã nộp

Trạng thái: **HOÀN THÀNH** / **CẦN HỖ TRỢ** (ghi rõ bước và thông báo lỗi).
