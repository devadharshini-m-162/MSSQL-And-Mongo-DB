CREATE OR ALTER TRIGGER dbo.trg_admissions_check_ward_capacity
ON dbo.admissions
INSTEAD OF INSERT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS
    (
        SELECT 1
        FROM
        (
            SELECT WardID, COUNT(*) AS NewAdmissions
            FROM inserted
            GROUP BY WardID
        ) AS r
        JOIN dbo.wards AS w ON w.WardID = r.WardID
        WHERE w.OccupiedBeds + r.NewAdmissions > w.Capacity
    )
        THROW 54001, 'Admission blocked because ward capacity would be exceeded.', 1;

    INSERT INTO dbo.admissions
    (
        AdmissionID,
        PatientID,
        WardID,
        AdmissionDate,
        Status
    )
    SELECT
        AdmissionID,
        PatientID,
        WardID,
        AdmissionDate,
        Status
    FROM inserted;

    UPDATE w
    SET OccupiedBeds = w.OccupiedBeds + r.NewAdmissions
    FROM dbo.wards AS w
    JOIN
    (
        SELECT WardID, COUNT(*) AS NewAdmissions
        FROM inserted
        GROUP BY WardID
    ) AS r ON r.WardID = w.WardID;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_admissions_audit
ON dbo.admissions
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.admission_audit
    (
        AdmissionID,
        PatientID,
        WardID,
        OperationType,
        OldStatus,
        NewStatus,
        ChangedBy,
        ChangedAt
    )
    SELECT
        COALESCE(i.AdmissionID, d.AdmissionID),
        COALESCE(i.PatientID, d.PatientID),
        COALESCE(i.WardID, d.WardID),
        CASE
            WHEN i.AdmissionID IS NOT NULL AND d.AdmissionID IS NULL THEN 'INSERT'
            WHEN i.AdmissionID IS NOT NULL AND d.AdmissionID IS NOT NULL THEN 'UPDATE'
            ELSE 'DELETE'
        END,
        d.Status,
        i.Status,
        ORIGINAL_LOGIN(),
        SYSDATETIME()
    FROM inserted AS i
    FULL OUTER JOIN deleted AS d ON d.AdmissionID = i.AdmissionID;
END;
GO
