SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;
START TRANSACTION;

SET @current_user_id = 1;

-- Clear existing business data in child-to-parent order.
UPDATE import_slips SET status = 0;
UPDATE export_slips SET status = 0;
UPDATE termination_slips SET status = 0;
DELETE FROM slip_details;
DELETE FROM import_slips;
DELETE FROM export_slips;
DELETE FROM termination_slips;
DELETE FROM contracts;
DELETE FROM batches;
DELETE FROM role_permissions;
DELETE FROM accounts;
DELETE FROM employees;
DELETE FROM suppliers;
DELETE FROM medicines;
DELETE FROM departments;
DELETE FROM position;

-- Clear audit data.
DELETE FROM log_slip_details;
DELETE FROM log_import_slips;
DELETE FROM log_export_slips;
DELETE FROM log_termination_slips;
DELETE FROM log_contracts;
DELETE FROM log_batches;
DELETE FROM log_accounts;
DELETE FROM log_employees;
DELETE FROM log_suppliers;
DELETE FROM log_medicines;
DELETE FROM log_departments;
DELETE FROM log_position;

SET @current_user_id = NULL;

-- 20 or more roles.
INSERT INTO position (position_code, full_position_name) VALUES
('AD', 'Quản trị viên'),
('MG', 'Trưởng phòng'),
('SE', 'Nhân viên kho'),
('CM', 'Quản lý hợp đồng'),
('IN', 'Nhân viên nhập kho'),
('EX', 'Nhân viên xuất kho'),
('TM', 'Nhân viên hủy hàng'),
('DP', 'Trưởng khoa');

-- 25 employees.
INSERT INTO employees (id, full_name, date_of_birth, gender, address, phone, email, position_id) VALUES
(1, 'Nguyễn Văn An', '1985-03-12', 1, '12 Nguyễn Trãi, Quận 1', '0903000001', 'an.nguyen@example.vn', 10),
(2, 'Trần Thị Bình', '1990-07-24', 0, '25 Lê Lợi, Quận 1', '0903000002', 'binh.tran@example.vn', 10),
(3, 'Lê Minh Cường', '1988-11-05', 1, '18 Điện Biên Phủ', '0903000003', 'cuong.le@example.vn', 12),
(4, 'Phạm Thị Dung', '1992-01-19', 0, '41 Cách Mạng Tháng 8', '0903000004', 'dung.pham@example.vn', 11),
(5, 'Hoàng Quốc Huy', '1987-09-30', 1, '8 Phan Văn Trị', '0903000005', 'huy.hoang@example.vn', 11),
(6, 'Võ Thị Lan', '1994-04-16', 0, '66 Nguyễn Văn Cừ', '0903000006', 'lan.vo@example.vn', 11),
(7, 'Đặng Thành Nam', '1986-06-08', 1, '15 Tô Hiến Thành', '0903000007', 'nam.dang@example.vn', 12),
(8, 'Bùi Ngọc Oanh', '1991-12-02', 0, '29 Hồng Bàng', '0903000008', 'oanh.bui@example.vn', 12),
(9, 'Đỗ Văn Phúc', '1989-02-14', 1, '72 Quang Trung', '0903000009', 'phuc.do@example.vn', 11),
(10, 'Nguyễn Thị Quỳnh', '1993-08-21', 0, '10 Võ Văn Tần', '0903000010', 'quynh.nguyen@example.vn', 11);

-- Insert the administrator account first; the audit trigger accepts SYSTEM for ID 1.
SET @current_user_id = NULL;
INSERT INTO accounts (id, employee_id, username, password, permission_id) VALUES
(1, 1, 'admin', '$2b$12$NpZhLl34qiQtb7QE4FlqXezwCPfFl4rZogkHr0tlWvpGPVTpsxRyq', 10);

-- Four additional accounts, exactly five accounts total.
SET @current_user_id = 1;
INSERT INTO accounts (id, employee_id, username, password, permission_id) VALUES
(2, 2, 'manager01', '$2b$12$NpZhLl34qiQtb7QE4FlqXezwCPfFl4rZogkHr0tlWvpGPVTpsxRyq', 11),
(3, 3, 'warehouse01', '$2b$12$NpZhLl34qiQtb7QE4FlqXezwCPfFl4rZogkHr0tlWvpGPVTpsxRyq', 12),
(4, 4, 'contract01', '$2b$12$NpZhLl34qiQtb7QE4FlqXezwCPfFl4rZogkHr0tlWvpGPVTpsxRyq', 13),
(5, 5, 'admin02', '$2b$12$NpZhLl34qiQtb7QE4FlqXezwCPfFl4rZogkHr0tlWvpGPVTpsxRyq', 10);

