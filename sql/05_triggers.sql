USE library_management;

DROP TRIGGER IF EXISTS trg_after_transaction_insert;
DROP TRIGGER IF EXISTS trg_before_book_return;

DELIMITER $$

-- New transaction: mark the copy as ISSUED
CREATE TRIGGER trg_after_transaction_insert
AFTER INSERT ON Transactions
FOR EACH ROW
BEGIN
    UPDATE Book_Copies
    SET copy_status = 'ISSUED'
    WHERE copy_id = NEW.copy_id;
END$$

-- Book returned: calculate the fine (Rs. 5 per late day) and mark the copy AVAILABLE
CREATE TRIGGER trg_before_book_return
BEFORE UPDATE ON Transactions
FOR EACH ROW
BEGIN
    IF OLD.returned_on IS NULL AND NEW.returned_on IS NOT NULL THEN
        IF NEW.returned_on > NEW.due_on THEN
            SET NEW.fine_amount = DATEDIFF(NEW.returned_on, NEW.due_on) * 5;
        END IF;

        UPDATE Book_Copies
        SET copy_status = 'AVAILABLE'
        WHERE copy_id = NEW.copy_id;
    END IF;
END$$

DELIMITER ;
