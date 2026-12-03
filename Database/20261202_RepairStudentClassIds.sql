/*
   One-time repair for students created before the Class dropdown started
   submitting the actual tblclasses.slno value.
*/
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @FirstClassId INT =
(
    SELECT TOP (1) slno
    FROM dbo.tblclasses
    WHERE deludt IS NULL
      AND LTRIM(RTRIM(ClassName)) IN ('1 Class', 'Class 1', '1st Class')
    ORDER BY slno
);

IF @FirstClassId IS NULL
    THROW 51230, 'Active "1 Class" record was not found in tblclasses. No student records were changed.', 1;

/* Only repairs orphaned legacy value 1; it never overwrites a valid class ID. */
UPDATE dbo.tblStudents
SET CurrentClassId = @FirstClassId,
    lmodifydt = DATEADD(MINUTE, 330, GETUTCDATE())
WHERE CurrentClassId = 1
  AND deludt IS NULL
  AND NOT EXISTS (SELECT 1 FROM dbo.tblclasses WHERE slno = 1 AND deludt IS NULL);

DECLARE @RowsAffected INT = @@ROWCOUNT;
COMMIT TRANSACTION;

SELECT @RowsAffected AS RepairedStudents, @FirstClassId AS FirstClassId;