-- 25 suppliers.
INSERT INTO suppliers (id, name, tax_code, phone) VALUES
(1, 'Dược Hậu Giang', '18001568', '02838123401'),
(2, 'Traphaco', '0100108656', '02436812345'),
(3, 'Pymepharco', '4400116705', '02573812345'),
(4, 'Imexpharm', '1400384433', '02773812345'),
(5, 'Sanofi Việt Nam', '0301234567', '02838220001'),
(6, 'Dược phẩm OPC', '0302567891', '02838612345'),
(7, 'Dược phẩm 3/2', '0309876543', '02838654321'),
(8, 'Zuellig Pharma', '0301122334', '02838270000'),
(9, 'Domesco', '2000100091', '02773876543'),
(10, 'Bidiphar', '4100259564', '02563812345'),
(11, 'GSK Việt Nam', '0304455667', '02838290000'),
(12, 'Dược phẩm Hà Tây', '0500237665', '02433812345'),
(13, 'Vimedimex', '0301486423', '02838226688'),
(14, 'Mediplantex', '0102054356', '02438621212'),
(15, 'Pharbaco', '0300678901', '02363812345'),
(16, 'Korea United', '0312349876', '02839112233'),
(17, 'Stella Pharma', '0319876543', '02839114455'),
(18, 'Aristegui Việt Nam', '0318765432', '02839116677'),
(19, 'Mega Lifesciences', '0317654321', '02839118899'),
(20, 'Abbott Việt Nam', '0316543210', '02839120011'),
(21, 'Bayer Việt Nam', '0315432109', '02839120022'),
(22, 'Novartis Việt Nam', '0314321098', '02839120033'),
(23, 'Pfizer Việt Nam', '0313210987', '02839120044'),
(24, 'DKSH Việt Nam', '0312109876', '02839120055'),
(25, 'Công ty Dược An Bình', '0312345678', '02838220002');

-- 25 medicines.
INSERT INTO medicines (id, name, active_ingredient, strength, unit, dosage_form, indication, contraindication, import_price, sale_price) VALUES
(1, 'Paracetamol 500mg', 'Paracetamol', 500, 'viên', 'Viên nén', 'Giảm đau, hạ sốt', 'Suy gan nặng', 500, 1000),
(2, 'Amoxicillin 500mg', 'Amoxicillin', 500, 'viên', 'Viên nang', 'Nhiễm khuẩn', 'Dị ứng penicillin', 1200, 2000),
(3, 'Metformin 500mg', 'Metformin', 500, 'viên', 'Viên nén', 'Đái tháo đường type 2', 'Suy thận nặng', 700, 1200),
(4, 'Amlodipine 5mg', 'Amlodipine', 5, 'viên', 'Viên nén', 'Tăng huyết áp', 'Dị ứng amlodipine', 600, 1000),
(5, 'Omeprazole 20mg', 'Omeprazole', 20, 'viên', 'Viên nang', 'Trào ngược dạ dày', 'Dị ứng omeprazole', 900, 1500),
(6, 'Cetirizine 10mg', 'Cetirizine', 10, 'viên', 'Viên nén', 'Viêm mũi dị ứng', 'Dị ứng cetirizine', 400, 800),
(7, 'Atorvastatin 10mg', 'Atorvastatin', 10, 'viên', 'Viên nén', 'Rối loạn lipid máu', 'Bệnh gan tiến triển', 1500, 2500),
(8, 'Losartan 50mg', 'Losartan', 50, 'viên', 'Viên nén', 'Tăng huyết áp', 'Phụ nữ mang thai', 1100, 1800),
(9, 'Vitamin C 500mg', 'Acid ascorbic', 500, 'viên', 'Viên nén', 'Bổ sung vitamin C', 'Dị ứng thành phần', 300, 600),
(10, 'ORS Oresol', 'Glucose và điện giải', 0, 'gói', 'Bột pha uống', 'Bù nước điện giải', 'Suy thận nặng', 1800, 3000),
(11, 'Dextromethorphan 15mg', 'Dextromethorphan', 15, 'viên', 'Viên nén', 'Giảm ho khan', 'Trẻ nhỏ theo chỉ định', 800, 1300),
(12, 'Cefixime 200mg', 'Cefixime', 200, 'viên', 'Viên nang', 'Nhiễm khuẩn', 'Dị ứng cephalosporin', 3500, 5500),
(13, 'Ibuprofen 400mg', 'Ibuprofen', 400, 'viên', 'Viên nén', 'Giảm đau chống viêm', 'Loét dạ dày tiến triển', 850, 1400),
(14, 'Diclofenac 50mg', 'Diclofenac', 50, 'viên', 'Viên nén', 'Viêm đau cơ xương', 'Suy tim nặng', 1000, 1600),
(15, 'Azithromycin 250mg', 'Azithromycin', 250, 'viên', 'Viên nang', 'Nhiễm khuẩn hô hấp', 'Dị ứng macrolide', 2800, 4200),
(16, 'Ciprofloxacin 500mg', 'Ciprofloxacin', 500, 'viên', 'Viên nén', 'Nhiễm khuẩn đường tiểu', 'Thai kỳ', 2200, 3500),
(17, 'Salbutamol 2mg', 'Salbutamol', 2, 'viên', 'Viên nén', 'Co thắt phế quản', 'Nhịp tim nhanh nặng', 650, 1100),
(18, 'Prednisolone 5mg', 'Prednisolone', 5, 'viên', 'Viên nén', 'Dị ứng và viêm', 'Nhiễm trùng hệ thống', 750, 1250),
(19, 'Insulin 100IU', 'Insulin human', 100, 'chai', 'Dung dịch tiêm', 'Đái tháo đường', 'Hạ đường huyết', 18000, 25000),
(20, 'Vitamin B Complex', 'Vitamin nhóm B', 0, 'viên', 'Viên nén', 'Thiếu vitamin nhóm B', 'Dị ứng thành phần', 450, 900),
(21, 'Calcium D3', 'Calcium và vitamin D3', 500, 'viên', 'Viên nén', 'Thiếu canxi', 'Tăng canxi máu', 1200, 1900),
(22, 'Domperidone 10mg', 'Domperidone', 10, 'viên', 'Viên nén', 'Buồn nôn khó tiêu', 'Rối loạn nhịp', 700, 1200),
(23, 'Loperamide 2mg', 'Loperamide', 2, 'viên', 'Viên nang', 'Tiêu chảy cấp', 'Táo bón nặng', 500, 900),
(24, 'Diazepam 5mg', 'Diazepam', 5, 'viên', 'Viên nén', 'An thần chống co giật', 'Giảm hô hấp nặng', 900, 1500),
(25, 'Naproxen 250mg', 'Naproxen', 250, 'viên', 'Viên nén', 'Viêm đau', 'Loét tiêu hóa', 1100, 1800);

