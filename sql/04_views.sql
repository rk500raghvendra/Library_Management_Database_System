USE library_management;

-- Books with total, available and issued copies
CREATE OR REPLACE VIEW vw_book_inventory AS
SELECT b.book_id, b.title, c.category_name,
       COUNT(bc.copy_id) AS total_copies,
       SUM(bc.copy_status = 'AVAILABLE') AS available_copies,
       SUM(bc.copy_status = 'ISSUED') AS issued_copies
FROM Books b
LEFT JOIN Categories c ON c.category_id = b.category_id
LEFT JOIN Book_Copies bc ON bc.book_id = b.book_id
GROUP BY b.book_id, b.title, c.category_name;

-- Books that are currently issued (not returned yet)
CREATE OR REPLACE VIEW vw_issued_books AS
SELECT t.transaction_id, u.user_id, u.user_name, b.title,
       bc.accession_no, t.issued_on, t.due_on
FROM Transactions t
JOIN Users u ON u.user_id = t.user_id
JOIN Book_Copies bc ON bc.copy_id = t.copy_id
JOIN Books b ON b.book_id = bc.book_id
WHERE t.returned_on IS NULL;

-- Issued books that are past the due date
CREATE OR REPLACE VIEW vw_overdue_books AS
SELECT transaction_id, user_id, user_name, title, accession_no, due_on,
       DATEDIFF(CURDATE(), due_on) AS days_overdue,
       DATEDIFF(CURDATE(), due_on) * 5 AS fine_so_far
FROM vw_issued_books
WHERE due_on < CURDATE();
