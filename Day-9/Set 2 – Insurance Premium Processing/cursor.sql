CREATE OR ALTER PROCEDURE dbo.usp_LapseOverduePoliciesCursor
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @PolicyID INT;

    DECLARE overdue_policies CURSOR LOCAL FAST_FORWARD FOR
        SELECT PolicyID
        FROM dbo.Policies
        WHERE Status = 'Active'
          AND PremiumDueDate < CAST(GETDATE() AS DATE)
          AND PremiumPaid = 0;

    OPEN overdue_policies;
    FETCH NEXT FROM overdue_policies INTO @PolicyID;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        UPDATE dbo.Policies
        SET Status = 'Lapsed'
        WHERE PolicyID = @PolicyID;

        INSERT INTO dbo.PolicyStatusAudit (PolicyID, OldStatus, NewStatus, ChangedOn)
        VALUES (@PolicyID, 'Active', 'Lapsed', GETDATE());

        FETCH NEXT FROM overdue_policies INTO @PolicyID;
    END;

    CLOSE overdue_policies;
    DEALLOCATE overdue_policies;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LapseOverduePoliciesSetBased
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @LapsedPolicies TABLE (PolicyID INT NOT NULL);

    UPDATE dbo.Policies
    SET Status = 'Lapsed'
    OUTPUT inserted.PolicyID INTO @LapsedPolicies (PolicyID)
    WHERE Status = 'Active'
      AND PremiumDueDate < CAST(GETDATE() AS DATE)
      AND PremiumPaid = 0;

    INSERT INTO dbo.PolicyStatusAudit (PolicyID, OldStatus, NewStatus, ChangedOn)
    SELECT PolicyID, 'Active', 'Lapsed', GETDATE()
    FROM @LapsedPolicies;
END;
GO
