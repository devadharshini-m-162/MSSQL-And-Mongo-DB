CREATE OR ALTER VIEW dbo.vw_policy_due
AS
SELECT
    p.PolicyID,
    p.PolicyNumber,
    p.EndDate AS RenewalDueDate,
    p.Status,
    p.PremiumAmount,
    c.CustomerID,
    c.CustomerName,
    c.Email,
    c.Phone,
    a.AgentID,
    a.AgentName
FROM dbo.Policies AS p
JOIN dbo.Customers AS c ON c.CustomerID = p.CustomerID
JOIN dbo.Agents AS a ON a.AgentID = p.AgentID
WHERE p.Status = 'Active'
  AND p.EndDate >= CAST(GETDATE() AS DATE)
  AND p.EndDate < DATEADD(DAY, 31, CAST(GETDATE() AS DATE));
GO