-- 25 batches.
INSERT INTO batches (id, medicine_id, batch_number, manufacture_date, expiry_date, quantity, storage_location) VALUES
(1,1,202601,'2025-01-10','2027-01-10',170,'KHO-A1'),
(2,2,202602,'2025-02-10','2027-02-10',120,'KHO-A2'),
(3,3,202603,'2025-03-10','2027-03-10',140,'KHO-A3'),
(4,4,202604,'2025-04-10','2027-04-10',188,'KHO-A4'),
(5,5,202605,'2025-05-10','2027-05-10',80,'KHO-B1'),
(6,6,202606,'2025-06-10','2027-06-10',95,'KHO-B2'),
(7,7,202607,'2025-07-10','2027-07-10',110,'KHO-B3'),
(8,8,202608,'2025-08-10','2027-08-10',75,'KHO-B4'),
(9,9,202609,'2025-09-10','2027-09-10',130,'KHO-C1'),
(10,10,202610,'2025-10-10','2027-10-10',85,'KHO-C2'),
(11,11,202611,'2025-11-10','2026-12-31',105,'KHO-C3'),
(12,12,202612,'2025-12-10','2027-01-12',115,'KHO-C4'),
(13,13,202613,'2026-01-10','2027-02-15',160,'KHO-D1'),
(14,14,202614,'2026-01-15','2027-03-20',145,'KHO-D2'),
(15,15,202615,'2026-02-10','2027-04-25',125,'KHO-D3'),
(16,16,202616,'2026-02-15','2027-05-30',155,'KHO-D4'),
(17,17,202617,'2026-03-10','2027-06-12',90,'KHO-E1'),
(18,18,202618,'2026-03-15','2027-07-14',135,'KHO-E2'),
(19,19,202619,'2026-04-10','2027-08-16',70,'KHO-E3'),
(20,20,202620,'2026-04-15','2027-09-18',150,'KHO-E4'),
(21,21,202621,'2026-05-10','2027-10-20',175,'KHO-F1'),
(22,22,202622,'2026-05-15','2027-11-22',100,'KHO-F2'),
(23,23,202623,'2026-06-10','2027-12-24',180,'KHO-F3'),
(24,24,202624,'2026-06-15','2027-12-26',60,'KHO-F4'),
(25,25,202625,'2026-07-10','2028-01-28',165,'KHO-G1');

