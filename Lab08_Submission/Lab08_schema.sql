-- ================================================
-- Lab08_schema.sql - PHIÊN BẢN HOÀN CHỈNH
-- Hệ thống quản lý thư viện (Library Management System)
-- Tương thích với MariaDB/MySQL (phpMyAdmin)
-- ================================================

-- Xóa database cũ nếu tồn tại
DROP DATABASE IF EXISTS ql_thu_vien;

-- Tạo database mới với charset UTF-8
CREATE DATABASE ql_thu_vien
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

-- Sử dụng database vừa tạo
USE ql_thu_vien;

-- ================================================
-- BẢNG 1: CATEGORIES (Danh mục sách)
-- ================================================
CREATE TABLE categories (
  category_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  CONSTRAINT uq_categories_name UNIQUE (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================================
-- BẢNG 2: PUBLISHERS (Nhà xuất bản)
-- ================================================
CREATE TABLE publishers (
  publisher_id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(120) NOT NULL,
  CONSTRAINT uq_publishers_name UNIQUE (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================================
-- BẢNG 3: BOOKS (Sách)
-- ================================================
CREATE TABLE books (
  book_id INT AUTO_INCREMENT PRIMARY KEY,
  title VARCHAR(200) NOT NULL,
  category_id INT NOT NULL,
  publisher_id INT NOT NULL,
  price DECIMAL(10,2) NOT NULL,
  published_year INT NOT NULL,
  stock INT NOT NULL DEFAULT 0,

  -- Ràng buộc check
  CONSTRAINT chk_books_price CHECK (price > 0),
  CONSTRAINT chk_books_stock CHECK (stock >= 0),
  CONSTRAINT chk_books_year CHECK (published_year BETWEEN 1900 AND 2100),

  -- Khóa ngoại
  CONSTRAINT fk_books_category
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,

  CONSTRAINT fk_books_publisher
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================================
-- BẢNG 4: MEMBERS (Thành viên)
-- ================================================
CREATE TABLE members (
  member_id INT AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  phone VARCHAR(20) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT uq_members_phone UNIQUE (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================================
-- BẢNG 5: LOANS (Phiếu mượn sách)
-- ================================================
CREATE TABLE loans (
  loan_id INT AUTO_INCREMENT PRIMARY KEY,
  member_id INT NOT NULL,
  loan_date DATE NOT NULL,
  due_date DATE NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'BORROWED',

  -- Ràng buộc check
  CONSTRAINT chk_loans_status CHECK (status IN ('BORROWED','RETURNED','CANCELLED')),
  CONSTRAINT chk_loans_due CHECK (due_date >= loan_date),

  -- Khóa ngoại
  CONSTRAINT fk_loans_member
    FOREIGN KEY (member_id) REFERENCES members(member_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================================
-- BẢNG 6: LOAN_ITEMS (Chi tiết phiếu mượn)
-- ================================================
CREATE TABLE loan_items (
  loan_id INT NOT NULL,
  book_id INT NOT NULL,
  qty INT NOT NULL,

  -- Khóa chính composite
  CONSTRAINT pk_loan_items PRIMARY KEY (loan_id, book_id),
  
  -- Ràng buộc check
  CONSTRAINT chk_loan_items_qty CHECK (qty > 0),

  -- Khóa ngoại
  CONSTRAINT fk_loan_items_loan
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,

  CONSTRAINT fk_loan_items_book
    FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ================================================
-- THÊM DỮ LIỆU MẪU
-- ================================================

-- Danh mục sách
INSERT INTO categories (category_id, name) VALUES
(1, 'Fiction'),
(2, 'Science'),
(3, 'History'),
(4, 'Technology'),
(5, 'Children');

-- Nhà xuất bản
INSERT INTO publishers (publisher_id, name) VALUES
(1, 'AlphaPub'),
(2, 'BetaBooks'),
(3, 'GammaPress');

-- Sách
INSERT INTO books (book_id, title, category_id, publisher_id, price, published_year, stock) VALUES
(1,  'The Quiet River',        1, 1, 120000, 2018, 10),
(2,  'Starlight Tales',         1, 2,  98000, 2020,  7),
(3,  'Physics 101',             2, 2, 150000, 2016,  5),
(4,  'Biology Basics',          2, 1, 135000, 2019,  8),
(5,  'World War II Overview',   3, 3, 175000, 2015,  4),
(6,  'Vietnam History Notes',   3, 1, 160000, 2021,  6),
(7,  'Clean Code VN',           4, 2, 210000, 2017,  3),
(8,  'Web Dev with PHP',        4, 1, 195000, 2022,  9),
(9,  'Database Design',         4, 3, 230000, 2014,  2),
(10, 'Kids Space Adventure',    5, 3,  85000, 2021, 12),
(11, 'Kids Learn Numbers',      5, 2,  65000, 2020, 15),
(12, 'Short Stories',           1, 3, 110000, 2013,  5),
(13, 'Chemistry Basics',        2, 3, 145000, 2018,  6),
(14, 'AI for Everyone',         4, 1, 240000, 2023,  4),
(15, 'Ancient Civilizations',   3, 2, 180000, 2012,  3);

-- Thành viên
INSERT INTO members (member_id, full_name, phone, created_at) VALUES
(1, 'Nguyen An',   '0901000001', NOW()),
(2, 'Tran Binh',   '0901000002', NOW()),
(3, 'Le Chi',      '0901000003', NOW()),
(4, 'Pham Dung',   '0901000004', NOW()),
(5, 'Hoang Em',    '0901000005', NOW()),
(6, 'Vu Giang',    '0901000006', NOW()),
(7, 'Do Hanh',     '0901000007', NOW()),
(8, 'Bui Khang',   '0901000008', NOW());

-- Phiếu mượn sách
INSERT INTO loans (loan_id, member_id, loan_date, due_date, status) VALUES
(1,  1, DATE_SUB(CURDATE(), INTERVAL 20 DAY), DATE_SUB(CURDATE(), INTERVAL  6 DAY), 'BORROWED'),
(2,  2, DATE_SUB(CURDATE(), INTERVAL  8 DAY), DATE_ADD(CURDATE(), INTERVAL  6 DAY), 'BORROWED'),
(3,  1, DATE_SUB(CURDATE(), INTERVAL 15 DAY), DATE_SUB(CURDATE(), INTERVAL  1 DAY), 'BORROWED'),
(4,  3, DATE_SUB(CURDATE(), INTERVAL 40 DAY), DATE_SUB(CURDATE(), INTERVAL 26 DAY), 'RETURNED'),
(5,  4, DATE_SUB(CURDATE(), INTERVAL 12 DAY), DATE_ADD(CURDATE(), INTERVAL  2 DAY), 'BORROWED'),
(6,  1, DATE_SUB(CURDATE(), INTERVAL  2 DAY), DATE_ADD(CURDATE(), INTERVAL 12 DAY), 'BORROWED'),
(7,  5, DATE_SUB(CURDATE(), INTERVAL 60 DAY), DATE_SUB(CURDATE(), INTERVAL 46 DAY), 'RETURNED'),
(8,  6, DATE_SUB(CURDATE(), INTERVAL  5 DAY), DATE_ADD(CURDATE(), INTERVAL  9 DAY), 'BORROWED'),
(9,  7, DATE_SUB(CURDATE(), INTERVAL 28 DAY), DATE_SUB(CURDATE(), INTERVAL 14 DAY), 'BORROWED'),
(10, 8, DATE_SUB(CURDATE(), INTERVAL  3 DAY), DATE_ADD(CURDATE(), INTERVAL 11 DAY), 'BORROWED'),
(11, 2, DATE_SUB(CURDATE(), INTERVAL 18 DAY), DATE_SUB(CURDATE(), INTERVAL  4 DAY), 'RETURNED'),
(12, 3, DATE_SUB(CURDATE(), INTERVAL 10 DAY), DATE_ADD(CURDATE(), INTERVAL  4 DAY), 'BORROWED');

-- Chi tiết phiếu mượn
INSERT INTO loan_items (loan_id, book_id, qty) VALUES
(1,  7, 1), (1,  8, 1), (1,  3, 2),
(2,  1, 1), (2,  3, 1),
(3,  7, 1), (3, 14, 1),
(4,  5, 1), (4,  6, 1),
(5,  8, 2), (5,  9, 1),
(6,  7, 1), (6,  8, 1), (6, 10, 1),
(7, 12, 1), (7,  2, 2),
(8,  3, 1), (8, 13, 1),
(9,  1, 1), (9, 15, 2),
(10,10, 1), (10,11, 1),
(11, 8, 1), (11, 7, 1),
(12, 4, 1), (12,14, 1);

-- ================================================
-- KIỂM TRA DỮ LIỆU
-- ================================================

-- Đếm số bản ghi trong mỗi bảng
SELECT 'categories' AS Bảng, COUNT(*) AS 'Số bản ghi' FROM categories
UNION ALL 
SELECT 'publishers', COUNT(*) FROM publishers
UNION ALL 
SELECT 'books', COUNT(*) FROM books
UNION ALL 
SELECT 'members', COUNT(*) FROM members
UNION ALL 
SELECT 'loans', COUNT(*) FROM loans
UNION ALL 
SELECT 'loan_items', COUNT(*) FROM loan_items;

-- ================================================
-- CÁC TRUY VẤN MẪU ĐỂ KIỂM TRA
-- ================================================

-- 1. Xem tất cả sách kèm danh mục và nhà xuất bản
SELECT 
    b.book_id AS 'Mã sách',
    b.title AS 'Tên sách',
    c.name AS 'Danh mục',
    p.name AS 'Nhà XB',
    b.price AS 'Giá',
    b.published_year AS 'Năm XB',
    b.stock AS 'Tồn kho'
FROM books b
JOIN categories c ON b.category_id = c.category_id
JOIN publishers p ON b.publisher_id = p.publisher_id
ORDER BY b.book_id;

-- 2. Xem các phiếu mượn đang còn hạn
SELECT 
    l.loan_id AS 'Mã phiếu',
    m.full_name AS 'Tên thành viên',
    l.loan_date AS 'Ngày mượn',
    l.due_date AS 'Hạn trả',
    l.status AS 'Trạng thái',
    DATEDIFF(l.due_date, CURDATE()) AS 'Số ngày còn lại'
FROM loans l
JOIN members m ON l.member_id = m.member_id
WHERE l.status = 'BORROWED'
ORDER BY l.due_date;

-- 3. Xem chi tiết sách được mượn trong mỗi phiếu
SELECT 
    l.loan_id AS 'Mã phiếu',
    m.full_name AS 'Thành viên',
    b.title AS 'Tên sách',
    li.qty AS 'Số lượng',
    l.loan_date AS 'Ngày mượn',
    l.due_date AS 'Hạn trả'
FROM loan_items li
JOIN loans l ON li.loan_id = l.loan_id
JOIN books b ON li.book_id = b.book_id
JOIN members m ON l.member_id = m.member_id
WHERE l.status = 'BORROWED'
ORDER BY l.loan_id, b.title;

-- 4. Thống kê số lượng sách theo danh mục
SELECT 
    c.name AS 'Danh mục',
    COUNT(b.book_id) AS 'Số đầu sách',
    SUM(b.stock) AS 'Tổng tồn kho'
FROM categories c
LEFT JOIN books b ON c.category_id = b.category_id
GROUP BY c.category_id, c.name
ORDER BY COUNT(b.book_id) DESC;

-- 5. Top 5 sách được mượn nhiều nhất
SELECT 
    b.book_id AS 'Mã sách',
    b.title AS 'Tên sách',
    c.name AS 'Danh mục',
    COUNT(li.loan_id) AS 'Số lần mượn',
    SUM(li.qty) AS 'Tổng số lượng mượn'
FROM books b
JOIN loan_items li ON b.book_id = li.book_id
JOIN categories c ON b.category_id = c.category_id
GROUP BY b.book_id, b.title, c.name
ORDER BY COUNT(li.loan_id) DESC, SUM(li.qty) DESC
LIMIT 5;

-- 6. Thành viên mượn sách nhiều nhất
SELECT 
    m.member_id AS 'Mã TV',
    m.full_name AS 'Tên thành viên',
    m.phone AS 'SĐT',
    COUNT(l.loan_id) AS 'Số lần mượn',
    SUM(CASE WHEN l.status = 'BORROWED' THEN 1 ELSE 0 END) AS 'Đang mượn',
    SUM(CASE WHEN l.status = 'RETURNED' THEN 1 ELSE 0 END) AS 'Đã trả'
FROM members m
LEFT JOIN loans l ON m.member_id = l.member_id
GROUP BY m.member_id, m.full_name, m.phone
ORDER BY COUNT(l.loan_id) DESC;

-- 7. Sách sắp hết (tồn kho < 5)
SELECT 
    b.book_id AS 'Mã sách',
    b.title AS 'Tên sách',
    b.stock AS 'Tồn kho',
    c.name AS 'Danh mục'
FROM books b
JOIN categories c ON b.category_id = c.category_id
WHERE b.stock < 5
ORDER BY b.stock ASC, b.title;

-- 8. Phiếu mượn quá hạn
SELECT 
    l.loan_id AS 'Mã phiếu',
    m.full_name AS 'Thành viên',
    m.phone AS 'SĐT',
    l.loan_date AS 'Ngày mượn',
    l.due_date AS 'Hạn trả',
    DATEDIFF(CURDATE(), l.due_date) AS 'Số ngày quá hạn'
FROM loans l
JOIN members m ON l.member_id = m.member_id
WHERE l.status = 'BORROWED' 
  AND l.due_date < CURDATE()
ORDER BY DATEDIFF(CURDATE(), l.due_date) DESC;

-- ================================================
-- HOÀN THÀNH
-- ================================================

SELECT '✅ ĐÃ TẠO DATABASE THÀNH CÔNG!' AS 'Thông báo';