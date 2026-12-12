[← Trang bắt đầu](../README.md)

# Rà soát Lab02 theo phong cách Lab01

Ngày: **12/12/2026** · Phiên bản: **0.2**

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
| SQL Server 2022 qua GitHub Actions | **PASS**: [lượt chạy #4](https://github.com/TrangLe1912/fit4008_lab2/actions/runs/48948930373), trên commit `70bc19c668c9226257ccd6b36349cdac711acaea`; toàn bộ bước kiểm tra tích hợp hoàn tất thành công ngày 12/12/2026. Các thay đổi sau commit này chỉ cập nhật tài liệu kết quả |

Mô phỏng dữ liệu không thay thế thực thi T-SQL. Chưa xác nhận trọn bài giải A/B1/B2 trên SQL Server hoặc thao tác VS Code/Git trên Windows trong lượt rà soát này.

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

## Tài liệu kỹ thuật đối chiếu

- [OUTPUT](https://learn.microsoft.com/en-us/sql/t-sql/queries/output-clause-transact-sql)
- [SET XACT_ABORT](https://learn.microsoft.com/en-us/sql/t-sql/statements/set-xact-abort-transact-sql)
- [TRY…CATCH](https://learn.microsoft.com/en-us/sql/t-sql/language-elements/try-catch-transact-sql)
- [RANK](https://learn.microsoft.com/en-us/sql/t-sql/functions/rank-transact-sql)
- [FOR JSON trong truy vấn con](https://learn.microsoft.com/en-us/azure/search/index-sql-relational-data)

[← Trang bắt đầu](../README.md)
