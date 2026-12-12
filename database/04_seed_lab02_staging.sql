/* FIT4008 Lab02: dòng USE bên dưới được thêm để chạy đúng CSDL trong VS Code. */
USE EventPassDB_Core;
GO
/* =====================================================================
   EventPassDB – Teaching Edition | 04_seed_lab02_staging.sql
   Bảng trung gian dbo.Staging_CustomerImport cho Buổi 2 (Lab02 Phần B2):
   300 khách do "đối tác" gửi để Mây Trắng báo suất bù, nạp nguyên dạng
   chuỗi thô, KHÔNG ràng buộc. Mọi tên, email, SĐT đều GIẢ
   (@example.com, SĐT đầu 000).

   Cách chạy: sau 01 → 02 → 99 (cần khách 1–15 đã có, vì 15 dòng của tệp
   cố ý trùng email với khách cũ). Chạy cả file. Chạy lại được: mỗi lần
   chạy sẽ xóa và nạp lại bảng trung gian về nguyên trạng.
   Kết quả đạt: L2A–L2I đều PASS (9/9).

   ===================================================================== */
SET NOCOUNT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
SET XACT_ABORT ON;

IF DB_NAME() IN (N'master', N'model', N'msdb', N'tempdb')
BEGIN
    RAISERROR(N'Hãy chọn CSDL đích (vd. USE EventPassDB_Core;) trước khi chạy script này.', 16, 1);
    RETURN;
END;
IF OBJECT_ID(N'dbo.Customers', N'U') IS NULL
BEGIN
    RAISERROR(N'Chưa có bảng. Hãy chạy 01_schema_constraints.sql và 02_seed_core.sql trước.', 16, 1);
    RETURN;
END;
IF (SELECT COUNT(*) FROM dbo.Customers WHERE CustomerID BETWEEN 1 AND 15) <> 15
BEGIN
    RAISERROR(N'Chưa có khách 1–15. Hãy chạy 02_seed_core.sql trước file này.', 16, 1);
    RETURN;
END;

BEGIN TRANSACTION;

DROP TABLE IF EXISTS dbo.Staging_CustomerImport;

CREATE TABLE dbo.Staging_CustomerImport
(
    ImportRowID   INT            NOT NULL,   -- số thứ tự dòng trong tệp đối tác gửi
    FullName      NVARCHAR(200)  NULL,       -- chuỗi thô, chưa làm sạch
    Email         NVARCHAR(320)  NULL,
    Phone         NVARCHAR(40)   NULL,
    DateOfBirth   NVARCHAR(30)   NULL,       -- chuỗi thô: yyyy-MM-dd hoặc dd/MM/yyyy hoặc sai
    CONSTRAINT PK_Staging_CustomerImport PRIMARY KEY (ImportRowID)
);

