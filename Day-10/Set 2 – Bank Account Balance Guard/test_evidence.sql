SELECT AccountID, AccountNumber, Balance
FROM dbo.vw_savings_accounts
WHERE AccountID IN (201, 202, 203, 204, 205);

BEGIN TRY
    UPDATE dbo.vw_savings_accounts
    SET Balance = CASE AccountID
        WHEN 201 THEN 1500.00
        WHEN 202 THEN 2400.00
        WHEN 203 THEN -100.00
        WHEN 204 THEN 3200.00
        WHEN 205 THEN 4100.00
    END
    WHERE AccountID IN (201, 202, 203, 204, 205);
END TRY
BEGIN CATCH
    SELECT
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

SELECT AccountID, AccountNumber, Balance
FROM dbo.vw_savings_accounts
WHERE AccountID IN (201, 202, 203, 204, 205);

INSERT INTO dbo.account_transaction
(
    AccountID,
    TransactionType,
    Amount,
    TransactionDate
)
VALUES
(201, 'Deposit', 500.00, SYSDATETIME());

SELECT TransactionID, AccountID, OperationType, OldAmount, NewAmount, ChangedBy, ChangedAt
FROM dbo.account_transaction_audit
WHERE AccountID = 201
ORDER BY ChangedAt DESC;
