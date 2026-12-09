
SET NAMES utf8mb4;
-- Run once on an empty schema after seeding positions and adding import_slips.contract_id.
-- If a prior run failed, roll back that connection before retrying.
-- All seeded account passwords are "password".
SET @current_user_id = NULL;
START TRANSACTION;


INSERT INTO `employees` (`id`, `full_name`, `date_of_birth`, `gender`, `address`, `phone`, `email`, `position_id`) VALUES
(1, 'Nguyễn Văn An', '1985-03-12', '1', '12 Nguyễn Trãi, Quận 1, TP. Hồ Chí Minh', '0903000001', 'an.nguyen@example.vn', 1),
(2, 'Trần Thị Bình', '1990-07-24', '0', '25 Lê Lợi, Quận 1, TP. Hồ Chí Minh', '0903000002', 'binh.tran@example.vn', 2),
(3, 'Lê Minh Cường', '1988-11-05', '1', '18 Điện Biên Phủ, Bình Thạnh, TP. Hồ Chí Minh', '0903000003', 'cuong.le@example.vn', 3),
(4, 'Phạm Thị Dung', '1992-01-19', '0', '41 Cách Mạng Tháng 8, Quận 3, TP. Hồ Chí Minh', '0903000004', 'dung.pham@example.vn', 2),
(5, 'Hoàng Quốc Huy', '1987-09-30', '1', '8 Phan Văn Trị, Gò Vấp, TP. Hồ Chí Minh', '0903000005', 'huy.hoang@example.vn', 1),
(6, 'Võ Thị Lan', '1994-04-16', '0', '66 Nguyễn Văn Cừ, Quận 5, TP. Hồ Chí Minh', '0903000006', 'lan.vo@example.vn', 2),
(7, 'Đặng Thành Nam', '1986-06-08', '1', '15 Tô Hiến Thành, Quận 10, TP. Hồ Chí Minh', '0903000007', 'nam.dang@example.vn', 3),
(8, 'Bùi Ngọc Oanh', '1991-12-02', '0', '29 Hồng Bàng, Quận 5, TP. Hồ Chí Minh', '0903000008', 'oanh.bui@example.vn', 2),
(9, 'Đỗ Văn Phúc', '1989-02-14', '1', '72 Quang Trung, Gò Vấp, TP. Hồ Chí Minh', '0903000009', 'phuc.do@example.vn', 1),
(10, 'Nguyễn Thị Quỳnh', '1993-08-21', '0', '10 Võ Văn Tần, Quận 3, TP. Hồ Chí Minh', '0903000010', 'quynh.nguyen@example.vn', 2),
(11, 'Phan Đức Sơn', '1984-10-11', '1', '33 Nguyễn Oanh, Gò Vấp, TP. Hồ Chí Minh', '0903000011', 'son.phan@example.vn', 3),
(12, 'Mai Thị Trang', '1995-05-27', '0', '90 Trần Hưng Đạo, Quận 5, TP. Hồ Chí Minh', '0903000012', 'trang.mai@example.vn', 2);

SET @current_user_id = NULL;
INSERT INTO `accounts` (`id`, `employee_id`, `username`, `password`, `permission_id`) VALUES
(1, 1, 'admin', '$2b$12$AUje52O47I1ns7tE9mLRY.2FhZ/TW.73cJ/6HPPNs41DZncuLtwTG', NULL);

