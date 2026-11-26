CREATE OR ALTER PROCEDURE dbo.usp_Recharge
    @SubscriberID INT,
    @PlanID INT,
    @Amount DECIMAL(10, 2),
    @NewBalance DECIMAL(10, 2) OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        IF @Amount <= 0
            THROW 52001, 'Recharge amount must be greater than zero.', 1;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.Subscribers
            WHERE SubscriberID = @SubscriberID
              AND ConnectionType = 'Prepaid'
              AND Status = 'Active'
        )
            THROW 52002, 'Subscriber is not an active prepaid subscriber.', 1;

        IF NOT EXISTS
        (
            SELECT 1
            FROM dbo.Plans
            WHERE PlanID = @PlanID
              AND IsActive = 1
              AND PlanType = 'Prepaid'
        )
            THROW 52003, 'Plan is not an active prepaid plan.', 1;

        UPDATE dbo.Subscribers
        SET Balance = Balance + @Amount,
            PlanID = @PlanID,
            ValidUntil = DATEADD(DAY, p.ValidityDays, ValidUntil)
        FROM dbo.Subscribers AS s
        JOIN dbo.Plans AS p ON p.PlanID = @PlanID
        WHERE s.SubscriberID = @SubscriberID;

        SELECT @NewBalance = Balance
        FROM dbo.Subscribers
        WHERE SubscriberID = @SubscriberID;

        INSERT INTO dbo.RechargeHistory
        (
            SubscriberID,
            PlanID,
            Amount,
            RechargeDate,
            BalanceAfterRecharge
        )
        VALUES
        (
            @SubscriberID,
            @PlanID,
            @Amount,
            GETDATE(),
            @NewBalance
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

CREATE OR ALTER FUNCTION dbo.fn_ValidityDaysLeft
(
    @SubscriberID INT
)
RETURNS INT
AS
BEGIN
    DECLARE @DaysLeft INT;

    SELECT @DaysLeft = DATEDIFF(DAY, CAST(GETDATE() AS DATE), ValidUntil)
    FROM dbo.Subscribers
    WHERE SubscriberID = @SubscriberID;

    RETURN COALESCE(@DaysLeft, 0);
END;
GO

CREATE OR ALTER FUNCTION dbo.fn_LastFiveRecharges
(
    @SubscriberID INT
)
RETURNS TABLE
AS
RETURN
(
    SELECT TOP (5)
        RechargeID,
        PlanID,
        Amount,
        RechargeDate,
        BalanceAfterRecharge
    FROM dbo.RechargeHistory
    WHERE SubscriberID = @SubscriberID
    ORDER BY RechargeDate DESC
);
GO