INSERT INTO dbo.Staging_CustomerImport (ImportRowID, FullName, Email, Phone, DateOfBirth) VALUES
    (1, N'  KHÁCH ĐỐI TÁC 001  ', N' DOITAC001@EXAMPLE.COM ', N'0000007919', N'1975-02-07'),
    (2, N'  KHÁCH ĐỐI TÁC 002  ', N' DOITAC002@EXAMPLE.COM ', N'0000015838', N'1984-11-23'),
    (3, N'  KHÁCH ĐỐI TÁC 003  ', N' DOITAC003@EXAMPLE.COM ', N'0000023757', N'1991-04-06'),
    (4, N'  KHÁCH ĐỐI TÁC 004  ', N' DOITAC004@EXAMPLE.COM ', N'0000031676', N'1998-09-17'),
    (5, N'  KHÁCH ĐỐI TÁC 005  ', N' DOITAC005@EXAMPLE.COM ', N'0000039595', N'1974-02-28'),
    (6, N'  KHÁCH ĐỐI TÁC 006  ', N' DOITAC006@EXAMPLE.COM ', N'0000047514', N'1981-07-11'),
    (7, N'  KHÁCH ĐỐI TÁC 007  ', N' DOITAC007@EXAMPLE.COM ', N'0000055433', N'1988-12-22'),
    (8, N'  KHÁCH ĐỐI TÁC 008  ', N' DOITAC008@EXAMPLE.COM ', N'0000063352', N'1995-05-05'),
    (9, N'  KHÁCH ĐỐI TÁC 009  ', N' DOITAC009@EXAMPLE.COM ', N'0000071271', N'1971-10-16'),
    (10, N'  KHÁCH ĐỐI TÁC 010  ', N' DOITAC010@EXAMPLE.COM ', N'0000079190', N'1978-03-27'),
    (11, N'  KHÁCH ĐỐI TÁC 011  ', N' DOITAC011@EXAMPLE.COM ', N'0000087109', N'1985-08-10'),
    (12, N'  KHÁCH ĐỐI TÁC 012  ', N' DOITAC012@EXAMPLE.COM ', N'0000095028', N'1992-01-21'),
    (13, N'  KHÁCH ĐỐI TÁC 013  ', N' DOITAC013@EXAMPLE.COM ', N'0000102947', N'1999-06-04'),
    (14, N'  KHÁCH ĐỐI TÁC 014  ', N' DOITAC014@EXAMPLE.COM ', N'0000110866', N'1975-11-15'),
    (15, N'  KHÁCH ĐỐI TÁC 015  ', N' DOITAC015@EXAMPLE.COM ', N'0000118785', N'1982-04-26'),
    (16, N'  KHÁCH ĐỐI TÁC 016  ', N' DOITAC016@EXAMPLE.COM ', N'0000126704', N'1989-09-09'),
    (17, N'  KHÁCH ĐỐI TÁC 017  ', N' DOITAC017@EXAMPLE.COM ', N'0000134623', N'1996-02-20'),
    (18, N'  KHÁCH ĐỐI TÁC 018  ', N' DOITAC018@EXAMPLE.COM ', N'0000142542', N'1972-07-03'),
    (19, N'  KHÁCH ĐỐI TÁC 019  ', N' DOITAC019@EXAMPLE.COM ', N'0000150461', N'1979-12-14'),
    (20, N'  KHÁCH ĐỐI TÁC 020  ', N' DOITAC020@EXAMPLE.COM ', N'0000158380', N'1986-05-25'),
    (21, N'  KHÁCH ĐỐI TÁC 021  ', N' DOITAC021@EXAMPLE.COM ', N'0000166299', N'1993-10-08'),
    (22, N'  KHÁCH ĐỐI TÁC 022  ', N' DOITAC022@EXAMPLE.COM ', N'0000174218', N'2000-03-19'),
    (23, N'  KHÁCH ĐỐI TÁC 023  ', N' DOITAC023@EXAMPLE.COM ', N'0000182137', N'1976-08-02'),
    (24, N'  KHÁCH ĐỐI TÁC 024  ', N' DOITAC024@EXAMPLE.COM ', N'0000190056', N'1983-01-13'),
    (25, N'  KHÁCH ĐỐI TÁC 025  ', N' DOITAC025@EXAMPLE.COM ', N'0000197975', N'1990-06-24'),
    (26, N'  KHÁCH ĐỐI TÁC 026  ', N' DOITAC026@EXAMPLE.COM ', N'0000205894', N'1997-11-07'),
    (27, N'  KHÁCH ĐỐI TÁC 027  ', N' DOITAC027@EXAMPLE.COM ', N'0000213813', N'1973-04-18'),
    (28, N'  KHÁCH ĐỐI TÁC 028  ', N' DOITAC028@EXAMPLE.COM ', N'0000221732', N'1980-09-01'),
    (29, N'  KHÁCH ĐỐI TÁC 029  ', N' DOITAC029@EXAMPLE.COM ', N'0000229651', N'1987-02-12'),
    (30, N'  KHÁCH ĐỐI TÁC 030  ', N' DOITAC030@EXAMPLE.COM ', N'0000237570', N'1994-07-23'),
    (31, N'Khách đối tác 031', N'doitac031@example.com', N'0000245489', N'14/12/1970'),
    (32, N'Khách đối tác 032', N'doitac032@example.com', N'0000253408', N'15/05/1977'),
    (33, N'Khách đối tác 033', N'doitac033@example.com', N'0000261327', N'06/05/1978'),
    (34, N'Khách đối tác 034', N'doitac034@example.com', N'0000269246', N'17/03/1991'),
    (35, N'Khách đối tác 035', N'doitac035@example.com', N'0000277165', N'18/08/1998'),
    (36, N'Khách đối tác 036', N'doitac036@example.com', N'0000285084', N'19/01/1974'),
    (37, N'Khách đối tác 037', N'doitac037@example.com', N'0000293003', N'20/06/1981'),
    (38, N'Khách đối tác 038', N'doitac038@example.com', N'0000300922', N'21/11/1988'),
    (39, N'Khách đối tác 039', N'doitac039@example.com', N'0000308841', N'22/04/1995'),
    (40, N'Khách đối tác 040', N'doitac040@example.com', N'0000316760', N'23/09/1971'),
    (41, N'Khách đối tác 041', N'doitac041@example.com', N'0000324679', N'24/02/1978'),
    (42, N'Khách đối tác 042', N'doitac042@example.com', N'0000332598', N'25/07/1985'),
    (43, N'Khách đối tác 043', N'doitac043@example.com', N'0000340517', N'26/12/1992'),
    (44, N'Khách đối tác 044', N'doitac044@example.com', N'0000348436', N'27/05/1999'),
    (45, N'Khách đối tác 045', N'doitac045@example.com', N'0000356355', N'13/10/1975'),
    (46, N'Khách đối tác 046', N'doitac046@example.com', N'0000364274', N'14/03/1982'),
    (47, N'Khách đối tác 047', N'doitac047@example.com', N'0000372193', N'15/08/1989'),
    (48, N'Khách đối tác 048', N'doitac048@example.com', N'0000380112', N'16/01/1996'),
    (49, N'Khách đối tác 049', N'doitac049@example.com', N'0000388031', N'17/06/1972'),
    (50, N'Khách đối tác 050', N'doitac050@example.com', N'0000395950', N'03/11/1979'),
    (51, N'Khách đối tác 051', N'doitac051@example.com', N'0000403869', N'05/04/1986'),
    (52, N'Khách đối tác 052', N'doitac052@example.com', N'0000411788', N'05/09/1993'),
    (53, N'Khách đối tác 053', N'doitac053@example.com', N'0000419707', N'06/02/2000'),
    (54, N'Khách đối tác 054', N'doitac054@example.com', N'0000427626', N'08/07/1976'),
    (55, N'Khách đối tác 055', N'doitac055@example.com', N'0000435545', N'08/12/1983'),
    (56, N'Khách đối tác 056', N'doitac056@example.com', N'0000443464', N'09/05/1990'),
    (57, N'Khách đối tác 057', N'doitac057@example.com', N'0000451383', N'11/10/1997'),
    (58, N'Khách đối tác 058', N'doitac058@example.com', N'0000459302', N'11/03/1973'),
    (59, N'Khách đối tác 059', N'doitac059@example.com', N'0000467221', N'03/03/1985'),
    (60, N'Khách đối tác 060', N'doitac060@example.com', N'0000475140', N'11/11/1990'),
    (61, N'Khách đối tác 061', N'doitac061@example.com', N'0000483059', N'1994-06-28'),
    (62, N'Khách đối tác 062', N'doitac062@example.com', N'0000490978', N'1970-11-11'),
    (63, N'Khách đối tác 063', N'doitac063@example.com', N'0000498897', N'1977-04-22'),
    (64, N'Khách đối tác 064', N'doitac064@example.com', N'0000506816', N'1984-09-05'),
    (65, N'Khách đối tác 065', N'doitac065@example.com', N'0000514735', N'1991-02-16'),
    (66, N'Khách đối tác 066', N'doitac066@example.com', N'0000522654', N'1998-07-27'),
    (67, N'Khách đối tác 067', N'doitac067@example.com', N'0000530573', N'1974-12-10'),
    (68, N'Khách đối tác 068', N'doitac068@example.com', N'0000538492', N'1981-05-21'),
    (69, N'Khách đối tác 069', N'doitac069@example.com', N'0000546411', N'1988-10-04'),
    (70, N'Khách đối tác 070', N'doitac070@example.com', N'0000554330', N'1995-03-15'),
    (71, N'Khách đối tác 071', N'doitac071@example.com', N'0000562249', N'1971-08-26'),
    (72, N'Khách đối tác 072', N'doitac072@example.com', N'0000570168', N'1978-01-09'),
    (73, N'Khách đối tác 073', N'doitac073@example.com', N'0000578087', N'1985-06-20'),
    (74, N'Khách đối tác 074', N'doitac074@example.com', N'0000586006', N'1992-11-03'),
    (75, N'Khách đối tác 075', N'doitac075@example.com', N'0000593925', NULL),
    (76, N'Khách đối tác 076', N'doitac076@example.com', N'0000601844', N'1975-09-25'),
    (77, N'Khách đối tác 077', N'doitac077@example.com', N'0000609763', N'1982-02-08'),
    (78, N'Khách đối tác 078', N'doitac078@example.com', N'0000617682', N'1989-07-19'),
    (79, N'Khách đối tác 079', N'doitac079@example.com', N'0000625601', N'1996-12-02'),
    (80, N'Khách đối tác 080', N'doitac080@example.com', NULL, N'1972-05-13'),
    (81, N'Khách đối tác 081', N'doitac081@example.com', N'0000641439', N'1979-10-24'),
    (82, N'Khách đối tác 082', N'doitac082@example.com', N'0000649358', N'1986-03-07'),
    (83, N'Khách đối tác 083', N'doitac083@example.com', N'0000657277', N'1993-08-18'),
    (84, N'Khách đối tác 084', N'doitac084@example.com', N'0000665196', N'2000-01-01'),
    (85, N'Khách đối tác 085', N'doitac085@example.com', N'0000673115', N'1976-06-12'),
    (86, N'Khách đối tác 086', N'doitac086@example.com', N'0000681034', N'1983-11-23'),
    (87, N'Khách đối tác 087', N'doitac087@example.com', N'0000688953', N'1990-04-06'),
    (88, N'Khách đối tác 088', N'doitac088@example.com', N'0000696872', N'1997-09-17'),
    (89, N'Khách đối tác 089', N'doitac089@example.com', N'0000704791', N'1973-02-28'),
    (90, N'Khách đối tác 090', N'doitac090@example.com', N'0000712710', N'1980-07-11'),
    (91, N'Khách đối tác 091', N'doitac091@example.com', N'0000720629', N'1987-12-22'),
    (92, N'Khách đối tác 092', N'doitac092@example.com', N'0000728548', N'1994-05-05'),
    (93, N'Khách đối tác 093', N'doitac093@example.com', N'0000736467', N'1970-10-16'),
    (94, N'Khách đối tác 094', N'doitac094@example.com', N'0000744386', N'1977-03-27'),
    (95, N'Khách đối tác 095', N'doitac095@example.com', N'0000752305', N'1984-08-10'),
    (96, N'Khách đối tác 096', N'doitac096@example.com', N'0000760224', N'1991-01-21'),
    (97, N'Khách đối tác 097', N'doitac097@example.com', N'0000768143', N'1998-06-04'),
    (98, N'Khách đối tác 098', N'doitac098@example.com', N'0000776062', N'1974-11-15'),
    (99, N'Khách đối tác 099', N'doitac099@example.com', N'0000783981', N'1981-04-26'),
    (100, N'Khách đối tác 100', N'doitac100@example.com', NULL, NULL),
    (101, N'Khách đối tác 101', N'doitac101@example.com', N'0000799819', N'1995-02-20'),
    (102, N'Khách đối tác 102', N'doitac102@example.com', N'0000807738', N'1971-07-03'),
    (103, N'Khách đối tác 103', N'doitac103@example.com', N'0000815657', N'1978-12-14'),
    (104, N'Khách đối tác 104', N'doitac104@example.com', N'0000823576', N'1985-05-25'),
    (105, N'Khách đối tác 105', N'doitac105@example.com', N'0000831495', N'1992-10-08'),
    (106, N'Khách đối tác 106', N'doitac106@example.com', N'0000839414', N'1999-03-19'),
    (107, N'Khách đối tác 107', N'doitac107@example.com', N'0000847333', N'1975-08-02'),
    (108, N'Khách đối tác 108', N'doitac108@example.com', N'0000855252', N'1982-01-13'),
    (109, N'Khách đối tác 109', N'doitac109@example.com', N'0000863171', N'1989-06-24'),
    (110, N'Khách đối tác 110', N'doitac110@example.com', N'0000871090', N'1996-11-07'),
    (111, N'Khách đối tác 111', N'doitac111@example.com', N'0000879009', N'1972-04-18'),
    (112, N'Khách đối tác 112', N'doitac112@example.com', N'0000886928', N'1979-09-01'),
    (113, N'Khách đối tác 113', N'doitac113@example.com', N'0000894847', N'1986-02-12'),
    (114, N'Khách đối tác 114', N'doitac114@example.com', N'0000902766', N'1993-07-23'),
    (115, N'Khách đối tác 115', N'doitac115@example.com', N'0000910685', N'2000-12-06'),
    (116, N'Khách đối tác 116', N'doitac116@example.com', N'0000918604', N'1976-05-17'),
    (117, N'Khách đối tác 117', N'doitac117@example.com', N'0000926523', N'1983-10-28'),
    (118, N'Khách đối tác 118', N'doitac118@example.com', N'0000934442', N'1990-03-11'),
    (119, N'Khách đối tác 119', N'doitac119@example.com', N'0000942361', N'1997-08-22'),
    (120, N'Khách đối tác 120', N'doitac120@example.com', NULL, N'1973-01-05'),
    (121, N'Khách đối tác 121', N'doitac121@example.com', N'0000958199', N'1980-06-16'),
    (122, N'Khách đối tác 122', N'doitac122@example.com', N'0000966118', N'1987-11-27'),
    (123, N'Khách đối tác 123', N'doitac123@example.com', N'0000974037', N'1994-04-10'),
    (124, N'Khách đối tác 124', N'doitac124@example.com', N'0000981956', N'1970-09-21'),
    (125, N'Khách đối tác 125', N'doitac125@example.com', N'0000989875', NULL),
    (126, N'Khách đối tác 126', N'doitac126@example.com', N'0000997794', N'1984-07-15'),
    (127, N'Khách đối tác 127', N'doitac127@example.com', N'0001005713', N'1991-12-26'),
    (128, N'Khách đối tác 128', N'doitac128@example.com', N'0001013632', N'1998-05-09'),
    (129, N'Khách đối tác 129', N'doitac129@example.com', N'0001021551', N'1974-10-20'),
    (130, N'Khách đối tác 130', N'doitac130@example.com', N'0001029470', N'1981-03-03'),
    (131, N'Khách đối tác 131', N'doitac131@example.com', N'0001037389', N'1988-08-14'),
    (132, N'Khách đối tác 132', N'doitac132@example.com', N'0001045308', N'1995-01-25'),
    (133, N'Khách đối tác 133', N'doitac133@example.com', N'0001053227', N'1971-06-08'),
    (134, N'Khách đối tác 134', N'doitac134@example.com', N'0001061146', N'1978-11-19'),
    (135, N'Khách đối tác 135', N'doitac135@example.com', N'0001069065', N'1985-04-02'),
    (136, N'Khách đối tác 136', N'doitac136@example.com', N'0001076984', N'1992-09-13'),
    (137, N'Khách đối tác 137', N'doitac137@example.com', N'0001084903', N'1999-02-24'),
    (138, N'Khách đối tác 138', N'doitac138@example.com', N'0001092822', N'1975-07-07'),
    (139, N'Khách đối tác 139', N'doitac139@example.com', N'0001100741', N'1982-12-18'),
    (140, N'Khách đối tác 140', N'doitac140@example.com', NULL, N'1989-05-01'),
    (141, N'Khách đối tác 141', N'doitac141@example.com', N'0001116579', N'1996-10-12'),
    (142, N'Khách đối tác 142', N'doitac142@example.com', N'0001124498', N'1972-03-23'),
    (143, N'Khách đối tác 143', N'doitac143@example.com', N'0001132417', N'1979-08-06'),
    (144, N'Khách đối tác 144', N'doitac144@example.com', N'0001140336', N'1986-01-17'),
    (145, N'Khách đối tác 145', N'doitac145@example.com', N'0001148255', N'1993-06-28'),
    (146, N'Khách đối tác 146', N'doitac146@example.com', N'0001156174', N'2000-11-11'),
    (147, N'Khách đối tác 147', N'doitac147@example.com', N'0001164093', N'1976-04-22'),
    (148, N'Khách đối tác 148', N'doitac148@example.com', N'0001172012', N'1983-09-05'),
    (149, N'Khách đối tác 149', N'doitac149@example.com', N'0001179931', N'1990-02-16'),
    (150, N'Khách đối tác 150', N'doitac150@example.com', N'0001187850', NULL),
    (151, N'Khách đối tác 151', N'doitac151@example.com', N'0001195769', N'1973-12-10'),
    (152, N'Khách đối tác 152', N'doitac152@example.com', N'0001203688', N'1980-05-21'),
    (153, N'Khách đối tác 153', N'doitac153@example.com', N'0001211607', N'1987-10-04'),
    (154, N'Khách đối tác 154', N'doitac154@example.com', N'0001219526', N'1994-03-15'),
    (155, N'Khách đối tác 155', N'doitac155@example.com', N'0001227445', N'1970-08-26'),
    (156, N'Khách đối tác 156', N'doitac156@example.com', N'0001235364', N'1977-01-09'),
    (157, N'Khách đối tác 157', N'doitac157@example.com', N'0001243283', N'1984-06-20'),
    (158, N'Khách đối tác 158', N'doitac158@example.com', N'0001251202', N'1991-11-03'),
    (159, N'Khách đối tác 159', N'doitac159@example.com', N'0001259121', N'1998-04-14'),
    (160, N'Khách đối tác 160', N'doitac160@example.com', NULL, N'1974-09-25'),
    (161, N'Khách đối tác 161', N'doitac161@example.com', N'0001274959', N'1981-02-08'),
    (162, N'Khách đối tác 162', N'doitac162@example.com', N'0001282878', N'1988-07-19'),
    (163, N'Khách đối tác 163', N'doitac163@example.com', N'0001290797', N'1995-12-02'),
    (164, N'Khách đối tác 164', N'doitac164@example.com', N'0001298716', N'1971-05-13'),
    (165, N'Khách đối tác 165', N'doitac165@example.com', N'0001306635', N'1978-10-24'),
    (166, N'Khách đối tác 166', N'doitac166@example.com', N'0001314554', N'1985-03-07'),
    (167, N'Khách đối tác 167', N'doitac167@example.com', N'0001322473', N'1992-08-18'),
    (168, N'Khách đối tác 168', N'doitac168@example.com', N'0001330392', N'1999-01-01'),
    (169, N'Khách đối tác 169', N'doitac169@example.com', N'0001338311', N'1975-06-12'),
    (170, N'Khách đối tác 170', N'doitac170@example.com', N'0001346230', N'1982-11-23'),
    (171, N'Khách đối tác 171', N'doitac171@example.com', N'0001354149', N'1989-04-06'),
    (172, N'Khách đối tác 172', N'doitac172@example.com', N'0001362068', N'1996-09-17'),
    (173, N'Khách đối tác 173', N'doitac173@example.com', N'0001369987', N'1972-02-28'),
    (174, N'Khách đối tác 174', N'doitac174@example.com', N'0001377906', N'1979-07-11'),
    (175, N'Khách đối tác 175', N'doitac175@example.com', N'0001385825', NULL),
    (176, N'Khách đối tác 176', N'doitac176@example.com', N'0001393744', N'1993-05-05'),
    (177, N'Khách đối tác 177', N'doitac177@example.com', N'0001401663', N'2000-10-16'),
    (178, N'Khách đối tác 178', N'doitac178@example.com', N'0001409582', N'1976-03-27'),
    (179, N'Khách đối tác 179', N'doitac179@example.com', N'0001417501', N'1983-08-10'),
    (180, N'Khách đối tác 180', N'doitac180@example.com', NULL, N'1990-01-21'),
    (181, N'Khách đối tác 181', N'doitac181@example.com', N'0001433339', N'1997-06-04'),
    (182, N'Khách đối tác 182', N'doitac182@example.com', N'0001441258', N'1973-11-15'),
    (183, N'Khách đối tác 183', N'doitac183@example.com', N'0001449177', N'1980-04-26'),
    (184, N'Khách đối tác 184', N'doitac184@example.com', N'0001457096', N'1987-09-09'),
    (185, N'Khách đối tác 185', N'doitac185@example.com', N'0001465015', N'1994-02-20'),
    (186, N'Khách đối tác 186', N'doitac186@example.com', N'0001472934', N'1970-07-03'),
    (187, N'Khách đối tác 187', N'doitac187@example.com', N'0001480853', N'1977-12-14'),
    (188, N'Khách đối tác 188', N'doitac188@example.com', N'0001488772', N'1984-05-25'),
    (189, N'Khách đối tác 189', N'doitac189@example.com', N'0001496691', N'1991-10-08'),
    (190, N'Khách đối tác 190', N'doitac190@example.com', N'0001504610', N'1998-03-19'),
    (191, N'Khách đối tác 191', N'doitac191@example.com', N'0001512529', N'1974-08-02'),
    (192, N'Khách đối tác 192', N'doitac192@example.com', N'0001520448', N'1981-01-13'),
    (193, N'Khách đối tác 193', N'doitac193@example.com', N'0001528367', N'1988-06-24'),
    (194, N'Khách đối tác 194', N'doitac194@example.com', N'0001536286', N'1995-11-07'),
    (195, N'Khách đối tác 195', N'doitac195@example.com', N'0001544205', N'1971-04-18'),
    (196, N'Khách đối tác 196', N'doitac196@example.com', N'000-196-ABC', N'1978-09-01'),
    (197, N'Khách đối tác 197', N'doitac197@example.com', N'00019707O', N'1985-02-12'),
    (198, N'Khách đối tác 198', N'doitac198@example.com', N'000.198.198', N'1992-07-23'),
    (199, N'Khách đối tác 199', N'doitac199@example.com', N'+84000199', N'1999-12-06'),
    (200, N'Khách đối tác 200', N'doitac200@example.com', N'000-200-ABC', N'1995-04-06'),
    (201, N'Khách đối tác 201', N'doitac201@example.com', N'000201 ext 1', N'1982-10-28'),
    (202, N'Khách đối tác 202', N'doitac202@example.com', N'0002O2O2O2', N'1989-03-11'),
    (203, N'Khách đối tác 203', N'doitac203@example.com', N'(000) 203-203', N'1996-08-22'),
    (204, N'Khách đối tác 204', N'doitac204@example.com', N'0000000001615476', N'1972-01-05'),
    (205, N'Khách đối tác 205', N'doitac205@example.com', N'0000000001623395', N'1979-06-16'),
    (206, N'Khách đối tác 206', N'doitac206@example.com', N'0000000001631314', N'1986-11-27'),
    (207, N'Khách đối tác 207', N'doitac207@example.com', N'0000000001639233', N'1993-04-10'),
    (208, N'Khách đối tác 208', N'doitac208@example.com', N'0000000001647152', N'2000-09-21'),
    (209, N'Khách đối tác 209', N'doitac209@example.com', N'0000000001655071', N'1976-02-04'),
    (210, N'Khách đối tác 210', N'doitac210@example.com', N'0000000001662990', N'1983-07-15'),
    (211, N'Khách đối tác 211', NULL, N'0001670909', N'1990-12-26'),
    (212, N'Khách đối tác 212', NULL, N'0001678828', N'1997-05-09'),
    (213, N'Khách đối tác 213', NULL, N'0001686747', N'1973-10-20'),
    (214, N'Khách đối tác 214', NULL, N'0001694666', N'1980-03-03'),
    (215, N'Khách đối tác 215', NULL, N'0001702585', N'1987-08-14'),
    (216, N'Khách đối tác 216', NULL, N'0001710504', N'1994-01-25'),
    (217, N'Khách đối tác 217', NULL, N'0001718423', N'1970-06-08'),
    (218, N'Khách đối tác 218', NULL, N'0001726342', N'1977-11-19'),
    (219, N'Khách đối tác 219', N'', N'0001734261', N'1984-04-02'),
    (220, N'Khách đối tác 220', N'', N'0001742180', N'1991-09-13'),
    (221, N'Khách đối tác 221', N'', N'0001750099', N'1998-02-24'),
    (222, N'Khách đối tác 222', N'', N'0001758018', N'1974-07-07'),
    (223, N'Khách đối tác 223', N'', N'0001765937', N'1981-12-18'),
    (224, N'Khách đối tác 224', N'', N'0001773856', N'1988-05-01'),
    (225, N'Khách đối tác 225', N'', N'0001781775', N'1995-10-12'),
    (226, N'Khách đối tác 226', N'doitac226@example', N'0001789694', N'1971-03-23'),
    (227, N'Khách đối tác 227', N'doitac227.example.com', N'0001797613', N'1978-08-06'),
    (228, N'Khách đối tác 228', N'@doitac228.example.com', N'0001805532', N'1985-01-17'),
    (229, N'Khách đối tác 229', N'doitac229@example', N'0001813451', N'1992-06-28'),
    (230, N'Khách đối tác 230', N'doitac230.example.com', NULL, N'1998-04-20'),
    (231, N'Khách đối tác 231', N'@doitac231.example.com', N'0001829289', N'1975-04-22'),
    (232, N'Khách đối tác 232', N'doitac232@example', N'0001837208', N'1982-09-05'),
    (233, N'Khách đối tác 233', N'doitac233.example.com', N'0001845127', N'1989-02-16'),
    (234, N'Khách đối tác 234', N'@doitac234.example.com', N'0001853046', N'1996-07-27'),
    (235, N'Khách đối tác 235', N'doitac235@example', N'0001860965', N'1972-12-10'),
    (236, N'Khách đối tác 236', N'doitac236.example.com', N'0001868884', N'1979-05-21'),
    (237, N'Khách đối tác 237', N'@doitac237.example.com', N'0001876803', N'1986-10-04'),
    (238, N'Khách đối tác 238', N'doitac238@example', N'0001884722', N'1993-03-15'),
    (239, N'Khách đối tác 239', N'doitac239.example.com', N'0001892641', N'2000-08-26'),
    (240, N'Khách đối tác 240', N'@doitac240.example.com', N'0001900560', N'1976-01-09'),
    (241, N'Khách đối tác 061', N'doitac061@example.com', N'0001908479', N'1983-06-20'),
    (242, N'Khách đối tác 062', N'doitac062@example.com', N'0001916398', N'1990-11-03'),
    (243, N'Khách đối tác 063', N'doitac063@example.com', N'0001924317', N'1997-04-14'),
    (244, N'Khách đối tác 064', N'doitac064@example.com', N'0001932236', N'1973-09-25'),
    (245, N'Khách đối tác 065', N'doitac065@example.com', N'0001940155', N'1980-02-08'),
    (246, N'Khách đối tác 066', N'doitac066@example.com', N'0001948074', N'1987-07-19'),
    (247, N'Khách đối tác 067', N'doitac067@example.com', N'0001955993', N'1994-12-02'),
    (248, N'Khách đối tác 068', N'doitac068@example.com', N'0001963912', N'1970-05-13'),
    (249, N'Khách đối tác 069', N'doitac069@example.com', N'0001971831', N'1977-10-24'),
    (250, N'Khách đối tác 070', N'doitac070@example.com', N'0001979750', N'1984-03-07'),
    (251, N'Khách đối tác 071', N'doitac071@example.com', N'0001987669', N'1991-08-18'),
    (252, N'Khách đối tác 072', N'doitac072@example.com', N'0001995588', N'1998-01-01'),
    (253, N'Khách đối tác 073', N'doitac073@example.com', N'0002003507', N'1974-06-12'),
    (254, N'Khách đối tác 074', N'doitac074@example.com', N'0002011426', N'1981-11-23'),
    (255, N'Khách đối tác 075', N'doitac075@example.com', N'0002019345', N'1988-04-06'),
    (256, N'Trần Thanh Trâm', N'kh0001.tram.tran@example.com', N'0002027264', N'1995-09-17'),
    (257, N'Đỗ Ngọc Uyên', N'kh0002.uyen.do@example.com', N'0002035183', N'1971-02-28'),
    (258, N'Nguyễn Thanh Mai', N'kh0003.mai.nguyen@example.com', N'0002043102', N'1978-07-11'),
    (259, N'Nguyễn Ngọc Lan', N'kh0004.lan.nguyen@example.com', N'0002051021', N'1985-12-22'),
    (260, N'Hoàng Đức Cường', N'kh0005.cuong.hoang@example.com', N'0002058940', N'1992-05-05'),
    (261, N'Hoàng Thu Vy', N'kh0006.vy.hoang@example.com', N'0002066859', N'1999-10-16'),
    (262, N'Hoàng Phương Trang', N'kh0007.trang.hoang@example.com', N'0002074778', N'1975-03-27'),
    (263, N'Nguyễn Thanh Lan', N'kh0008.lan.nguyen@example.com', N'0002082697', N'1982-08-10'),
    (264, N'Phan Công Bảo', N'kh0009.bao.phan@example.com', N'0002090616', N'1989-01-21'),
    (265, N'Lê Minh Hương', N'kh0010.huong.le@example.com', N'0002098535', N'1996-06-04'),
    (266, N'Trần Đức Nghĩa', N'kh0011.nghia.tran@example.com', N'0002106454', N'1972-11-15'),
    (267, N'Phạm Đức Dũng', N'kh0012.dung.pham@example.com', N'0002114373', N'1979-04-26'),
    (268, N'Nguyễn Quang Thắng', N'kh0013.thang.nguyen@example.com', N'0002122292', N'1986-09-09'),
    (269, N'Phạm Hồng Thảo', N'kh0014.thao.pham@example.com', N'0002130211', N'1993-02-20'),
    (270, N'Phan Hồng Châu', N'kh0015.chau.phan@example.com', N'0002138130', N'2000-07-03'),
    (271, NULL, N'doitac271@example.com', N'0002146049', N'1976-12-14'),
    (272, NULL, N'doitac272@example.com', N'0002153968', N'1983-05-25'),
    (273, NULL, N'doitac273@example.com', N'0002161887', N'1990-10-08'),
    (274, NULL, N'doitac274@example.com', N'0002169806', N'1997-03-19'),
    (275, NULL, N'doitac275@example.com', N'0002177725', N'1973-08-02'),
    (276, N'   ', N'doitac276@example.com', N'0002185644', N'1978-04-27'),
    (277, N'   ', N'doitac277@example.com', N'0002193563', N'1987-06-24'),
    (278, N'   ', N'doitac278@example.com', N'0002201482', N'1994-11-07'),
    (279, N'   ', N'doitac279@example.com', N'0002209401', N'1970-04-18'),
    (280, N'   ', N'doitac280@example.com', N'0002217320', N'1977-09-01'),
    (281, N'Khách đối tác 281', N'doitac281@example.com', N'0002225239', N'1990-02-30'),
    (282, N'Khách đối tác 282', N'doitac282@example.com', N'0002233158', N'1985-13-01'),
    (283, N'Khách đối tác 283', N'doitac283@example.com', N'0002241077', N'31/02/1988'),
    (284, N'Khách đối tác 284', N'doitac284@example.com', N'0002248996', N'30/02/1991'),
    (285, N'Khách đối tác 285', N'doitac285@example.com', N'0002256915', N'không rõ'),
    (286, N'Khách đối tác 286', N'doitac286@example.com', N'0002264834', N'15-08-1990'),
    (287, N'Khách đối tác 287', N'doitac287@example.com', N'0002272753', N'1990/08/45'),
    (288, N'Khách đối tác 288', N'doitac288@example.com', N'0002280672', N'00/00/0000'),
    (289, N'Khách đối tác 289', N'doitac289@example.com', N'0002288591', N'N/A'),
    (290, N'Khách đối tác 290', N'doitac290@example.com', N'0002296510', N'1989-02-29'),
    (291, N'Khách đối tác 291', N'doitac291@example.com', N'0002304429', N'2090-04-16'),
    (292, N'Khách đối tác 292', N'doitac292@example.com', N'0002312348', N'2090-05-17'),
    (293, N'Khách đối tác 293', N'doitac293@example.com', N'0002320267', N'2090-06-18'),
    (294, N'Khách đối tác 294', N'doitac294@example.com', N'0002328186', N'2090-07-19'),
    (295, N'Khách đối tác 295', N'doitac295@example.com', N'0002336105', N'2090-08-20'),
    (296, N'Khách đối tác 296', N'doitac296@example.com', N'0002344024', N'1890-09-21'),
    (297, N'Khách đối tác 297', N'doitac297@example.com', N'0002351943', N'1890-10-22'),
    (298, N'Khách đối tác 298', N'doitac298@example.com', N'0002359862', N'1890-11-23'),
    (299, N'Khách đối tác 299', N'doitac299@example.com', N'0002367781', N'1890-12-24'),
    (300, N'Khách đối tác 300', N'doitac300@example.com', N'0002375700', N'1890-01-10');

