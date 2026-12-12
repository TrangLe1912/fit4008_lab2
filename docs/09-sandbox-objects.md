[← Trang bắt đầu](../README.md)

# Phần IX. Các bảng sandbox `s02_*`

## 30. Bảng do s02_1_setup_sandbox tạo

| Bảng | Dùng cho | Ghi chú |
| --- | --- | --- |
| `s02_LabConfig` | Nhãn nhóm | `GroupCode`, thời điểm tạo sandbox |
| `s02_SourceBaseline` | K1 | SHA-256 dữ liệu đủ cột của 14 bảng nguồn và bảng trung gian lúc tạo sandbox |
| `s02_Tickets` | B1 câu 1 | Bản sao `dbo.Tickets` |
| `s02_OrderItems` | B1 câu 2 | Bản sao `dbo.OrderItems` |
| `s02_Payments` | B1 câu 3 | Bản sao `dbo.Payments`, giữ ràng buộc `CK_s02_Payments_PaidAt` |
| `s02_Orders` | B1 câu 4 | Bản sao `dbo.Orders` |
| `s02_RefundLog_Tickets` · `_OrderItems` · `_Payments` · `_Orders` | B1 | Bảng log, không có `CHECK` hay khóa ngoại; cột nghiệp vụ cho phép `NULL`; `LogID` là khóa chính IDENTITY, `LucGhi` NOT NULL mặc định thời điểm ghi |
| `s02_Customers` | B2 | Bản sao 800 khách, giữ `PRIMARY KEY`, `UNIQUE` email, `CHECK` email; khách mới bắt đầu từ ID 801 |
| `s02_ImportErrors` | B2 | `ImportRowID`, `LyDo` |
| `s02_ImportLog` | B2 | `CustomerID`, `Email`, ghi bằng `OUTPUT` |
| `s02_SessionSeats_NoFK` | A2 | Bản sao `dbo.SessionSeats` không có composite FK, thêm 3 dòng sai |
| `s02_Answers` | A | Đáp số Phần A; **giữ lại** khi chạy lại `s02_1` |

Xem cột của một bảng: `EXEC sp_help 'dbo.s02_RefundLog_Tickets';`.

Ngoài bảng, script tạo view `dbo.s02_vSourceFingerprint` (dùng cho K1). Không sửa view này.

## 31. Đọc kết quả self-check

`s02_3_self_check.sql` trả năm bảng: tổng hợp K1–K5, chi tiết Phần A, chi tiết B1, chi tiết B2, và dòng `SELF_CHECK` (database, thời điểm, `GroupCode`). Cột `Result` là `PASS`, `CHƯA ĐÚNG`/`FAIL`, `CHƯA NỘP`/`CHƯA LÀM`; cột `WhatToDo` gợi ý bước tiếp theo.

[← Trang bắt đầu](../README.md)