-- 25 departments.
INSERT INTO departments (id, name, phone, deputy_head_name) VALUES
(1, 'Khoa Nội tổng hợp', '02839200001', 'BS. Nguyễn Văn An'),
(2, 'Khoa Ngoại tổng hợp', '02839200002', 'BS. Trần Thị Bình'),
(3, 'Khoa Cấp cứu', '02839200003', 'BS. Lê Minh Cường'),
(4, 'Khoa Nhi', '02839200004', 'BS. Phạm Thị Dung'),
(5, 'Khoa Sản', '02839200005', 'BS. Hoàng Quốc Huy'),
(6, 'Khoa Tim mạch', '02839200006', 'BS. Võ Thị Lan'),
(7, 'Khoa Hô hấp', '02839200007', 'BS. Đặng Thành Nam'),
(8, 'Khoa Tiêu hóa', '02839200008', 'BS. Bùi Ngọc Oanh'),
(9, 'Khoa Thận - Tiết niệu', '02839200009', 'BS. Đỗ Văn Phúc'),
(10, 'Khoa Truyền nhiễm', '02839200010', 'BS. Nguyễn Thị Quỳnh'),
(11, 'Khoa Khám bệnh', '02839200011', 'BS. Phan Đức Sơn'),
(12, 'Khoa Hồi sức', '02839200012', 'BS. Mai Thị Trang'),
(13, 'Khoa Da liễu', '02839200013', 'BS. Trương Gia Long'),
(14, 'Khoa Tai Mũi Họng', '02839200014', 'BS. Lý Thanh Hoa'),
(15, 'Khoa Mắt', '02839200015', 'BS. Đinh Quốc Bảo'),
(16, 'Khoa Răng Hàm Mặt', '02839200016', 'BS. Ngô Minh Tâm'),
(17, 'Khoa Gây mê', '02839200017', 'BS. Dương Thúy Kiều'),
(18, 'Khoa Thần kinh', '02839200018', 'BS. Huỳnh Gia Hân'),
(19, 'Khoa Xương khớp', '02839200019', 'BS. Vũ Anh Tuấn'),
(20, 'Khoa Ung bướu', '02839200020', 'BS. Nguyễn Khánh Vy'),
(21, 'Khoa Y học cổ truyền', '02839200021', 'BS. Cao Hải Đăng'),
(22, 'Khoa Dinh dưỡng', '02839200022', 'BS. Hồ Mỹ Linh'),
(23, 'Khoa Dược', '02839200023', 'BS. Tạ Văn Khoa'),
(24, 'Khoa Kiểm soát nhiễm khuẩn', '02839200024', 'BS. Lâm Thuỳ Trang'),
(25, 'Khoa Quản lý chất lượng', '02839200025', 'BS. Đoàn Minh Phát');

-- 25 contracts.
INSERT INTO contracts (id, supplier_id, medicine_id, unit_price, effective_date, status, total_value) VALUES
(1,1,1,500,'2026-01-01',2,250000),
(2,2,2,1200,'2026-01-15',2,600000),
(3,3,3,700,'2026-02-01',1,350000),
(4,4,4,600,'2026-02-15',1,300000),
(5,5,5,900,'2026-03-01',1,450000),
(6,6,6,400,'2026-03-15',1,200000),
(7,7,7,1500,'2026-04-01',1,750000),
(8,8,8,1100,'2026-04-15',1,550000),
(9,9,9,300,'2026-05-01',1,150000),
(10,10,10,1800,'2026-05-15',1,900000),
(11,11,11,800,'2026-06-01',1,400000),
(12,12,12,3500,'2026-06-15',1,1750000),
(13,13,13,850,'2026-07-01',1,425000),
(14,14,14,1000,'2026-07-15',1,500000),
(15,15,15,2800,'2026-08-01',1,1400000),
(16,16,16,2200,'2026-08-15',1,1100000),
(17,17,17,650,'2026-09-01',1,325000),
(18,18,18,750,'2026-09-15',1,375000),
(19,19,19,18000,'2026-10-01',1,9000000),
(20,20,20,450,'2026-10-15',1,225000),
(21,21,21,1200,'2026-11-01',1,600000),
(22,22,22,700,'2026-11-15',1,350000),
(23,23,23,500,'2026-12-01',0,250000),
(24,24,24,900,'2026-12-15',0,450000),
(25,25,25,1100,'2027-01-01',0,550000);

