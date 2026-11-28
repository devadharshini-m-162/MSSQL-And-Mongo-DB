SELECT WardID, WardName, OccupiedBeds, Capacity
FROM dbo.wards
WHERE WardID IN (11, 12);

BEGIN TRY
    INSERT INTO dbo.admissions
    (
        AdmissionID,
        PatientID,
        WardID,
        AdmissionDate,
        Status
    )
    VALUES
    (9001, 501, 11, SYSDATETIME(), 'Admitted'),
    (9002, 502, 11, SYSDATETIME(), 'Admitted'),
    (9003, 503, 12, SYSDATETIME(), 'Admitted');
END TRY
BEGIN CATCH
    SELECT
        ERROR_NUMBER() AS ErrorNumber,
        ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

SELECT WardID, WardName, OccupiedBeds, Capacity
FROM dbo.wards
WHERE WardID IN (11, 12);

SELECT AdmissionID, PatientID, WardID, OperationType, OldStatus, NewStatus, ChangedAt
FROM dbo.admission_audit
WHERE AdmissionID IN (9001, 9002, 9003)
ORDER BY ChangedAt DESC;
