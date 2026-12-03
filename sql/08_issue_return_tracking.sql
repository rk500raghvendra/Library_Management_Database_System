USE library_management;

-- Plain SQL for issuing, returning and tracking books (run after files 01 to 06)

-- A. ISSUING

-- A1. Find a copy that can be issued for a book title
SELECT bc.copy_id, bc.accession_no, b.title
FROM Book_Copies bc
JOIN Books b ON b.book_id = bc.book_id
WHERE b.title = 'Malgudi Days' AND bc.copy_status = 'AVAILABLE';

-- A2. Check that the user is allowed to borrow
SELECT user_id, user_name, user_status
FROM Users
WHERE user_id = 6;

-- A3. Check how many books the user already has
SELECT COUNT(*) AS books_with_user
FROM Transactions
WHERE user_id = 6 AND returned_on IS NULL;

-- A4. Issue copy 7 to user 6 for 14 days (the trigger marks the copy ISSUED)
INSERT INTO Transactions (user_id, copy_id, issued_on, due_on)
VALUES (6, 7, CURDATE(), CURDATE() + INTERVAL 14 DAY);

SELECT copy_id, copy_status FROM Book_Copies WHERE copy_id = 7;

-- B. TRACKING

-- B1. Who has a particular book right now?
SELECT u.user_name, b.title, bc.accession_no, t.issued_on, t.due_on
FROM Transactions t
JOIN Users u ON u.user_id = t.user_id
JOIN Book_Copies bc ON bc.copy_id = t.copy_id
JOIN Books b ON b.book_id = bc.book_id
WHERE b.title = 'Malgudi Days' AND t.returned_on IS NULL;

-- B2. Books currently held by one user
SELECT b.title, bc.accession_no, t.due_on
FROM Transactions t
JOIN Book_Copies bc ON bc.copy_id = t.copy_id
JOIN Books b ON b.book_id = bc.book_id
WHERE t.user_id = 6 AND t.returned_on IS NULL;

-- B3. Status of every copy of every book
SELECT b.title, bc.accession_no, bc.copy_status
FROM Book_Copies bc
JOIN Books b ON b.book_id = bc.book_id
ORDER BY b.title, bc.accession_no;

-- B4. Books due in the next 3 days
SELECT u.user_name, u.phone, b.title, t.due_on
FROM Transactions t
JOIN Users u ON u.user_id = t.user_id
JOIN Book_Copies bc ON bc.copy_id = t.copy_id
JOIN Books b ON b.book_id = bc.book_id
WHERE t.returned_on IS NULL
  AND t.due_on BETWEEN CURDATE() AND CURDATE() + INTERVAL 3 DAY
ORDER BY t.due_on;

-- B5. Overdue books and the fine so far
SELECT u.user_name, b.title, t.due_on,
       DATEDIFF(CURDATE(), t.due_on) AS days_late,
       DATEDIFF(CURDATE(), t.due_on) * 5 AS fine_so_far
FROM Transactions t
JOIN Users u ON u.user_id = t.user_id
JOIN Book_Copies bc ON bc.copy_id = t.copy_id
JOIN Books b ON b.book_id = bc.book_id
WHERE t.returned_on IS NULL AND t.due_on < CURDATE()
ORDER BY days_late DESC;

-- B6. Full transaction history
SELECT t.transaction_id, b.title, t.issued_on, t.due_on, t.returned_on, t.fine_amount
FROM Transactions t
JOIN Book_Copies bc ON bc.copy_id = t.copy_id
JOIN Books b ON b.book_id = bc.book_id
WHERE t.user_id = 1
ORDER BY t.issued_on;

-- C. RETURNING

-- C1. Return the transaction issued in A4 (the trigger sets the fine and frees the copy)
SET @txn = (SELECT MAX(transaction_id) FROM Transactions);

UPDATE Transactions
SET returned_on = CURDATE()
WHERE transaction_id = @txn AND returned_on IS NULL;

-- C2. Check the result
SELECT transaction_id, returned_on, fine_amount FROM Transactions WHERE transaction_id = @txn;
SELECT copy_id, copy_status FROM Book_Copies WHERE copy_id = 7;