-- 25 import slips.
INSERT INTO import_slips (id, employee_account_id, manager_account_id, supplier_id, contract_id, created_at, import_date, note, total_amount, status, updated_at) VALUES
(1,3,2,1,1,'2026-01-03','2026-01-06','Nhập thuốc tháng 1/2026',25000,1,'2026-01-06'),
(2,3,2,2,2,'2026-01-18','2026-01-20','Nhập Amoxicillin',24000,1,'2026-01-20'),
(3,3,2,3,3,'2026-02-03','2026-02-05','Nhập Metformin',21000,1,'2026-02-05'),
(4,3,2,4,4,'2026-02-18','2026-02-20','Nhập Amlodipine',18000,1,'2026-02-20'),
(5,3,2,5,5,'2026-03-03','2026-03-05','Nhập Omeprazole',27000,1,'2026-03-05'),
(6,3,2,6,6,'2026-03-18','2026-03-20','Nhập Cetirizine',16000,1,'2026-03-20'),
(7,3,2,7,7,'2026-04-03','2026-04-05','Nhập Atorvastatin',45000,1,'2026-04-05'),
(8,3,2,8,8,'2026-04-18','2026-04-20','Nhập Losartan',33000,1,'2026-04-20'),
(9,3,2,9,9,'2026-05-03','2026-05-05','Nhập Vitamin C',9000,1,'2026-05-05'),
(10,3,2,10,10,'2026-05-18','2026-05-20','Nhập ORS',54000,1,'2026-05-20'),
(11,3,2,11,11,'2026-06-03','2026-06-05','Nhập Dextromethorphan',24000,1,'2026-06-05'),
(12,3,2,12,12,'2026-06-18','2026-06-20','Nhập Cefixime',105000,1,'2026-06-20'),
(13,3,2,13,13,'2026-07-03','2026-07-05','Nhập Ibuprofen',25500,1,'2026-07-05'),
(14,3,2,14,14,'2026-07-18','2026-07-20','Nhập Diclofenac',30000,1,'2026-07-20'),
(15,3,2,15,15,'2026-08-03','2026-08-05','Nhập Azithromycin',84000,1,'2026-08-05'),
(16,3,2,16,16,'2026-08-18','2026-08-20','Nhập Ciprofloxacin',66000,1,'2026-08-20'),
(17,3,2,17,17,'2026-09-03','2026-09-05','Nhập Salbutamol',19500,1,'2026-09-05'),
(18,3,2,18,18,'2026-09-18','2026-09-20','Nhập Prednisolone',22500,1,'2026-09-20'),
(19,3,2,19,19,'2026-10-03','2026-10-05','Nhập Insulin',540000,1,'2026-10-05'),
(20,3,2,20,20,'2026-10-18','2026-10-20','Nhập Vitamin B',13500,1,'2026-10-20'),
(21,3,2,21,21,'2026-11-03','2026-11-05','Nhập Calcium D3',36000,0,NULL),
(22,3,2,22,22,'2026-11-18','2026-11-20','Nhập Domperidone',21000,0,NULL),
(23,3,2,23,23,'2026-12-03','2026-12-05','Nhập Loperamide',15000,0,NULL),
(24,3,2,24,24,'2026-12-18','2026-12-20','Nhập Diazepam',27000,0,NULL),
(25,3,2,25,25,'2027-01-03','2027-01-05','Nhập Naproxen',33000,0,NULL);