COMMIT TRANSACTION;

/* Kiểm tra L2A–L2I: chỉ đọc */
DECLARE @R TABLE (CheckID VARCHAR(4), Description NVARCHAR(200), Expected NVARCHAR(60), Observed NVARCHAR(60));

INSERT @R
SELECT 'L2A', N'Tổng số dòng trong bảng trung gian', N'300',
       CONCAT(COUNT(*), N'')
FROM dbo.Staging_CustomerImport;

INSERT @R
SELECT 'L2B', N'Email chưa chuẩn (chữ hoa / khoảng trắng thừa), dòng 1–30', N'30',
       CONCAT(COUNT(*), N'')
FROM dbo.Staging_CustomerImport
WHERE Email <> LOWER(LTRIM(RTRIM(Email))) COLLATE Latin1_General_CS_AS
  AND ImportRowID BETWEEN 1 AND 30;

INSERT @R
SELECT 'L2C', N'Ngày sinh dạng dd/MM/yyyy, dòng 31–60', N'30',
       CONCAT(COUNT(*), N'')
FROM dbo.Staging_CustomerImport
WHERE ImportRowID BETWEEN 31 AND 60
  AND DateOfBirth LIKE '[0-9][0-9]/[0-9][0-9]/[0-9][0-9][0-9][0-9]';

