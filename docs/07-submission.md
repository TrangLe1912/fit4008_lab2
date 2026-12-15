[← Trang bắt đầu](../README.md)

# Phần VII. Nộp bài cá nhân bằng Git

## 25. Hồ sơ nộp

Quy trình giống Lab01: tạo thư mục `MSSV_lab02/` ở gốc repo cá nhân, làm bài trong đó, nộp bằng **add → commit → push lên nhánh `main`**. Lưu file hoặc commit trên máy chưa hoàn tất nộp bài.

| File trong `MSSV_lab02/` | Nội dung | Phần |
| --- | --- | --- |
| `lab_log.md` | Nhận diện, Phần 0, các lần chạy có `BEGIN TRAN`, self-check cuối, exit ticket | 0, B1, B2 |
| `s02_partA.sql` | 10 truy vấn Phần A và khối ghi đáp số | A |
| `s02_partA.md` | Dự đoán, kết quả, nhận xét, kết quả K2 | A |
| `s02_partB1_refund.sql` | 4 câu `UPDATE` có `OUTPUT`, đối chiếu tiền; thử nghiệm câu 3 là tùy chọn | B1 |
| `s02_partB2_import.sql` | Bảng lỗi, nhập, phép cân | B2 |
| `s02_evidence.md` | Minh chứng B1, B2 và self-check | B1, B2 |
| `group_transfer_card.md` | Safety card v2 cho CSDL đồ án nhóm | B3 |

CSV bảng lỗi và ảnh minh chứng đặt trong `MSSV_lab02/evidence/`, liên kết bằng đường dẫn tương đối.

### 25.1. Tạo thư mục bài làm

Mở PowerShell tại gốc bản clone (nơi có `README.md`, `database/`, `scripts/`, `templates/`):

```powershell
git remote -v
git switch main
git pull --rebase origin main
$StudentId = Read-Host "Nhap MSSV cua ban"
$SubmissionDir = "${StudentId}_lab02"
if ([string]::IsNullOrWhiteSpace($StudentId) -or $StudentId -match '[^A-Za-z0-9_-]') {
    throw "MSSV khong hop le. Dung chu, so, dau gach ngang hoac gach duoi."
}
if (Test-Path $SubmissionDir) {
    throw "Thu muc bai lam da ton tai. Giu bai hien co, khong sao chep de mau."
}
New-Item -ItemType Directory -Path $SubmissionDir
New-Item -ItemType Directory -Path "$SubmissionDir/evidence"
$Files = @(
    "lab_log.md",
    "s02_partA.sql",
    "s02_partA.md",
    "s02_partB1_refund.sql",
    "s02_partB2_import.sql",
    "s02_evidence.md",
    "group_transfer_card.md"
)
foreach ($File in $Files) {
    Copy-Item "templates/$File" "$SubmissionDir/$File"
}
```

Chỉ sao chép mẫu lần đầu. `checklist.md` dùng để tự kiểm, không cần nộp. Sửa `@GroupCode` trong `scripts/s02_1_setup_sandbox.sql` theo mã nhóm thảo luận, không đổi nó thành MSSV.

### 25.2. Commit và push

```powershell
$StudentId = Read-Host "Nhap MSSV cua ban"
$SubmissionDir = "${StudentId}_lab02"
if ([string]::IsNullOrWhiteSpace($StudentId) -or $StudentId -match '[^A-Za-z0-9_-]') {
    throw "MSSV khong hop le."
}
if (-not (Test-Path $SubmissionDir -PathType Container)) {
    throw "Chua thay thu muc bai lam. Kiem tra MSSV va thu muc hien tai."
}
git remote -v
git branch --show-current
git status
git add -- "$SubmissionDir" "scripts/s02_1_setup_sandbox.sql"
git diff --cached --stat
git commit -m "Lab02: hoan thanh bai lam ca nhan $StudentId"
git pull --rebase origin main
git push origin main
git status
```

Kiểm `origin` trỏ đúng repo cá nhân trong Organization và nhánh hiện tại là `main` trước khi add/commit/push. Chạy lần lượt, xử lý lỗi trước khi chạy lệnh tiếp theo. Kiểm `git diff --cached --stat` chỉ chứa bài và script setup đã sửa mã nhóm. Không force push. Có thể commit theo từng phần để lưu tiến độ. Nếu Git yêu cầu tên/email, làm theo Lab00; nếu pull/rebase xung đột, ghi lỗi và báo giảng viên khi cần hỗ trợ.