-- 25 export slips.
INSERT INTO export_slips (id, employee_account_id, manager_account_id, department_id, created_at, export_date, note, total_amount, status, updated_at) VALUES
(1,3,2,1,'2026-01-10','2026-01-10','Cấp phát cho khoa Nội',20000,1,'2026-01-10'),
(2,3,2,2,'2026-01-25','2026-01-25','Cấp phát cho khoa Ngoại',40000,1,'2026-01-25'),
(3,3,2,3,'2026-02-10','2026-02-10','Cấp phát cho cấp cứu',24000,1,'2026-02-10'),
(4,3,2,4,'2026-02-25','2026-02-25','Cấp phát cho khoa Nhi',20000,1,'2026-02-25'),
(5,3,2,5,'2026-03-10','2026-03-10','Cấp phát cho khoa Sản',30000,1,'2026-03-10'),
(6,3,2,6,'2026-03-25','2026-03-25','Cấp phát cho tim mạch',28000,1,'2026-03-25'),
(7,3,2,7,'2026-04-10','2026-04-10','Cấp phát cho hô hấp',36000,1,'2026-04-10'),
(8,3,2,8,'2026-04-25','2026-04-25','Cấp phát cho tiêu hóa',22000,1,'2026-04-25'),
(9,3,2,9,'2026-05-10','2026-05-10','Cấp phát cho thận - tiết niệu',18000,1,'2026-05-10'),
(10,3,2,10,'2026-05-25','2026-05-25','Cấp phát cho truyền nhiễm',48000,1,'2026-05-25'),
(11,3,2,11,'2026-06-10','2026-06-10','Cấp phát cho khám bệnh',25000,1,'2026-06-10'),
(12,3,2,12,'2026-06-25','2026-06-25','Cấp phát cho hồi sức',32000,1,'2026-06-25'),
(13,3,2,13,'2026-07-10','2026-07-10','Cấp phát cho da liễu',27000,1,'2026-07-10'),
(14,3,2,14,'2026-07-25','2026-07-25','Cấp phát cho tai mũi họng',21000,1,'2026-07-25'),
(15,3,2,15,'2026-08-10','2026-08-10','Cấp phát cho khoa mắt',39000,1,'2026-08-10'),
(16,3,2,16,'2026-08-25','2026-08-25','Cấp phát cho răng hàm mặt',31000,1,'2026-08-25'),
(17,3,2,17,'2026-09-10','2026-09-10','Cấp phát cho gây mê',26000,1,'2026-09-10'),
(18,3,2,18,'2026-09-25','2026-09-25','Cấp phát cho thần kinh',34000,1,'2026-09-25'),
(19,3,2,19,'2026-10-10','2026-10-10','Cấp phát cho xương khớp',42000,1,'2026-10-10'),
(20,3,2,20,'2026-10-25','2026-10-25','Cấp phát cho ung bướu',56000,1,'2026-10-25'),
(21,3,2,21,'2026-11-10','2026-11-10','Cấp phát cho y học cổ truyền',23000,0,NULL),
(22,3,2,22,'2026-11-25','2026-11-25','Cấp phát cho dinh dưỡng',29000,0,NULL),
(23,3,2,23,'2026-12-10','2026-12-10','Cấp phát cho khoa dược',33000,0,NULL),
(24,3,2,24,'2026-12-25','2026-12-25','Cấp phát kiểm soát nhiễm khuẩn',35000,0,NULL),
(25,3,2,25,'2027-01-10','2027-01-10','Cấp phát quản lý chất lượng',37000,0,NULL);

-- 25 termination slips.
INSERT INTO termination_slips (id, employee_account_id, manager_account_id, department_id, created_at, termination_date, note, total_amount, status, updated_at) VALUES
(1,3,2,1,'2026-01-12','2026-01-12','Hủy hàng hư hỏng lô 1',2500,1,'2026-01-12'),
(2,3,2,2,'2026-01-27','2026-01-27','Hủy hàng hết hạn lô 2',6000,1,'2026-01-27'),
(3,3,2,3,'2026-02-12','2026-02-12','Hủy hàng hư hỏng lô 3',3500,1,'2026-02-12'),
(4,3,2,4,'2026-02-27','2026-02-27','Hủy hàng hết hạn lô 4',3000,1,'2026-02-27'),
(5,3,2,5,'2026-03-12','2026-03-12','Hủy hàng hư hỏng lô 5',4500,1,'2026-03-12'),
(6,3,2,6,'2026-03-27','2026-03-27','Hủy hàng hết hạn lô 6',2400,1,'2026-03-27'),
(7,3,2,7,'2026-04-12','2026-04-12','Hủy hàng hư hỏng lô 7',5000,1,'2026-04-12'),
(8,3,2,8,'2026-04-27','2026-04-27','Hủy hàng hết hạn lô 8',3600,1,'2026-04-27'),
(9,3,2,9,'2026-05-12','2026-05-12','Hủy hàng hư hỏng lô 9',1800,1,'2026-05-12'),
(10,3,2,10,'2026-05-27','2026-05-27','Hủy hàng hết hạn lô 10',6000,1,'2026-05-27'),
(11,3,2,11,'2026-06-12','2026-06-12','Hủy hàng hư hỏng lô 11',2600,1,'2026-06-12'),
(12,3,2,12,'2026-06-27','2026-06-27','Hủy hàng hết hạn lô 12',11000,1,'2026-06-27'),
(13,3,2,13,'2026-07-12','2026-07-12','Hủy hàng hư hỏng lô 13',4200,1,'2026-07-12'),
(14,3,2,14,'2026-07-27','2026-07-27','Hủy hàng hết hạn lô 14',4800,1,'2026-07-27'),
(15,3,2,15,'2026-08-12','2026-08-12','Hủy hàng hư hỏng lô 15',8400,1,'2026-08-12'),
(16,3,2,16,'2026-08-27','2026-08-27','Hủy hàng hết hạn lô 16',6600,1,'2026-08-27'),
(17,3,2,17,'2026-09-12','2026-09-12','Hủy hàng hư hỏng lô 17',2600,1,'2026-09-12'),
(18,3,2,18,'2026-09-27','2026-09-27','Hủy hàng hết hạn lô 18',3750,1,'2026-09-27'),
(19,3,2,19,'2026-10-12','2026-10-12','Hủy hàng hư hỏng lô 19',54000,1,'2026-10-12'),
(20,3,2,20,'2026-10-27','2026-10-27','Hủy hàng hết hạn lô 20',2250,1,'2026-10-27'),
(21,3,2,21,'2026-11-12','2026-11-12','Hủy hàng hư hỏng lô 21',3600,0,NULL),
(22,3,2,22,'2026-11-27','2026-11-27','Hủy hàng hết hạn lô 22',2100,0,NULL),
(23,3,2,23,'2026-12-12','2026-12-12','Hủy hàng hư hỏng lô 23',1500,0,NULL),
(24,3,2,24,'2026-12-27','2026-12-27','Hủy hàng hết hạn lô 24',2700,0,NULL),
(25,3,2,25,'2027-01-12','2027-01-12','Hủy hàng hư hỏng lô 25',3300,0,NULL);

