-- Lab08_queries.sql
USE ql_thu_vien;

-- Q1
SELECT b.book_id, b.title, c.name AS category_name, p.name AS publisher_name, b.price, b.stock
FROM books b
JOIN categories c ON c.category_id = b.category_id
JOIN publishers p ON p.publisher_id = b.publisher_id
ORDER BY b.book_id;

-- Q2
SELECT c.category_id, c.name AS category_name, COUNT(b.book_id) AS total_books
FROM categories c
LEFT JOIN books b ON b.category_id = c.category_id
GROUP BY c.category_id, c.name
ORDER BY c.category_id;

-- Q3
SELECT l.loan_id, m.full_name AS member_name, l.loan_date, l.due_date, l.status
FROM loans l
JOIN members m ON m.member_id = l.member_id
ORDER BY l.loan_date DESC, l.loan_id DESC;

-- Q4
SELECT m.full_name AS member_name, b.title, li.qty, l.due_date
FROM loans l
JOIN members m ON m.member_id = l.member_id
JOIN loan_items li ON li.loan_id = l.loan_id
JOIN books b ON b.book_id = li.book_id
WHERE l.status = 'BORROWED'
ORDER BY l.due_date ASC, m.full_name, b.title;

-- Q5
SELECT b.book_id, b.title, SUM(li.qty) AS total_borrowed_qty
FROM loan_items li
JOIN books b ON b.book_id = li.book_id
GROUP BY b.book_id, b.title
ORDER BY total_borrowed_qty DESC, b.book_id ASC
LIMIT 5;

-- Q6
SELECT m.member_id, m.full_name AS member_name, COUNT(DISTINCT l.loan_id) AS total_loans
FROM members m
LEFT JOIN loans l ON l.member_id = m.member_id
GROUP BY m.member_id, m.full_name
ORDER BY total_loans DESC, m.member_id ASC;

-- Q7
SELECT b.book_id, b.title
FROM books b
LEFT JOIN loan_items li ON li.book_id = b.book_id
WHERE li.book_id IS NULL
ORDER BY b.book_id;

-- Q8
SELECT l.loan_id, m.full_name AS member_name, l.due_date, DATEDIFF(CURDATE(), l.due_date) AS overdue_days
FROM loans l
JOIN members m ON m.member_id = l.member_id
WHERE l.status = 'BORROWED' AND l.due_date < CURDATE()
ORDER BY overdue_days DESC, l.loan_id ASC;

-- Q9
SELECT c.category_id, c.name AS category_name, SUM(li.qty) AS total_qty
FROM categories c
JOIN books b ON b.category_id = c.category_id
JOIN loan_items li ON li.book_id = b.book_id
GROUP BY c.category_id, c.name
HAVING SUM(li.qty) >= 5
ORDER BY total_qty DESC, c.category_id ASC;

-- Q10
SELECT l.member_id, m.full_name AS member_name, COUNT(*) AS loans_last_30d
FROM loans l
JOIN members m ON m.member_id = l.member_id
WHERE l.loan_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
  AND l.status IN ('BORROWED','RETURNED')
GROUP BY l.member_id, m.full_name
HAVING COUNT(*) >= 3
ORDER BY loans_last_30d DESC, l.member_id ASC;