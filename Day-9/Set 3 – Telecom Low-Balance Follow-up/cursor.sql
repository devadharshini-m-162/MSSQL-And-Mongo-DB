CREATE OR ALTER PROCEDURE dbo.usp_CreateLowBalanceNotificationsCursor
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @SubscriberID INT;

    DECLARE low_balance_subscribers CURSOR LOCAL FAST_FORWARD FOR
        SELECT SubscriberID
        FROM dbo.Subscribers
        WHERE ConnectionType = 'Prepaid'
          AND Status = 'Active'
          AND Balance < 50;

    OPEN low_balance_subscribers;
    FETCH NEXT FROM low_balance_subscribers INTO @SubscriberID;

    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT INTO dbo.NotificationLog
        (
            SubscriberID,
            NotificationType,
            MessageText,
            IsRead,
            CreatedAt
        )
        VALUES
        (
            @SubscriberID,
            'Low Balance',
            'Your prepaid balance is below 50. Please recharge.',
            0,
            GETDATE()
        );

        FETCH NEXT FROM low_balance_subscribers INTO @SubscriberID;
    END;

    CLOSE low_balance_subscribers;
    DEALLOCATE low_balance_subscribers;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_CreateLowBalanceNotificationsSetBased
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.NotificationLog
    (
        SubscriberID,
        NotificationType,
        MessageText,
        IsRead,
        CreatedAt
    )
    SELECT
        SubscriberID,
        'Low Balance',
        'Your prepaid balance is below 50. Please recharge.',
        0,
        GETDATE()
    FROM dbo.Subscribers
    WHERE ConnectionType = 'Prepaid'
      AND Status = 'Active'
      AND Balance < 50;
END;
GO
