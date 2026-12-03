USE library_management;

DROP PROCEDURE IF EXISTS sp_issue_book;
DROP PROCEDURE IF EXISTS sp_return_book;

DELIMITER $$

-- Issues a copy to a user for 14 days
-- Example: CALL sp_issue_book(3, 1);   -- user_id, copy_id
CREATE PROCEDURE sp_issue_book(IN p_user_id INT, IN p_copy_id INT)
BEGIN
    DECLARE v_status VARCHAR(20);
    DECLARE v_copy_status VARCHAR(20);
    DECLARE v_active_issues INT;

    SELECT user_status INTO v_status
    FROM Users
    WHERE user_id = p_user_id;

    IF v_status IS NULL OR v_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User does not exist or is not active';
    END IF;

    SELECT COUNT(*) INTO v_active_issues
    FROM Transactions
    WHERE user_id = p_user_id AND returned_on IS NULL;

    IF v_active_issues >= 5 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'User already has 5 books issued';
    END IF;

    SELECT copy_status INTO v_copy_status
    FROM Book_Copies
    WHERE copy_id = p_copy_id;

    IF v_copy_status IS NULL OR v_copy_status <> 'AVAILABLE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Copy does not exist or is not available';
    END IF;

    INSERT INTO Transactions (user_id, copy_id, issued_on, due_on)
    VALUES (p_user_id, p_copy_id, CURDATE(), CURDATE() + INTERVAL 14 DAY);

    SELECT LAST_INSERT_ID() AS transaction_id, CURDATE() AS issued_on,
           CURDATE() + INTERVAL 14 DAY AS due_on;
END$$

-- Returns a book (the trigger calculates the fine and frees the copy)
-- Example: CALL sp_return_book(3);   -- transaction_id
CREATE PROCEDURE sp_return_book(IN p_transaction_id INT)
BEGIN
    DECLARE v_returned_on DATE;
    DECLARE v_count INT;

    SELECT COUNT(*) INTO v_count FROM Transactions WHERE transaction_id = p_transaction_id;

    IF v_count = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transaction does not exist';
    END IF;

    SELECT returned_on INTO v_returned_on FROM Transactions WHERE transaction_id = p_transaction_id;

    IF v_returned_on IS NOT NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This book has already been returned';
    END IF;

    UPDATE Transactions SET returned_on = CURDATE() WHERE transaction_id = p_transaction_id;

    SELECT transaction_id, due_on, returned_on, fine_amount
    FROM Transactions
    WHERE transaction_id = p_transaction_id;
END$$

DELIMITER ;
