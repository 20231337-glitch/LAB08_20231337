-- Lab08_tests.sql
USE ql_thu_vien;

-- A) Constraint violation samples (run 1 by 1 to capture errors)

-- A1: UNIQUE phone
INSERT INTO members(full_name, phone) VALUES ('Dup Phone', '0901000001');

-- A2: CHECK stock >= 0
UPDATE books SET stock = -1 WHERE book_id = 1;

-- A3: CHECK qty > 0
INSERT INTO loan_items(loan_id, book_id, qty) VALUES (2, 2, 0);

-- A4: CHECK price > 0
INSERT INTO books(title, category_id, publisher_id, price, published_year, stock)
VALUES ('Bad Price Book', 1, 1, 0, 2020, 1);

-- A5: CHECK due_date >= loan_date
INSERT INTO loans(member_id, loan_date, due_date, status)
VALUES (1, CURDATE(), DATE_SUB(CURDATE(), INTERVAL 1 DAY), 'BORROWED');

-- B) ON DELETE tests

-- B1: RESTRICT (member has loans -> delete should FAIL)
DELETE FROM members WHERE member_id = 1;

-- B2: CASCADE (delete a loan -> loan_items should auto delete)
SELECT * FROM loan_items WHERE loan_id = 2;
DELETE FROM loans WHERE loan_id = 2;
SELECT * FROM loan_items WHERE loan_id = 2;