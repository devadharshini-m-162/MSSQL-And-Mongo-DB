CREATE OR ALTER TRIGGER dbo.trg_account_transaction_audit
ON dbo.account_transaction
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.account_transaction_audit
    (
        TransactionID,
        AccountID,
        OperationType,
        OldAmount,
        NewAmount,
        ChangedBy,
        ChangedAt
    )
    SELECT
        COALESCE(i.TransactionID, d.TransactionID),
        COALESCE(i.AccountID, d.AccountID),
        CASE
            WHEN i.TransactionID IS NOT NULL AND d.TransactionID IS NULL THEN 'INSERT'
            WHEN i.TransactionID IS NOT NULL AND d.TransactionID IS NOT NULL THEN 'UPDATE'
            ELSE 'DELETE'
        END,
        d.Amount,
        i.Amount,
        ORIGINAL_LOGIN(),
        SYSDATETIME()
    FROM inserted AS i
    FULL OUTER JOIN deleted AS d ON d.TransactionID = i.TransactionID;
END;
GO

CREATE OR ALTER VIEW dbo.vw_savings_accounts
AS
SELECT
    AccountID,
    AccountNumber,
    AccountHolderName,
    Balance,
    AccountType,
    Status
FROM dbo.accounts
WHERE AccountType = 'Savings';
GO

CREATE OR ALTER TRIGGER dbo.trg_vw_savings_accounts_no_negative_balance
ON dbo.vw_savings_accounts
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM inserted
        WHERE Balance < 0
    )
        THROW 53001, 'Savings account balance cannot be negative.', 1;

    UPDATE a
    SET
        a.AccountHolderName = i.AccountHolderName,
        a.Balance = i.Balance,
        a.Status = i.Status
    FROM dbo.accounts AS a
    JOIN inserted AS i ON i.AccountID = a.AccountID;
END;
GO
