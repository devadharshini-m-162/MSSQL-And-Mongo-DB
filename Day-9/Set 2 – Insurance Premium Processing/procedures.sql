CREATE OR ALTER FUNCTION dbo.fn_PremiumWithNoClaimDiscount
(
    @PolicyID INT,
    @BasePremium DECIMAL(12, 2)
)
RETURNS DECIMAL(12, 2)
AS
BEGIN
    DECLARE @DiscountRate DECIMAL(5, 4) = 0;

    IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.Claims
        WHERE PolicyID = @PolicyID
          AND ClaimDate >= DATEADD(YEAR, -1, CAST(GETDATE() AS DATE))
    )
        SET @DiscountRate = 0.10;

    RETURN @BasePremium * (1 - @DiscountRate);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_AgentRenewalQuotes
(
    @AgentID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT
        p.PolicyID,
        p.PolicyNumber,
        c.CustomerName,
        p.EndDate AS RenewalDueDate,
        p.PremiumAmount AS CurrentPremium,
        dbo.fn_PremiumWithNoClaimDiscount(p.PolicyID, p.PremiumAmount) AS RenewalQuote
    FROM dbo.Policies AS p
    JOIN dbo.Customers AS c ON c.CustomerID = p.CustomerID
    WHERE p.AgentID = @AgentID
      AND p.Status = 'Active'
      AND p.EndDate < DATEADD(DAY, 31, CAST(GETDATE() AS DATE))
);
GO

CREATE OR ALTER PROCEDURE dbo.usp_RenewPolicy
    @PolicyID INT,
    @RenewalMonths INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @RenewalMonths <= 0
            THROW 51001, 'Renewal months must be greater than zero.', 1;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.Policies
            WHERE PolicyID = @PolicyID
              AND Status = 'Active'
        )
            THROW 51002, 'Policy is not active.', 1;

        IF EXISTS
        (
            SELECT 1
            FROM dbo.Claims
            WHERE PolicyID = @PolicyID
              AND Status = 'Pending'
        )
            THROW 51003, 'Policy has a pending claim.', 1;

        DECLARE @CurrentPremium DECIMAL(12, 2);
        DECLARE @NewPremium DECIMAL(12, 2);

        SELECT @CurrentPremium = PremiumAmount
        FROM dbo.Policies
        WHERE PolicyID = @PolicyID;

        SET @NewPremium = dbo.fn_PremiumWithNoClaimDiscount(@PolicyID, @CurrentPremium);

        UPDATE dbo.Policies
        SET EndDate = DATEADD(MONTH, @RenewalMonths, EndDate),
            PremiumAmount = @NewPremium,
            Status = 'Active'
        WHERE PolicyID = @PolicyID;

        INSERT INTO dbo.PolicyRenewalAudit
        (
            PolicyID,
            RenewalDate,
            PreviousPremium,
            NewPremium,
            RenewalMonths
        )
        VALUES
        (
            @PolicyID,
            GETDATE(),
            @CurrentPremium,
            @NewPremium,
            @RenewalMonths
        );

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        THROW;
    END CATCH
END;
GO