SET @current_user_id = 1;
INSERT INTO `accounts` (`id`, `employee_id`, `username`, `password`, `permission_id`) VALUES
(2, 2, 'TST1MG', '$2b$12$AUje52O47I1ns7tE9mLRY.2FhZ/TW.73cJ/6HPPNs41DZncuLtwTG', NULL),
(3, 3, 'TST1SE', '$2b$12$AUje52O47I1ns7tE9mLRY.2FhZ/TW.73cJ/6HPPNs41DZncuLtwTG', NULL),
(4, 4, 'TST2MG', '$2b$12$AUje52O47I1ns7tE9mLRY.2FhZ/TW.73cJ/6HPPNs41DZncuLtwTG', NULL),
(5, 5, 'TST1AD', '$2b$12$AUje52O47I1ns7tE9mLRY.2FhZ/TW.73cJ/6HPPNs41DZncuLtwTG', NULL),
(6, 6, 'TST3MG', '$2b$12$AUje52O47I1ns7tE9mLRY.2FhZ/TW.73cJ/6HPPNs41DZncuLtwTG', NULL),
(7, 7, 'TST2SE', '$2b$12$AUje52O47I1ns7tE9mLRY.2FhZ/TW.73cJ/6HPPNs41DZncuLtwTG', NULL),
(8, 8, 'TST4MG', '$2b$12$AUje52O47I1ns7tE9mLRY.2FhZ/TW.73cJ/6HPPNs41DZncuLtwTG', NULL),
(9, 9, 'TST2AD', '$2b$12$AUje52O47I1ns7tE9mLRY.2FhZ/TW.73cJ/6HPPNs41DZncuLtwTG', NULL),
(10, 10, 'TST5MG', '$2b$12$AUje52O47I1ns7tE9mLRY.2FhZ/TW.73cJ/6HPPNs41DZncuLtwTG', NULL),
(11, 11, 'TST3SE', '$2b$12$AUje52O47I1ns7tE9mLRY.2FhZ/TW.73cJ/6HPPNs41DZncuLtwTG', NULL),
(12, 12, 'TST6MG', '$2b$12$AUje52O47I1ns7tE9mLRY.2FhZ/TW.73cJ/6HPPNs41DZncuLtwTG', NULL);

INSERT INTO `medicines` (`id`, `name`, `active_ingredient`, `strength`, `unit`, `dosage_form`, `indication`, `contraindication`, `import_price`, `sale_price`) VALUES
(1, 'Paracetamol 500mg', 'Paracetamol', 500, 'viên', 'viên nén', 'Giảm đau, hạ sốt', 'Suy gan nặng', 500, 1000),
(2, 'Amoxicillin 500mg', 'Amoxicillin', 500, 'viên', 'viên nang', 'Điều trị nhiễm khuẩn', 'Dị ứng penicillin', 1200, 2000),
(3, 'Metformin 500mg', 'Metformin', 500, 'viên', 'viên nén', 'Điều trị đái tháo đường type 2', 'Suy thận nặng', 700, 1200),
(4, 'Amlodipine 5mg', 'Amlodipine', 5, 'viên', 'viên nén', 'Điều trị tăng huyết áp', 'Dị ứng amlodipine', 600, 1000),
(5, 'Omeprazole 20mg', 'Omeprazole', 20, 'viên', 'viên nang', 'Điều trị trào ngược dạ dày', 'Dị ứng omeprazole', 900, 1500),
(6, 'Cetirizine 10mg', 'Cetirizine', 10, 'viên', 'viên nén', 'Điều trị viêm mũi dị ứng', 'Dị ứng cetirizine', 400, 800),
(7, 'Atorvastatin 10mg', 'Atorvastatin', 10, 'viên', 'viên nén', 'Điều trị rối loạn lipid máu', 'Bệnh gan tiến triển', 1500, 2500),
(8, 'Losartan 50mg', 'Losartan', 50, 'viên', 'viên nén', 'Điều trị tăng huyết áp', 'Phụ nữ mang thai', 1100, 1800),
(9, 'Vitamin C 500mg', 'Acid ascorbic', 500, 'viên', 'viên nén', 'Bổ sung vitamin C', 'Dị ứng thành phần', 300, 600),
(10, 'ORS  Oresol', 'Glucose và điện giải', 0, 'gói', 'bột pha uống', 'Bù nước và điện giải', 'Suy thận nặng cần chỉ định', 1800, 3000),
(11, 'Dextromethorphan 15mg', 'Dextromethorphan', 15, 'viên', 'viên nén', 'Giảm ho khan', 'Trẻ nhỏ theo chống chỉ định', 800, 1300),
(12, 'Cefixime 200mg', 'Cefixime', 200, 'viên', 'viên nang', 'Điều trị nhiễm khuẩn', 'Dị ứng cephalosporin', 3500, 5500);

INSERT INTO `suppliers` (`id`, `name`, `tax_code`, `phone`) VALUES
(1, 'Dược Hậu Giang', '18001568', '02838123401'),
(2, 'Traphaco', '0100108656', '02436812345'),
(3, 'Pymepharco', '4400116705', '02573812345'),
(4, 'Imexpharm', '1400384433', '02773812345'),
(5, 'Sanofi-Aventis Việt Nam', '0301234567', '02838220001'),
(6, 'Dược phẩm OPC', '0302567891', '02838612345'),
(7, 'Dược phẩm 3/2', '0309876543', '02838654321'),
(8, 'Zuellig Pharma Việt Nam', '0301122334', '02838270000'),
(9, 'Domesco', '2000100091', '02773876543'),
(10, 'Bidiphar', '4100259564', '02563812345'),
(11, 'GSK Việt Nam', '0304455667', '02838290000'),
(12, 'Dược phẩm Hà Tây', '0500237665', '02433812345');