Thảo luận và kiểm tra chéo theo vai; mỗi người tự chạy và hoàn thành toàn bộ 0, A, B1, B2, B3. Không chia bảy file rồi ghép chung, không dùng ảnh hoặc số liệu của bạn thay minh chứng của mình. Card B3 có thể thống nhất thiết kế trong nhóm; từng người ghi đóng góp và diễn giải riêng. Chưa đối chiếu thì ghi “chưa đối chiếu”.

### 25.3. Xác nhận đã nộp

1. Mở **repo cá nhân** trên GitHub, chọn nhánh **main**.
2. Mở `MSSV_lab02/`, kiểm tra đủ **7 file chính**, CSV bảng lỗi và minh chứng liên quan.
3. Đối chiếu commit mới nhất trên GitHub với `git log -1 --oneline` trên máy.

**Chỉ hoàn tất nộp khi commit chứa bài cá nhân đã xuất hiện trên GitHub ở đúng repo và nhánh `main`.**

## 26. Quy tắc minh chứng

- Mỗi con số phải có truy vấn và lần chạy của chính bạn. Không điền tay số chưa chạy, không dùng minh chứng của bạn khác.
- Ảnh hoặc kết quả dán vào phải thấy **tên database** và **thời điểm** (bảng `PREFLIGHT`, `SANDBOX_READY`, `SELF_CHECK` có sẵn).
- Chưa chạy được thì ghi `UNVERIFIED` và lý do. Không ghi `PASS` cho việc chưa làm.
- Che tên máy, tên tài khoản Windows nếu xuất hiện trong ảnh.

## 27. Tiêu chí đánh giá cá nhân

| Tiêu chí | Minh chứng | Điểm |
| --- | --- | ---: |
| Môi trường và an toàn | 22/22 và 9/9 PASS; sandbox đúng database; K1 = PASS; K5 = PASS | 1 |
| Truy vấn nhiều bảng | A1.1–A1.6 có truy vấn, đúng tối thiểu 5/6; A1.3 đối soát hai cách; giải thích con số phình khi `JOIN` | 2 |
| R03 và window function | A2 dùng `NOT EXISTS` đủ ba điều kiện; A3.1–A3.3 đúng; có câu đề xuất ROW_NUMBER hay RANK | 1,5 |
| Sửa theo tập hợp có dấu vết | B1 đủ 4 câu, nghi thức 4 bước, `OUTPUT INTO` log, câu sau lấy nguồn từ log; K3 = PASS; giải thích điều kiện lọc trạng thái và cách rollback khi lỗi (thử Msg 547 là tùy chọn) | 2 |
| Nhập – làm sạch: phát hiện lỗi | Bảng lỗi đúng và đúng thứ tự ưu tiên | 0,5 |
| Nhập – làm sạch: thực thi | Chuẩn hóa và `INSERT … SELECT` + `OUTPUT` đúng | 0,5 |
| Nhập – làm sạch: kiểm chứng | Phép cân, đối soát định danh, CSV bảng lỗi; K4 = PASS | 0,5 |
| Nhập – làm sạch: giải thích | Dự đoán B2.0 có lý do; giải thích giới hạn ràng buộc và vì sao cân số lượng chưa đủ COMMIT | 0,5 |
| Chuyển giao | Safety card v2: ≥ 2 thao tác có `OUTPUT` + 1 quy trình nhập – làm sạch, có tiêu chí rollback | 1 |
| Nhật ký và trung thực bằng chứng | Nhật ký đủ nhận diện, các lần chạy, exit ticket; ghi `UNVERIFIED` khi cần; bài đã push | 0,5 |
| **Tổng** | | **10** |

Bài có thao tác DML trên bảng nguồn hoặc bảng trung gian bị đánh giá **chưa đạt** tiêu chí an toàn. Giảng viên có thể điều chỉnh trọng số và thông báo trên lớp.

**Chuyển tiếp từ bản `feb9588`:** sinh viên đã bắt đầu chỉ bổ sung câu hỏi A3.2 và B2.0 vào Markdown bài cá nhân hiện có, không sao chép đè mẫu, không cần chạy lại SQL đã đúng chỉ vì cập nhật tài liệu. Với bài đã làm/nộp trước thông báo, không áp dụng hồi tố bất lợi; có thể giải thích bổ sung trên lớp hoặc giữ rubric cũ. Tổng điểm vẫn 10.

[Tiếp: Phần VIII. Xử lý lỗi](08-troubleshooting.md)