INSERT @R
SELECT 'L2D', N'SĐT có ký tự lạ (≤ 15 ký tự) · SĐT dài quá 15 ký tự', N'8 · 7',
       CONCAT(SUM(CASE WHEN Phone LIKE '%[^0-9]%' AND LEN(Phone) <= 15 THEN 1 ELSE 0 END), N' · ',
              SUM(CASE WHEN LEN(Phone) > 15 THEN 1 ELSE 0 END))
FROM dbo.Staging_CustomerImport;

INSERT @R
SELECT 'L2E', N'Thiếu email (NULL · chuỗi rỗng)', N'8 · 7',
       CONCAT(SUM(CASE WHEN Email IS NULL THEN 1 ELSE 0 END), N' · ',
              SUM(CASE WHEN Email = N'' THEN 1 ELSE 0 END))
FROM dbo.Staging_CustomerImport;

INSERT @R
SELECT 'L2F', N'Email có nội dung nhưng sai định dạng', N'15',
       CONCAT(COUNT(*), N'')
FROM dbo.Staging_CustomerImport
WHERE LTRIM(RTRIM(Email)) <> N'' AND Email NOT LIKE N'%_@_%._%';

INSERT @R
SELECT 'L2G', N'Email trùng khách đã có (khách 1–15)', N'15',
       CONCAT(COUNT(*), N'')
