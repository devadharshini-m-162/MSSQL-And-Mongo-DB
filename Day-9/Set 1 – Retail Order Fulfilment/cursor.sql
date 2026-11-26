CREATE OR ALTER PROCEDURE dbo.usp_CreatePendingOrderFollowUpsCursor
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @OrderID INT;

    DECLARE pending_orders CURSOR LOCAL FAST_FORWARD FOR
        SELECT OrderID
        FROM dbo.Orders
        WHERE Status = 'Pending'
          AND OrderDate < DATEADD(DAY, -3, CAST(GETDATE() AS DATE));

    OPEN pending_orders;
    FETCH NEXT FROM pending_orders INTO @OrderID;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        IF NOT EXISTS (SELECT 1 FROM dbo.OrderFollowUps WHERE OrderID = @OrderID)
        BEGIN
            INSERT INTO dbo.OrderFollowUps (OrderID, FollowUpDate, FollowUpNote)
            VALUES (@OrderID, GETDATE(), 'Pending order follow-up');
        END;

        FETCH NEXT FROM pending_orders INTO @OrderID;
    END;

    CLOSE pending_orders;
    DEALLOCATE pending_orders;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CreatePendingOrderFollowUpsSetBased
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.OrderFollowUps (OrderID, FollowUpDate, FollowUpNote)
    SELECT o.OrderID, GETDATE(), 'Pending order follow-up'
    FROM dbo.Orders AS o
    WHERE o.Status = 'Pending'
      AND o.OrderDate < DATEADD(DAY, -3, CAST(GETDATE() AS DATE))
      AND NOT EXISTS
      (
          SELECT 1
          FROM dbo.OrderFollowUps AS f
          WHERE f.OrderID = o.OrderID
      );
END;
GO
