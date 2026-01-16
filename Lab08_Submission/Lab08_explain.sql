-- Lab08_explain.sql
USE ql_thu_vien;

-- 1) EXPLAIN BEFORE INDEX
EXPLAIN
SELECT l.loan_id, m.full_name, l.due_date, DATEDIFF(CURDATE(), l.due_date) AS overdue_days
FROM loans l
JOIN members m ON m.member_id = l.member_id
WHERE l.status = 'BORROWED' AND l.due_date < CURDATE();

EXPLAIN
SELECT l.member_id, m.full_name, COUNT(*) AS loans_last_30d
FROM loans l
JOIN members m ON m.member_id = l.member_id
WHERE l.loan_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
  AND l.status IN ('BORROWED','RETURNED')
GROUP BY l.member_id, m.full_name
HAVING COUNT(*) >= 3;

-- 2) CREATE INDEXES
CREATE INDEX idx_loans_status_due ON loans(status, due_date);
CREATE INDEX idx_loans_loanDate_member ON loans(loan_date, member_id);
CREATE INDEX idx_loan_items_book ON loan_items(book_id);

-- 3) EXPLAIN AFTER INDEX
EXPLAIN
SELECT l.loan_id, m.full_name, l.due_date, DATEDIFF(CURDATE(), l.due_date) AS overdue_days
FROM loans l
JOIN members m ON m.member_id = l.member_id
WHERE l.status = 'BORROWED' AND l.due_date < CURDATE();

EXPLAIN
SELECT l.member_id, m.full_name, COUNT(*) AS loans_last_30d
FROM loans l
JOIN members m ON m.member_id = l.member_id
WHERE l.loan_date >= DATE_SUB(CURDATE(), INTERVAL 30 DAY)
  AND l.status IN ('BORROWED','RETURNED')
GROUP BY l.member_id, m.full_name
HAVING COUNT(*) >= 3;