INSERT INTO `departments` (`id`, `name`, `phone`, `deputy_head_name`) VALUES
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
(12, 'Khoa Hồi sức tích cực', '02839200012', 'BS. Mai Thị Trang');

INSERT INTO `batches` (`id`, `medicine_id`, `batch_number`, `manufacture_date`, `expiry_date`, `quantity`, `storage_location`) VALUES
(1, 1, 202601, '2025-02-05 00:00:00', '2027-11-24 00:00:00', 125, 'KHO-02'),
(2, 2, 202602, '2025-03-05 00:00:00', '2027-03-05 00:00:00', 145, 'KHO-03'),
(3, 3, 202603, '2025-04-05 00:00:00', '2027-04-05 00:00:00', 115, 'KHO-04'),
(4, 4, 202604, '2025-05-05 00:00:00', '2027-05-05 00:00:00', 175, 'KHO-01'),
(5, 5, 202605, '2025-06-05 00:00:00', '2027-06-05 00:00:00', 80, 'KHO-02'),
(6, 6, 202606, '2025-07-05 00:00:00', '2027-07-05 00:00:00', 95, 'KHO-03'),
(7, 7, 202607, '2025-08-05 00:00:00', '2027-08-05 00:00:00', 110, 'KHO-04'),
(8, 8, 202608, '2025-09-05 00:00:00', '2027-09-05 00:00:00', 75, 'KHO-01'),
(9, 9, 202609, '2025-10-05 00:00:00', '2027-10-05 00:00:00', 130, 'KHO-02'),
(10, 10, 202610, '2025-01-05 00:00:00', '2027-01-05 00:00:00', 85, 'KHO-03'),
(11, 11, 202611, '2025-02-05 00:00:00', '2026-12-06 00:00:00', 105, 'KHO-04'),
(12, 12, 202612, '2025-03-05 00:00:00', '2027-01-12 00:00:00', 115, 'KHO-01');

INSERT INTO `contracts` (`id`, `supplier_id`, `medicine_id`, `unit_price`, `effective_date`, `status`, `total_value`) VALUES
(1, 1, 1, 500, '2025-02-01 00:00:00', 1, 2500000),
(2, 2, 2, 1200, '2025-03-01 00:00:00', 1, 6000000),
(3, 3, 3, 700, '2025-04-01 00:00:00', 1, 3500000),
(4, 4, 4, 600, '2025-05-01 00:00:00', 1, 3000000),
(5, 5, 5, 900, '2025-06-01 00:00:00', 1, 4500000),
(6, 6, 6, 400, '2025-07-01 00:00:00', 1, 2000000),
(7, 7, 7, 1500, '2025-08-01 00:00:00', 1, 7500000),
(8, 8, 8, 1100, '2025-09-01 00:00:00', 1, 5500000),
(9, 9, 9, 300, '2025-10-01 00:00:00', 1, 1500000),
(10, 10, 10, 1800, '2025-11-01 00:00:00', 1, 9000000),
(11, 11, 11, 800, '2025-12-01 00:00:00', 1, 4000000),
(12, 12, 12, 3500, '2025-01-01 00:00:00', 1, 17500000);

