CREATE TYPE dbo.OrderLineInput AS TABLE
(
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(10, 2) NOT NULL CHECK (UnitPrice >= 0)
);
GO

CREATE OR ALTER PROCEDURE dbo.usp_PlaceOrder
    @CustomerID INT,
    @Lines dbo.OrderLineInput READONLY,
    @OrderNumber INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.Customers WHERE CustomerID = @CustomerID)
            THROW 50001, 'Customer does not exist.', 1;

        IF NOT EXISTS (SELECT 1 FROM @Lines)
            THROW 50002, 'At least one order line is required.', 1;

        IF EXISTS
        (
            SELECT 1
            FROM @Lines AS l
            LEFT JOIN dbo.Products AS p ON p.ProductID = l.ProductID
            WHERE p.ProductID IS NULL OR p.UnitsInStock < l.Quantity
        )
            THROW 50003, 'One or more products have insufficient stock.', 1;

        INSERT INTO dbo.Orders (CustomerID, OrderDate, Status)
        VALUES (@CustomerID, CAST(GETDATE() AS DATE), 'Pending');

        SET @OrderNumber = CONVERT(INT, SCOPE_IDENTITY());

        INSERT INTO dbo.OrderLines (OrderID, ProductID, Quantity, UnitPrice)
        SELECT @OrderNumber, ProductID, Quantity, UnitPrice
        FROM @Lines;

        UPDATE p
        SET p.UnitsInStock = p.UnitsInStock - l.Quantity
        FROM dbo.Products AS p
        JOIN @Lines AS l ON l.ProductID = p.ProductID;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_OrderTotalWithTax
(
    @OrderID INT,
    @TaxRate DECIMAL(5, 4)
)
RETURNS DECIMAL(12, 2)
AS
BEGIN
    DECLARE @Total DECIMAL(12, 2);

    SELECT @Total = COALESCE(SUM(Quantity * UnitPrice), 0) * (1 + @TaxRate)
    FROM dbo.OrderLines
    WHERE OrderID = @OrderID;

    RETURN @Total;
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_CustomerOrders
(
    @CustomerID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        o.OrderID,
        o.OrderDate,
        o.Status,
        SUM(ol.Quantity * ol.UnitPrice) AS OrderTotal
    FROM dbo.Orders AS o
    JOIN dbo.OrderLines AS ol ON ol.OrderID = o.OrderID
    WHERE o.CustomerID = @CustomerID
    GROUP BY o.OrderID, o.OrderDate, o.Status
);
GO
