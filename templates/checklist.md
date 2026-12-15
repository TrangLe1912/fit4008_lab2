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
- [ ] A: tự dự đoán → thảo luận → tự chạy → đối chiếu cho 10 câu; ghi đáp số vào `s02_Answers`
- [ ] Self-check K2 = PASS (10/10) hoặc ghi rõ câu chưa đúng và lý do
- [ ] A3.2: giải thích đơn cùng thời điểm, vai trò ROWS và OrderID
- [ ] B1: 4 câu UPDATE theo nghi thức 4 bước, mỗi câu có `OUTPUT … INTO` log; câu sau lấy nguồn từ log câu trước
- [ ] B1: ghi rõ đã thử câu 3 thiếu lọc trạng thái và kết quả, hoặc “không thực hiện — thử nghiệm tùy chọn”
- [ ] Self-check K3 = PASS (5/5)
- [ ] B2.0: dự đoán chiều chất lượng và giới hạn ràng buộc, giữ dự đoán ban đầu
- [ ] B2: bảng lỗi đúng thứ tự, email chuẩn hóa trước loại trùng, `INSERT … SELECT` + `OUTPUT`, phép cân; xuất CSV bảng lỗi
- [ ] B2: đối soát định danh trước COMMIT, kiểm số lần xuất hiện; giải thích vì sao cân số lượng chưa đủ và vẫn cần ràng buộc
- [ ] Self-check K4 = PASS
- [ ] B3: safety card v2 có ≥ 2 thao tác cập nhật có `OUTPUT` + 1 quy trình nhập – làm sạch
- [ ] Self-check K1 = PASS (không DML trên bảng nguồn)
- [ ] `SELECT @@TRANCOUNT;` = 0 trên mọi cửa sổ trước khi đóng VS Code (K5)
- [ ] Nhật ký và minh chứng từ lần chạy của tôi; chưa chạy thì ghi `UNVERIFIED`

## Nộp bằng Git

- [ ] `MSSV_lab02/` đủ 7 file chính và minh chứng liên quan, không có dữ liệu thật hay thông tin kết nối riêng
- [ ] Đã `git add`, `git commit` và `git push origin main` thành công
- [ ] Đã mở repo **cá nhân** trên GitHub, chọn `main`, kiểm tra nội dung, ảnh và liên kết
- [ ] Commit mới nhất trên GitHub khớp `git log -1 --oneline` của bản đã nộp

Trạng thái: **HOÀN THÀNH** / **CẦN HỖ TRỢ** (ghi rõ bước và thông báo lỗi).
