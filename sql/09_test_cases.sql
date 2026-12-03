USE library_management;

-- Run after files 01 to 06. These tests change the data, so run from file 01 again to repeat them.
-- Available copies at the start: 1, 7, 13, 14, 15 (copy 3 is damaged).

SELECT * FROM vw_book_inventory;
SELECT * FROM vw_issued_books ORDER BY due_on;
SELECT * FROM vw_overdue_books ORDER BY days_overdue DESC;

-- TEST 1: Issue copy 1 to user 3 (copy becomes ISSUED)
CALL sp_issue_book(3, 1);
SELECT copy_id, copy_status FROM Book_Copies WHERE copy_id = 1;
SELECT * FROM vw_issued_books WHERE user_id = 3;

-- TEST 2: Return it (fine 0, copy becomes AVAILABLE)
SET @new_txn = (SELECT MAX(transaction_id) FROM Transactions);
CALL sp_return_book(@new_txn);
SELECT copy_id, copy_status FROM Book_Copies WHERE copy_id = 1;

-- TEST 3: Return an overdue book (due 14 days ago, so fine = 14 x 5 = 70)
CALL sp_return_book(3);
SELECT transaction_id, due_on, returned_on, fine_amount FROM Transactions WHERE transaction_id = 3;

-- TEST 4: No copy should be ISSUED without an open transaction (0 rows)
SELECT bc.copy_id, bc.accession_no
FROM Book_Copies bc
LEFT JOIN Transactions t ON t.copy_id = bc.copy_id AND t.returned_on IS NULL
WHERE bc.copy_status = 'ISSUED' AND t.transaction_id IS NULL;

-- Error tests: remove the -- and run one at a time

-- TEST 5: Suspended user
-- CALL sp_issue_book(9, 7);       -- User does not exist or is not active

-- TEST 6: Copy already issued
-- CALL sp_issue_book(1, 6);       -- Copy does not exist or is not available

-- TEST 7: Damaged copy
-- CALL sp_issue_book(1, 3);       -- Copy does not exist or is not available

-- TEST 8: Returning twice
-- CALL sp_return_book(3);         -- This book has already been returned

-- TEST 9: Limit of 5 books (user 5 has none). Issue five copies, then try a sixth.
-- CALL sp_issue_book(5, 1);
-- CALL sp_issue_book(5, 4);
-- CALL sp_issue_book(5, 7);
-- CALL sp_issue_book(5, 13);
-- CALL sp_issue_book(5, 14);
-- CALL sp_issue_book(5, 15);      -- User already has 5 books issued
