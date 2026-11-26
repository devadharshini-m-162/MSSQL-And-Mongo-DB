CREATE OR ALTER VIEW dbo.vw_prepaid_subscribers
AS
SELECT
    SubscriberID,
    MobileNumber,
    SubscriberName,
    Balance,
    PlanID,
    ValidUntil,
    Status
FROM dbo.Subscribers
WHERE ConnectionType = 'Prepaid';
GO

CREATE OR ALTER VIEW dbo.vw_recharge_summary
AS
SELECT
    s.SubscriberID,
    s.MobileNumber,
    s.SubscriberName,
    COUNT(r.RechargeID) AS RechargeCount,
    COALESCE(SUM(r.Amount), 0) AS TotalRechargeAmount,
    MAX(r.RechargeDate) AS LastRechargeDate
FROM dbo.Subscribers AS s
LEFT JOIN dbo.RechargeHistory AS r ON r.SubscriberID = s.SubscriberID
WHERE s.ConnectionType = 'Prepaid'
GROUP BY s.SubscriberID, s.MobileNumber, s.SubscriberName;
GO
