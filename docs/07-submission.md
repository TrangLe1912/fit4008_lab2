[← Trang bắt đầu](../README.md)

# Phần VII. Nộp bài cá nhân bằng Git

## 25. Hồ sơ nộp

Quy trình giống Lab01: tạo thư mục `MSSV_lab02/` ở gốc repo cá nhân, làm bài trong đó, nộp bằng **add → commit → push lên nhánh `main`**. Lưu file hoặc commit trên máy chưa hoàn tất nộp bài.

Nộp **hai lần**: Phần 0 và Phần A push **trước Buổi 3**; B1, B2 push **cuối Buổi 3** (hoặc theo hạn giảng viên thông báo). Cùng một repo, cùng thư mục `MSSV_lab02/`.

| File trong `MSSV_lab02/` | Nội dung | Phần |
| --- | --- | --- |
| `lab_log.md` | Nhận diện, Phần 0, các lần chạy có `BEGIN TRAN`, self-check cuối, exit ticket | 0, B1, B2 |
| `s02_partA.sql` | Truy vấn Phần A (8 câu bắt buộc, câu nâng cao nếu làm) và khối ghi đáp số | A |
| `s02_partA.md` | Dự đoán, kết quả, nhận xét, kết quả K2 | A |
| `s02_partB1_refund.sql` | Khung B1 đã điền 4 điều kiện tập mục tiêu; thử nghiệm câu 3 là nâng cao | B1 |
| `s02_partB2_import.sql` | Khung B2 đã điền TODO 1–4 | B2 |
| `s02_evidence.md` | Minh chứng B1, B2, câu hỏi "vì sao" và self-check | B1, B2 |
| `group_transfer_card.md` | Safety card v2 cho CSDL đồ án nhóm (nâng cao, không bắt buộc) | B3 |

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

Thảo luận và kiểm tra chéo theo vai; mỗi người tự chạy và hoàn thành 0, A, B1, B2. Không chia các file rồi ghép chung, không dùng ảnh hoặc số liệu của bạn thay minh chứng của mình. Card B3 có thể thống nhất thiết kế trong nhóm; từng người ghi đóng góp và diễn giải riêng. Chưa đối chiếu thì ghi “chưa đối chiếu”.

### 25.3. Xác nhận đã nộp

1. Mở **repo cá nhân** trên GitHub, chọn nhánh **main**.
2. Mở `MSSV_lab02/`, kiểm tra đủ **6 file bắt buộc** (thêm `group_transfer_card.md` nếu làm B3), CSV bảng lỗi và minh chứng liên quan.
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
| Phần A: tìm đúng tập (ở nhà) | A1.1–A1.6 có dự đoán và truy vấn, đúng tối thiểu 5/6; A1.3 đối soát hai cách; **giải thích vì sao `JOIN` thẳng làm phình con số** | 2 |
| Phần A: R03 và `ROW_NUMBER` | A2 dùng `NOT EXISTS` đủ ba điều kiện, **giải thích vì sao bảng gốc sạch**; A3.3 đúng | 1 |
| B1: chọn đúng tập mục tiêu | 4 điều kiện đúng, câu sau lấy nguồn từ log câu trước; K3 = PASS | 2 |
| B1: giải thích | Dự đoán số dòng trước khi chạy; trả lời 3 câu hỏi "vì sao" ở §19 | 1 |
| B2: phát hiện lỗi, nhập, cân | TODO 1–4 đúng; K4 = PASS; CSV bảng lỗi | 1,5 |
| B2: giải thích | B2.0 ba chiều có lý do; trả lời 3 câu hỏi "vì sao" ở §23 | 1 |
| Nhật ký và trung thực bằng chứng | Nhật ký các lần chạy (kể cả `ROLLBACK`), exit ticket; ghi `UNVERIFIED` khi cần; bài đã push | 0,5 |
| **Tổng** | | **10** |

Phần **nâng cao** (A3.1, A3.2, B2.0 đủ sáu chiều, thử nghiệm câu 3 thiếu lọc, B3) không tính vào 10 điểm trên; giảng viên ghi nhận theo thông báo trên lớp.

Bài có thao tác DML trên bảng nguồn hoặc bảng trung gian bị đánh giá **chưa đạt** tiêu chí an toàn. Giảng viên có thể điều chỉnh trọng số và thông báo trên lớp.

**Chuyển sang bản v0.3:** repo cá nhân phát ngày 15/12 theo bản `feb9588` có mẫu B1, B2 cũ. Trước khi làm, kiểm `templates/s02_partB1_refund.sql` có dòng `TODO câu 1`; nếu chưa có, chờ giảng viên thông báo đã cập nhật repo rồi chạy `git pull --rebase origin main`. Nếu đã chép mẫu cũ vào `MSSV_lab02/` nhưng chưa làm B1, B2: chép đè riêng hai file `s02_partB1_refund.sql`, `s02_partB2_import.sql` từ `templates/`. Bài đã làm theo mẫu cũ vẫn được chấm; không áp dụng hồi tố bất lợi.

[Tiếp: Phần VIII. Xử lý lỗi](08-troubleshooting.md)