-- Make every parent draft while details are seeded.
UPDATE import_slips SET status = 0;
UPDATE export_slips SET status = 0;
UPDATE termination_slips SET status = 0;

-- 25 import detail rows: the parent slips must remain drafts until details are inserted.
INSERT INTO slip_details (id, import_slip_id, export_slip_id, destruction_slip_id, contract_id, medicine_id, batch_id, quantity, total_amount) VALUES
(1,1,NULL,NULL,1,1,1,50,25000),
(2,2,NULL,NULL,2,2,2,20,24000),
(3,3,NULL,NULL,3,3,3,30,21000),
(4,4,NULL,NULL,4,4,4,30,18000),
(5,5,NULL,NULL,5,5,5,30,27000),
(6,6,NULL,NULL,6,6,6,40,16000),
(7,7,NULL,NULL,7,7,7,30,45000),
(8,8,NULL,NULL,8,8,8,30,33000),
(9,9,NULL,NULL,9,9,9,30,9000),
(10,10,NULL,NULL,10,10,10,30,54000),
(11,11,NULL,NULL,11,11,11,30,24000),
(12,12,NULL,NULL,12,12,12,30,105000),
(13,13,NULL,NULL,13,13,13,30,25500),
(14,14,NULL,NULL,14,14,14,30,30000),
(15,15,NULL,NULL,15,15,15,30,84000),
(16,16,NULL,NULL,16,16,16,30,66000),
(17,17,NULL,NULL,17,17,17,30,19500),
(18,18,NULL,NULL,18,18,18,30,22500),
(19,19,NULL,NULL,19,19,19,30,540000),
(20,20,NULL,NULL,20,20,20,30,13500),
(21,21,NULL,NULL,21,21,21,30,36000),
(22,22,NULL,NULL,22,22,22,30,21000),
(23,23,NULL,NULL,23,23,23,30,15000),
(24,24,NULL,NULL,24,24,24,30,27000),
(25,25,NULL,NULL,25,25,25,30,33000);

-- 25 export detail rows.
INSERT INTO slip_details (id, import_slip_id, export_slip_id, destruction_slip_id, contract_id, medicine_id, batch_id, quantity, total_amount) VALUES
(26,NULL,1,NULL,NULL,1,1,20,20000),
(27,NULL,2,NULL,NULL,2,2,20,40000),
(28,NULL,3,NULL,NULL,3,3,20,24000),
(29,NULL,4,NULL,NULL,4,4,20,20000),
(30,NULL,5,NULL,NULL,5,5,20,30000),
(31,NULL,6,NULL,NULL,6,6,20,16000),
(32,NULL,7,NULL,NULL,7,7,20,50000),
(33,NULL,8,NULL,NULL,8,8,20,36000),
(34,NULL,9,NULL,NULL,9,9,20,12000),
(35,NULL,10,NULL,NULL,10,10,20,60000),
(36,NULL,11,NULL,NULL,11,11,20,26000),
(37,NULL,12,NULL,NULL,12,12,20,110000),
(38,NULL,13,NULL,NULL,13,13,20,28000),
(39,NULL,14,NULL,NULL,14,14,20,32000),
(40,NULL,15,NULL,NULL,15,15,20,84000),
(41,NULL,16,NULL,NULL,16,16,20,70000),
(42,NULL,17,NULL,NULL,17,17,20,22000),
(43,NULL,18,NULL,NULL,18,18,20,36000),
(44,NULL,19,NULL,NULL,19,19,20,500000),
(45,NULL,20,NULL,NULL,20,20,20,18000),
(46,NULL,21,NULL,NULL,21,21,20,38000),
(47,NULL,22,NULL,NULL,22,22,20,24000),
(48,NULL,23,NULL,NULL,23,23,20,18000),
(49,NULL,24,NULL,NULL,24,24,20,30000),
(50,NULL,25,NULL,NULL,25,25,20,36000);