INSERT INTO `import_slips` (`id`, `employee_account_id`, `manager_account_id`, `supplier_id`, `contract_id`, `created_at`, `import_date`, `note`, `total_amount`, `status`, `updated_at`) VALUES
(1, 3, 2, 1, 1, '2026-03-06 08:30:00', '2026-03-06 09:00:00', 'Nhập thuốc theo hợp đồng số 001', 25000, 0, '2026-03-06 09:30:00'),
(2, 3, 2, 1, 1, '2026-04-07 08:30:00', '2026-04-07 09:00:00', 'Nhập tiếp thuốc theo hợp đồng số 001', 10000, 0, '2026-04-07 09:30:00'),
(3, 3, 2, 3, 3, '2026-05-08 08:30:00', '2026-05-08 09:00:00', 'Nhập thuốc theo hợp đồng số 003', 35000, 0, '2026-05-08 09:30:00'),
(4, 3, 2, 4, 4, '2026-06-09 08:30:00', '2026-06-09 09:00:00', 'Nhập thuốc theo hợp đồng số 004', 30000, 0, '2026-06-09 09:30:00'),
(5, 3, 2, 5, 5, '2026-07-10 08:30:00', '2026-07-10 09:00:00', 'Nhập thuốc theo hợp đồng số 005', 0, 0, '2026-07-10 09:30:00'),
(6, 3, 2, 6, 6, '2026-08-11 08:30:00', '2026-08-11 09:00:00', 'Nhập thuốc theo hợp đồng số 006', 0, 0, '2026-08-11 09:30:00'),
(7, 3, 2, 7, 7, '2026-09-12 08:30:00', '2026-09-12 09:00:00', 'Nhập thuốc theo hợp đồng số 007', 0, 0, '2026-09-12 09:30:00'),
(8, 3, 2, 8, 8, '2026-10-13 08:30:00', '2026-10-13 09:00:00', 'Nhập thuốc theo hợp đồng số 008', 0, 0, '2026-10-13 09:30:00'),
(9, 3, 2, 9, 9, '2026-11-14 08:30:00', '2026-11-14 09:00:00', 'Nhập thuốc theo hợp đồng số 009', 0, 0, '2026-11-14 09:30:00'),
(10, 3, 2, 10, 10, '2026-01-15 08:30:00', '2026-01-15 09:00:00', 'Nhập thuốc theo hợp đồng số 010', 0, 0, '2026-01-15 09:30:00'),
(11, 3, 2, 11, 11, '2026-02-16 08:30:00', '2026-02-16 09:00:00', 'Nhập thuốc theo hợp đồng số 011', 0, 0, '2026-02-16 09:30:00'),
(12, 3, 2, 12, 12, '2026-03-17 08:30:00', '2026-03-17 09:00:00', 'Nhập thuốc theo hợp đồng số 012', 0, 0, '2026-03-17 09:30:00');

INSERT INTO `export_slips` (`id`, `employee_account_id`, `manager_account_id`, `department_id`, `created_at`, `export_date`, `note`, `total_amount`, `status`, `updated_at`) VALUES
(1, 3, 2, 1, '2026-03-06 10:00:00', '2026-03-06 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Nội tổng hợp', 20000, 0, '2026-03-06 11:00:00'),
(2, 3, 2, 2, '2026-04-07 10:00:00', '2026-04-07 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Ngoại tổng hợp', 40000, 0, '2026-04-07 11:00:00'),
(3, 3, 2, 3, '2026-05-08 10:00:00', '2026-05-08 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Cấp cứu', 24000, 0, '2026-05-08 11:00:00'),
(4, 3, 2, 4, '2026-06-09 10:00:00', '2026-06-09 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Nhi', 20000, 0, '2026-06-09 11:00:00'),
(5, 3, 2, 5, '2026-07-10 10:00:00', '2026-07-10 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Sản', 0, 0, '2026-07-10 11:00:00'),
(6, 3, 2, 6, '2026-08-11 10:00:00', '2026-08-11 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Tim mạch', 0, 0, '2026-08-11 11:00:00'),
(7, 3, 2, 7, '2026-09-12 10:00:00', '2026-09-12 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Hô hấp', 0, 0, '2026-09-12 11:00:00'),
(8, 3, 2, 8, '2026-10-13 10:00:00', '2026-10-13 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Tiêu hóa', 0, 0, '2026-10-13 11:00:00'),
(9, 3, 2, 9, '2026-11-14 10:00:00', '2026-11-14 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Thận - Tiết niệu', 0, 0, '2026-11-14 11:00:00'),
(10, 3, 2, 10, '2026-01-15 10:00:00', '2026-01-15 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Truyền nhiễm', 0, 0, '2026-01-15 11:00:00'),
(11, 3, 2, 11, '2026-02-16 10:00:00', '2026-02-16 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Khám bệnh', 0, 0, '2026-02-16 11:00:00'),
(12, 3, 2, 12, '2026-03-17 10:00:00', '2026-03-17 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Hồi sức tích cực', 0, 0, '2026-03-17 11:00:00');

