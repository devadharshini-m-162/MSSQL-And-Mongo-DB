CREATE OR ALTER VIEW dbo.vw_order_summary
AS
SELECT
    o.OrderID,
    o.OrderDate,
    o.Status,
    c.CustomerID,
    c.CustomerName,
    ol.ProductID,
    p.ProductName,
    ol.Quantity,
    ol.UnitPrice,
    ol.Quantity * ol.UnitPrice AS LineTotal
FROM dbo.Orders AS o
JOIN dbo.Customers AS c ON c.CustomerID = o.CustomerID
JOIN dbo.OrderLines AS ol ON ol.OrderID = o.OrderID
JOIN dbo.Products AS p ON p.ProductID = ol.ProductID;
GO

CREATE OR ALTER VIEW dbo.vw_low_stock
AS
SELECT
    ProductID,
    ProductName,
    UnitsInStock,
    ReorderLevel
FROM dbo.Products
WHERE UnitsInStock <= ReorderLevel
WITH CHECK OPTION;
GO

UPDATE dbo.vw_low_stock
SET UnitsInStock = UnitsInStock + 1
WHERE ProductID = 101;
GO