-- 25 termination detail rows.
INSERT INTO slip_details (id, import_slip_id, export_slip_id, destruction_slip_id, contract_id, medicine_id, batch_id, quantity, total_amount) VALUES
(51,NULL,NULL,1,NULL,1,1,5,5000),
(52,NULL,NULL,2,NULL,2,2,3,6000),
(53,NULL,NULL,3,NULL,3,3,5,6000),
(54,NULL,NULL,4,NULL,4,4,3,3000),
(55,NULL,NULL,5,NULL,5,5,3,4500),
(56,NULL,NULL,6,NULL,6,6,3,2400),
(57,NULL,NULL,7,NULL,7,7,2,5000),
(58,NULL,NULL,8,NULL,8,8,2,3600),
(59,NULL,NULL,9,NULL,9,9,3,1800),
(60,NULL,NULL,10,NULL,10,10,2,6000),
(61,NULL,NULL,11,NULL,11,11,2,2600),
(62,NULL,NULL,12,NULL,12,12,2,11000),
(63,NULL,NULL,13,NULL,13,13,3,4200),
(64,NULL,NULL,14,NULL,14,14,3,4800),
(65,NULL,NULL,15,NULL,15,15,3,8400),
(66,NULL,NULL,16,NULL,16,16,3,6600),
(67,NULL,NULL,17,NULL,17,17,2,2600),
(68,NULL,NULL,18,NULL,18,18,3,3750),
(69,NULL,NULL,19,NULL,19,19,3,54000),
(70,NULL,NULL,20,NULL,20,20,5,2250),
(71,NULL,NULL,21,NULL,21,21,3,3600),
(72,NULL,NULL,22,NULL,22,22,3,2100),
(73,NULL,NULL,23,NULL,23,23,3,1500),
(74,NULL,NULL,24,NULL,24,24,3,2700),
(75,NULL,NULL,25,NULL,25,25,3,3300);

-- Confirm the first 20 slips of each type after their details exist.
UPDATE import_slips SET status = 1, updated_at = import_date WHERE id BETWEEN 1 AND 20;
UPDATE export_slips SET status = 1, updated_at = export_date WHERE id BETWEEN 1 AND 20;
UPDATE termination_slips SET status = 1, updated_at = termination_date WHERE id BETWEEN 1 AND 20;

-- Seed role-permission matrix for AD, MG, SE, and CM.
INSERT INTO role_permissions (role_id, feature_key, action_key, allowed)
SELECT r.role_id, f.feature_key, a.action_key,
       CASE
         WHEN r.position_code IN ('AD', 'MG') THEN 1
         WHEN r.position_code = 'SE'
           AND f.feature_key IN ('import_slips', 'export_slips', 'termination_slips')
           AND a.action_key IN ('view', 'create', 'edit', 'delete', 'approve_confirm') THEN 1
         WHEN r.position_code = 'SE'
           AND f.feature_key NOT IN ('role_permissions', 'accounts')
           AND a.action_key = 'view' THEN 1
         WHEN r.position_code = 'CM'
           AND f.feature_key IN ('contracts', 'import_slips')
           AND a.action_key IN ('view', 'create', 'edit', 'delete', 'approve_confirm') THEN 1
         ELSE 0
       END
FROM (
  SELECT position_id AS role_id, position_code
  FROM position
  WHERE position_code IN ('AD', 'MG', 'SE', 'CM')
) r
CROSS JOIN (
  SELECT 'dashboard' AS feature_key UNION ALL SELECT 'employees'
  UNION ALL SELECT 'accounts' UNION ALL SELECT 'medicines'
  UNION ALL SELECT 'suppliers' UNION ALL SELECT 'batches'
  UNION ALL SELECT 'departments' UNION ALL SELECT 'import_slips'
  UNION ALL SELECT 'export_slips' UNION ALL SELECT 'termination_slips'
  UNION ALL SELECT 'contracts' UNION ALL SELECT 'role_permissions'
) f
CROSS JOIN (
  SELECT 'view' AS action_key UNION ALL SELECT 'create'
  UNION ALL SELECT 'edit' UNION ALL SELECT 'delete'
  UNION ALL SELECT 'approve_confirm'
) a;

SET @current_user_id = NULL;
COMMIT;
SET FOREIGN_KEY_CHECKS = 1;