INSERT INTO `termination_slips` (`id`, `employee_account_id`, `manager_account_id`, `department_id`, `created_at`, `note`, `total_amount`, `status`, `updated_at`) VALUES
(1, 3, 2, 1, '2026-03-06 13:00:00', 'Hủy thuốc hết hạn/hư hỏng theo biên bản 001', 2500, 0, '2026-03-06 14:00:00'),
(2, 3, 2, 2, '2026-04-07 13:00:00', 'Hủy thuốc hết hạn/hư hỏng theo biên bản 002', 6000, 0, '2026-04-07 14:00:00'),
(3, 3, 2, 3, '2026-05-08 13:00:00', 'Hủy thuốc hết hạn/hư hỏng theo biên bản 003', 3500, 0, '2026-05-08 14:00:00'),
(4, 3, 2, 4, '2026-06-09 13:00:00', 'Hủy thuốc hết hạn/hư hỏng theo biên bản 004', 3000, 0, '2026-06-09 14:00:00'),
(5, 3, 2, 5, '2026-07-10 13:00:00', 'Hủy thuốc hết hạn/hư hỏng theo biên bản 005', 0, 0, '2026-07-10 14:00:00'),
(6, 3, 2, 6, '2026-08-11 13:00:00', 'Hủy thuốc hết hạn/hư hỏng theo biên bản 006', 0, 0, '2026-08-11 14:00:00');

INSERT INTO `slip_details` (`id`, `import_slip_id`, `export_slip_id`, `destruction_slip_id`, `contract_id`, `medicine_id`, `batch_id`, `quantity`, `total_amount`) VALUES
(1, 1, NULL, NULL, 1, 1, 1, 50, 25000),
(2, 2, NULL, NULL, 1, 1, 1, 20, 10000),
(3, 3, NULL, NULL, 3, 3, 3, 50, 35000),
(4, 4, NULL, NULL, 4, 4, 4, 50, 30000),
(5, NULL, 1, NULL, NULL, 1, 1, 20, 20000),
(6, NULL, 2, NULL, NULL, 2, 2, 20, 40000),
(7, NULL, 3, NULL, NULL, 3, 3, 20, 24000),
(8, NULL, 4, NULL, NULL, 4, 4, 20, 20000),
(9, NULL, NULL, 1, NULL, 1, 1, 5, 2500),
(10, NULL, NULL, 2, NULL, 2, 2, 5, 6000),
(11, NULL, NULL, 3, NULL, 3, 3, 5, 3500),
(12, NULL, NULL, 4, NULL, 4, 4, 5, 3000);

CALL UPDATE_IMPORT_SLIP(1, 3, 2, 1, 1, '2026-03-06 09:00:00', 'Nhập thuốc theo hợp đồng số 001', 25000, 1, 1);
CALL UPDATE_IMPORT_SLIP(2, 3, 2, 1, 1, '2026-04-07 09:00:00', 'Nhập tiếp thuốc theo hợp đồng số 001', 10000, 1, 1);
CALL UPDATE_IMPORT_SLIP(3, 3, 2, 3, 3, '2026-05-08 09:00:00', 'Nhập thuốc theo hợp đồng số 003', 35000, 1, 1);
CALL UPDATE_IMPORT_SLIP(4, 3, 2, 4, 4, '2026-06-09 09:00:00', 'Nhập thuốc theo hợp đồng số 004', 30000, 1, 1);

CALL UPDATE_EXPORT_SLIP(1, 3, 2, 1, '2026-03-06 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Nội tổng hợp', 20000, 1, 1);
CALL UPDATE_EXPORT_SLIP(2, 3, 2, 2, '2026-04-07 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Ngoại tổng hợp', 40000, 1, 1);
CALL UPDATE_EXPORT_SLIP(3, 3, 2, 3, '2026-05-08 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Cấp cứu', 24000, 1, 1);
CALL UPDATE_EXPORT_SLIP(4, 3, 2, 4, '2026-06-09 10:30:00', 'Xuất thuốc cấp cho khoa Khoa Nhi', 20000, 1, 1);

CALL UPDATE_TERMINATION_SLIP(1, 3, 2, 1, '2026-03-06 13:30:00', 'Hủy thuốc hết hạn/hư hỏng theo biên bản 001', 2500, 1, 1);
CALL UPDATE_TERMINATION_SLIP(2, 3, 2, 2, '2026-04-07 13:30:00', 'Hủy thuốc hết hạn/hư hỏng theo biên bản 002', 6000, 1, 1);
CALL UPDATE_TERMINATION_SLIP(3, 3, 2, 3, '2026-05-08 13:30:00', 'Hủy thuốc hết hạn/hư hỏng theo biên bản 003', 3500, 1, 1);
CALL UPDATE_TERMINATION_SLIP(4, 3, 2, 4, '2026-06-09 13:30:00', 'Hủy thuốc hết hạn/hư hỏng theo biên bản 004', 3000, 1, 1);

COMMIT;
SET @current_user_id = NULL;
