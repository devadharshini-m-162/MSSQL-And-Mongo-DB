CREATE OR ALTER TRIGGER dbo.trg_product_price_audit
ON dbo.product_price
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT UPDATE(Price)
        RETURN;

    INSERT INTO dbo.price_audit
    (
        ProductID,
        OldPrice,
        NewPrice,
        ChangedBy,
        ChangedAt
    )
    SELECT
        d.ProductID,
        d.Price,
        i.Price,
        ORIGINAL_LOGIN(),
        SYSDATETIME()
    FROM inserted AS i
    JOIN deleted AS d ON d.ProductID = i.ProductID
    WHERE i.Price <> d.Price;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_product_price_validate
ON dbo.product_price
INSTEAD OF UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.price_rejection_audit
    (
        ProductID,
        AttemptedPrice,
        CostPrice,
        AttemptedBy,
        AttemptedAt
    )
    SELECT
        i.ProductID,
        i.Price,
        i.CostPrice,
        ORIGINAL_LOGIN(),
        SYSDATETIME()
    FROM inserted AS i
    WHERE i.Price < i.CostPrice;

    UPDATE p
    SET
        p.Price = i.Price,
        p.CostPrice = i.CostPrice
    FROM dbo.product_price AS p
    JOIN inserted AS i ON i.ProductID = p.ProductID
    WHERE i.Price >= i.CostPrice;
END;
GO
