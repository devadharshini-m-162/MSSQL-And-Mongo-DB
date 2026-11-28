UPDATE dbo.product_price
SET Price = 125.00
WHERE ProductID = 101;

SELECT ProductID, OldPrice, NewPrice, ChangedBy, ChangedAt
FROM dbo.price_audit
WHERE ProductID = 101
ORDER BY ChangedAt DESC;

UPDATE dbo.product_price
SET Price = 60.00
WHERE ProductID = 101;

SELECT ProductID, AttemptedPrice, CostPrice, AttemptedBy, AttemptedAt
FROM dbo.price_rejection_audit
WHERE ProductID = 101
ORDER BY AttemptedAt DESC;

UPDATE dbo.product_price
SET Price = CASE ProductID
    WHEN 102 THEN 150.00
    WHEN 103 THEN 180.00
END
WHERE ProductID IN (102, 103);

SELECT ProductID, OldPrice, NewPrice, ChangedBy, ChangedAt
FROM dbo.price_audit
WHERE ProductID IN (102, 103)
ORDER BY ChangedAt DESC, ProductID;

UPDATE dbo.product_price
SET Price = CASE ProductID
    WHEN 102 THEN 10.00
    WHEN 103 THEN 20.00
END
WHERE ProductID IN (102, 103);

SELECT ProductID, AttemptedPrice, CostPrice, AttemptedBy, AttemptedAt
FROM dbo.price_rejection_audit
WHERE ProductID IN (102, 103)
ORDER BY AttemptedAt DESC, ProductID;
