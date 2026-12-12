[← Trang bắt đầu](../README.md)

# Rà soát Lab02 theo phong cách Lab01

Ngày: **12/12/2026** · Phiên bản: **0.2.1**

Mẫu đối chiếu là [Lab01](https://github.com/TrangLe1912/fit4008_lab1/tree/35b35dc17fc46defda0d287db04f9af1917bb66e), đặc biệt README, tổng quan, nhiệm vụ DML và hướng dẫn nộp bài. Lab02 trước sửa: commit `9d4aa609de9cb2990aa38c2bc6217faeaf529fff`.

## Những vấn đề đã sửa

| Vấn đề | Điều chỉnh |
| --- | --- |
| `.gitignore` bỏ qua mọi thư mục `evidence/`, trong khi CSV/ảnh là hồ sơ nộp bắt buộc | Cho phép Git theo dõi CSV và ảnh trong `MSSV_lab02/evidence/` |
| Đầu buổi yêu cầu xóa/dựng lại nguồn, làm setup khi đang nghe chuyện; mô tả kiểu `@GroupCode` không khớp script | Ưu tiên dùng lại nguồn Lab01 đã đạt kiểm tra; chỉ reset khi cần; setup sau dự đoán ở Nhịp 2; dùng đúng `sysname` |
| Nhật ký chưa có phiếu dự đoán và kết luận nhóm; một số mẫu thiếu nhận diện repo | Bổ sung dự đoán cá nhân → kết luận nhóm → kết quả tự chạy, nhận diện và kiểm tra chéo; giữ 7 file nộp cá nhân |
| A1.6 và A3 chưa chốt rõ phạm vi/tie-break | Làm rõ tập vé/đơn, mọi lần thanh toán, `ROW_NUMBER` có khóa phụ, `RANK` giữ đồng hạng theo tiền; cộng tiền theo đơn trước lũy kế |
| Hướng dẫn B1 nhắc số lượng dù schema không có `Quantity`; mẫu dùng tổng log thay cho log mới | Sửa theo `UnitPrice` mỗi vé; đếm chênh lệch log; yêu cầu kiểm đúng tập và trạng thái trước khi commit |
| Mẫu giao dịch chưa có xử lý lỗi thống nhất; setup xóa sandbox ngoài giao dịch tạo lại | Thêm `XACT_ABORT`, `TRY…CATCH`, rollback; chặn setup khi còn giao dịch mở; reset và tạo sandbox cùng giao dịch qua các batch |
| SQL Server thực thi lộ trường hợp bảng nguồn rỗng; rà soát thêm aggregate có outer reference | Chuẩn hóa JSON rỗng thành `[]` trước SHA-256; dùng tập luật cục bộ trong aggregate để tránh Msg 8124 |
| Thử nghiệm Msg 547 là tùy chọn ở hướng dẫn nhưng bắt buộc ở rubric/checklist | Thống nhất tùy chọn; điểm bắt buộc dựa vào lời giải thích điều kiện lọc, ràng buộc và cách rollback |
| K1 chỉ chụp 7 bảng, một số cột; K3 chưa kiểm cột ngoài trạng thái và nội dung log; K4 chưa kiểm đủ khách cũ và log lặp | K1 dùng SHA-256 dữ liệu đủ cột của 14 bảng nguồn + staging, sắp theo PK; K3 kiểm payload/log; K4 kiểm đủ khách cũ, tên khách mới và tính duy nhất của log |

Phần tự kiểm vẫn là phản hồi học tập, không chứng minh tác giả SQL hay thay thế chấm truy vấn và giải thích. K1 chỉ so với thời điểm setup, không chứng minh nguồn đúng trước đó. Việc dùng `FOR JSON`/SHA-256 nằm trong script hỗ trợ, không bổ sung yêu cầu lý thuyết cho sinh viên.

## Kiểm tra đã thực hiện

| Hạng mục | Kết quả và phạm vi |
| --- | --- |
| Đối chiếu phong cách Lab01 | Giữ học theo tình huống, dự đoán trước khi chạy, nghi thức 4 bước, sandbox, minh chứng và repo cá nhân |
| Mô phỏng độc lập từ seed bằng Python/SQLite | 10/10 mã băm đáp số A khớp; hai tổng tiền A1.3 bằng nhau; bốn mã băm tập ID B1 khớp; tám mã băm tập lỗi B2 và fingerprint dữ liệu nhập khớp; phép cân 300 = 195 + 105 |
| Kiểm tra tĩnh | Kiểm đường dẫn/tựa mục Markdown nội bộ; mẫu nộp đủ 7 file; CSV/ảnh không bị Git ignore; Python/YAML đọc được; `git diff --check` |
| SQL Server trên máy rà soát | **UNVERIFIED**: có `sqlcmd` nhưng môi trường không cho phép kết nối TCP `localhost:1433`; không có Docker để dựng engine tại chỗ |
| SQL Server 2022 qua GitHub Actions | **PASS**: [smoke #6](https://github.com/TrangLe1912/fit4008_lab2/actions/runs/48963742105) trên commit `29eba74d1d3560531f30fa5a615168443b238400`; kiểm thử đầy đủ A/B1/B2 cũng PASS, xem mục bên dưới |

Mô phỏng dữ liệu không thay thế thực thi T-SQL. Phần xác minh đầy đủ A/B1/B2 đã thực thi và PASS trên SQL Server 2022; chi tiết bên dưới. Chưa kiểm tra thao tác VS Code/Git qua giao diện Windows.

## Kiểm tra tích hợp tự động

[Workflow](../.github/workflows/sqlserver-smoke.yml) dựng **SQL Server 2022 Developer trong container dùng riêng**, không mở cổng ra ngoài, tạo mật khẩu ngẫu nhiên chỉ cho lần chạy rồi xóa container. Sinh viên không cần cài Docker để làm lab; vẫn thực hành như Lab01 trên SQL Server cục bộ đã có.

[Script kiểm tra](../tests/sqlserver_smoke.py) xác minh:

- Nguồn đạt 22/22, staging đạt 9/9 và trạng thái K1–K5 sau setup.
- Ba mẫu SQL còn TODO chạy an toàn, không đổi nguồn hoặc để giao dịch mở.
- Setup lặp lại reset sandbox, giữ đáp số A và chụp đủ 15 bảng.
- K1 phát hiện sửa giá ghế, thành phố, mã vé và staging; rollback đưa nguồn về đúng baseline.
- K3 phát hiện sửa đơn giá ngoài yêu cầu đổi trạng thái; K4 phát hiện đổi tên khách cũ.
- Setup từ chối chạy khi kết nối đã có giao dịch mở.

Đây là kiểm tra tích hợp script hỗ trợ và các trường hợp lỗi, không phải bài giải tham khảo và không xác nhận cả quy trình hoàn vé/nhập đúng của sinh viên. Các số trong bảng tiêu chí chỉ được ghi PASS theo kết quả thực chạy của từng người.


## Xác minh đầy đủ A/B1/B2 trên SQL Server 2022

**Kết quả: PASS – hai vòng đầy đủ, 20 ca kiểm thử và bộ smoke.** [Lượt chạy giảng viên](https://github.com/TrangLe1912/in_class_git_github/actions/runs/48963812117) trên mã nguồn Lab02 `29eba74d1d3560531f30fa5a615168443b238400`, bộ tham chiếu `572caa7b2f5fd0efd210fbc8695c176d5a6d2a91`.

Lượt xác minh sau rà soát chạy **bài giải tham chiếu đầy đủ**, không chỉ mẫu còn TODO. Bộ tham chiếu được lưu riêng trong nhánh `codex/fit4008-lab02-e2e-20261212` của repo private `TrangLe1912/in_class_git_github`; nhánh `main` của repo private được giữ nguyên.

| Phần | Điều đã thực thi và đối chiếu |
| --- | --- |
| A | Chạy đủ 10 truy vấn T-SQL, ghi đáp số tự tính vào `s02_Answers`; K2 đạt 10/10 |
| B1 | Bốn giao dịch UPDATE có OUTPUT: 568 vé, 568 chi tiết đơn, 263 thanh toán, 263 đơn; K3 đạt 5/5 |
| Đối chiếu tiền | Log chi tiết đơn, log thanh toán và A1.3 cùng 786.740.000 đồng |
| B2 | Phân loại đủ tám lý do theo ưu tiên; 105 dòng bị loại, 195 khách được nhập, khách tăng 800 → 995; K4 đạt 12/12 |
| Cân nguồn | 300 = 195 + 105; xuất CSV đủ 105 ImportRowID khác nhau |
| Nguồn và giao dịch | K1: đủ 15 dấu vân tay nguồn khớp; K5: không còn giao dịch mở trong các phiên thực hiện |
| Lặp lại | Reset rồi chạy toàn bộ A → B1 → B2 lần thứ hai, vẫn đạt K1–K5 |
| Hồi quy lỗi | Cố ý lệch số dòng B1/B2 thì rollback cả dữ liệu và log; bỏ lọc SUCCEEDED gặp Msg 547 và rollback; chạy lại hoàn vé không phát sinh thay đổi; chạy lại nhập bị chặn; self-check phát hiện sai số tiền log và log nhập lặp ID |

**Lỗi phát hiện bằng thực thi thật:** TRY_CONVERT kiểu 103 có thể nhận `15-08-1990`, dù đề chỉ nhận `yyyy-MM-dd` hoặc `dd/MM/yyyy`. Trước khi chuyển kiểu phải kiểm khuôn đủ 10 ký tự, chữ số và đúng dấu phân cách; sau đó chọn kiểu 23/103 tương ứng để kiểm ngày có tồn tại. Hướng dẫn, mẫu B2 và xử lý lỗi đã được cập nhật; giữ nguyên seed, tập lỗi và đáp số kỳ vọng.

**Sửa self-check:** thay CHAR(10) bằng VARCHAR(10) khi chuẩn hóa ngày sinh cho SHA-256. Với ngày NULL, CHAR đệm 10 dấu cách nên dữ liệu đúng vẫn bị báo sai. Đối chiếu độc lập toàn bộ email/ngày sinh/SĐT bằng Python và SQL đều cho cùng mã băm kỳ vọng sau sửa, ở cả hai vòng.

[Báo cáo JSON lưu riêng cho giảng viên](https://github.com/TrangLe1912/in_class_git_github/blob/48d8175ed7d742f82a3e2aaed5c9fbd305ad07c9/lab02-validation-reports/2026-12-12.json). Artifact của lượt chạy chứa kết quả SQL và CSV 105 dòng lỗi; có thời hạn 30 ngày. Bộ tham chiếu và báo cáo JSON được giữ trong lịch sử Git của nhánh private.

Phạm vi xác nhận là SQL Server 2022 trong container CI. Thao tác giao diện VS Code và nộp Git trên Windows vẫn cần kiểm tra riêng khi triển khai lớp; bộ tham chiếu giảng viên không thay minh chứng tự chạy của sinh viên.

## Tài liệu kỹ thuật đối chiếu

- [OUTPUT](https://learn.microsoft.com/en-us/sql/t-sql/queries/output-clause-transact-sql)
- [SET XACT_ABORT](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-xact-abort-transact-sql)
- [TRY…CATCH](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/try-catch-transact-sql)
- [RANK](https://learn.microsoft.com/en-us/sql/t-sql/functions/rank-transact-sql)
- [FOR JSON trong truy vấn con](https://learn.microsoft.com/en-us/azure/search/index-sql-relational-data)

[← Trang bắt đầu](../README.md)
