USE library_management;

-- ===== PART 1: BASIC QUERIES =====

-- 1. List all books with their category and publisher
SELECT b.book_id, b.title, c.category_name, p.publisher_name, b.publication_year
FROM Books b
LEFT JOIN Categories c ON c.category_id = b.category_id
LEFT JOIN Publishers p ON p.publisher_id = b.publisher_id
ORDER BY b.title;

-- 2. Search books by title
SELECT book_id, title, isbn
FROM Books
WHERE title LIKE '%history%';

-- 3. Show all copies that are available
SELECT bc.copy_id, bc.accession_no, b.title, bc.shelf_location
FROM Book_Copies bc
JOIN Books b ON b.book_id = bc.book_id
WHERE bc.copy_status = 'AVAILABLE'
ORDER BY b.title;

-- 4. Show each book with its authors
SELECT b.title, GROUP_CONCAT(a.author_name SEPARATOR ', ') AS authors
FROM Books b
JOIN Book_Authors ba ON ba.book_id = b.book_id
JOIN Authors a ON a.author_id = ba.author_id
GROUP BY b.book_id, b.title
ORDER BY b.title;

-- 5. Borrowing history of one user
SELECT t.transaction_id, b.title, t.issued_on, t.due_on, t.returned_on, t.fine_amount
FROM Transactions t
JOIN Book_Copies bc ON bc.copy_id = t.copy_id
JOIN Books b ON b.book_id = bc.book_id
WHERE t.user_id = 1
ORDER BY t.issued_on DESC;

-- 6. Books written by authors from India
SELECT b.title, a.author_name
FROM Books b
JOIN Book_Authors ba ON ba.book_id = b.book_id
JOIN Authors a ON a.author_id = ba.author_id
WHERE a.country = 'India'
ORDER BY b.title;

-- ===== PART 2: INSERT, UPDATE, DELETE (the test user is removed at the end) =====

-- 1. Register a new user
INSERT INTO Users (user_name, email, phone, joined_on)
VALUES ('Test User', 'test.user@example.com', '9876501099', CURDATE());

-- 2. Update the user's phone number and suspend the membership
UPDATE Users
SET phone = '9876501100', user_status = 'SUSPENDED'
WHERE email = 'test.user@example.com';

SELECT * FROM Users WHERE email = 'test.user@example.com';

-- 3. Delete the test user
DELETE FROM Users
WHERE email = 'test.user@example.com';

-- ===== PART 3: REPORT QUERIES =====

-- 1. Five most borrowed books
SELECT b.title, COUNT(t.transaction_id) AS times_borrowed
FROM Books b
JOIN Book_Copies bc ON bc.book_id = b.book_id
JOIN Transactions t ON t.copy_id = bc.copy_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC, b.title
LIMIT 5;

-- 2. Overdue books with number of days overdue
SELECT u.user_name, u.email, b.title, t.due_on,
       DATEDIFF(CURDATE(), t.due_on) AS days_overdue
FROM Transactions t
JOIN Users u ON u.user_id = t.user_id
JOIN Book_Copies bc ON bc.copy_id = t.copy_id
JOIN Books b ON b.book_id = bc.book_id
WHERE t.returned_on IS NULL AND t.due_on < CURDATE()
ORDER BY days_overdue DESC;

-- 3. Users who have borrowed more than one book (GROUP BY + HAVING)
SELECT u.user_name, COUNT(t.transaction_id) AS total_transactions
FROM Users u
JOIN Transactions t ON t.user_id = u.user_id
GROUP BY u.user_id, u.user_name
HAVING COUNT(t.transaction_id) > 1
ORDER BY total_transactions DESC;

-- 4. Books that have never been borrowed (subquery)
SELECT title
FROM Books
WHERE book_id NOT IN (
    SELECT bc.book_id
    FROM Book_Copies bc
    JOIN Transactions t ON t.copy_id = bc.copy_id
);

-- 5. Number of transactions in each category
SELECT c.category_name, COUNT(t.transaction_id) AS total_transactions
FROM Categories c
JOIN Books b ON b.category_id = c.category_id
JOIN Book_Copies bc ON bc.book_id = b.book_id
LEFT JOIN Transactions t ON t.copy_id = bc.copy_id
GROUP BY c.category_id, c.category_name
ORDER BY total_transactions DESC;

-- 6. Total fines and number of late returns
SELECT SUM(fine_amount) AS total_fines,
       COUNT(*) AS late_returns
FROM Transactions
WHERE returned_on IS NOT NULL AND fine_amount > 0;

-- 7. Transactions with a fine higher than the average fine (subquery)
SELECT u.user_name, t.fine_amount
FROM Transactions t
JOIN Users u ON u.user_id = t.user_id
WHERE t.fine_amount > (SELECT AVG(fine_amount) FROM Transactions WHERE fine_amount > 0);

-- 8. Summary of every user: total transactions, books currently borrowed, total fine
SELECT u.user_name, u.user_status,
       COUNT(t.transaction_id) AS total_transactions,
       COUNT(t.transaction_id) - COUNT(t.returned_on) AS currently_borrowed,
       IFNULL(SUM(t.fine_amount), 0) AS total_fines
FROM Users u
LEFT JOIN Transactions t ON t.user_id = u.user_id
GROUP BY u.user_id, u.user_name, u.user_status
ORDER BY total_transactions DESC, u.user_name;