FROM dbo.Staging_CustomerImport AS s
JOIN dbo.Customers AS c ON c.Email = LOWER(LTRIM(RTRIM(s.Email)))
WHERE c.CustomerID BETWEEN 1 AND 15;

INSERT @R
SELECT 'L2H', N'Email trùng một dòng trước trong tệp (đếm dòng sau)', N'15',
       CONCAT(COUNT(*), N'')
FROM dbo.Staging_CustomerImport AS s
WHERE EXISTS (SELECT 1 FROM dbo.Staging_CustomerImport AS p
              WHERE p.ImportRowID < s.ImportRowID
                AND LOWER(LTRIM(RTRIM(p.Email))) = LOWER(LTRIM(RTRIM(s.Email)))
                AND LTRIM(RTRIM(s.Email)) <> N'');

INSERT @R
SELECT 'L2I', N'Họ tên NULL · họ tên toàn khoảng trắng · năm sinh 2090/1890', N'5 · 5 · 10',
       CONCAT(SUM(CASE WHEN FullName IS NULL THEN 1 ELSE 0 END), N' · ',
              SUM(CASE WHEN FullName IS NOT NULL AND LTRIM(RTRIM(FullName)) = N'' THEN 1 ELSE 0 END), N' · ',
              SUM(CASE WHEN DateOfBirth LIKE N'2090-%' OR DateOfBirth LIKE N'1890-%' THEN 1 ELSE 0 END))
FROM dbo.Staging_CustomerImport;

SELECT CheckID, Description, Expected, Observed,
       CASE WHEN Expected = Observed THEN 'PASS' ELSE 'FAIL' END AS Result
FROM @R ORDER BY CheckID;

SELECT CONCAT(N'Staging Lab02: ', SUM(CASE WHEN Expected = Observed THEN 1 ELSE 0 END), N'/', COUNT(*), N' PASS') AS Summary
FROM @R;
GO
