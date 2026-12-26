USE bank_core;

DROP PROCEDURE IF EXISTS sp_transfer_funds;
DELIMITER //

-- TASK 1: Funds-transfer script & TASK 2: Includes deliberate failure flag 
CREATE PROCEDURE sp_transfer_funds(
    IN p_from_acc INT,
    IN p_to_acc INT,
    IN p_amount DECIMAL(15,2),
    IN p_simulate_failure BOOLEAN
)
BEGIN
    DECLARE v_from_balance DECIMAL(15,2);
    DECLARE v_from_status VARCHAR(20);
    DECLARE v_to_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT balance, status INTO v_from_balance, v_from_status
    FROM accounts WHERE account_id = p_from_acc FOR UPDATE;

    SELECT status INTO v_to_status
    FROM accounts WHERE account_id = p_to_acc FOR UPDATE;

    -- Validate account statuses
    IF v_from_status <> 'ACTIVE' OR v_to_status <> 'ACTIVE' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transfer aborted: One or both accounts are not ACTIVE.';
    END IF;

    IF v_from_balance < p_amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Transfer aborted: Insufficient funds.';
    END IF;

    UPDATE accounts SET balance = balance - p_amount WHERE account_id = p_from_acc;
    INSERT INTO transactions (account_id, txn_type, amount, balance_after, remarks)
    VALUES (p_from_acc, 'DEBIT', p_amount, v_from_balance - p_amount, CONCAT('Transfer to Acc ', p_to_acc));

    -- TASK 2: Deliberate failure after debit
    IF p_simulate_failure THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'System failure after debit! Rolling back transaction.';
    END IF;

    UPDATE accounts SET balance = balance + p_amount WHERE account_id = p_to_acc;
    INSERT INTO transactions (account_id, txn_type, amount, balance_after, remarks)
    SELECT p_to_acc, 'CREDIT', p_amount, balance, CONCAT('Transfer from Acc ', p_from_acc)
    FROM accounts WHERE account_id = p_to_acc;

    COMMIT;
END //

DELIMITER ;

-- TASK 1 Execution: Valid transfer of 5000.00 from Account 101 to 102
CALL sp_transfer_funds(101, 102, 5000.00, FALSE);
SELECT * FROM accounts WHERE account_id IN (101, 102);

-- TASK 2 Execution: Deliberate failure after debit of 10000.00 (Rolls back)
CALL sp_transfer_funds(101, 102, 10000.00, TRUE);
SELECT * FROM accounts WHERE account_id IN (101, 102);

-- TASK 3: Use SAVEPOINT and ROLLBACK TO SAVEPOINT 
START TRANSACTION;

UPDATE accounts SET balance = balance - 2000.00 WHERE account_id = 101;
INSERT INTO transactions (account_id, txn_type, amount, balance_after, remarks)
SELECT 101, 'DEBIT', 2000.00, balance, 'NEFT Transfer to 102' FROM accounts WHERE account_id = 101;

UPDATE accounts SET balance = balance + 2000.00 WHERE account_id = 102;
INSERT INTO transactions (account_id, txn_type, amount, balance_after, remarks)
SELECT 102, 'CREDIT', 2000.00, balance, 'NEFT Transfer from 101' FROM accounts WHERE account_id = 102;

SAVEPOINT after_transfer;

UPDATE accounts SET balance = balance - 50.00 WHERE account_id = 101;
INSERT INTO transactions (account_id, txn_type, amount, balance_after, remarks)
SELECT 101, 'FEE', 50.00, balance, 'Transfer Processing Fee' FROM accounts WHERE account_id = 101;

ROLLBACK TO SAVEPOINT after_transfer;
COMMIT;

SELECT * FROM accounts WHERE account_id IN (101, 102);
SELECT * FROM transactions WHERE account_id = 101 ORDER BY txn_id;
