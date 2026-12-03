IF OBJECT_ID(N'dbo.tblStudentMovements', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblStudentMovements
    (
        MovementId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblStudentMovements PRIMARY KEY,
        StudentSlno INT NOT NULL,
        MovementType VARCHAR(20) NOT NULL,
        FromClassId INT NOT NULL,
        ToClassId INT NULL,
        EffectiveDate DATE NOT NULL,
        CreatedBy INT NOT NULL,
        CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_tblStudentMovements_CreatedAt DEFAULT (DATEADD(MINUTE, 330, GETUTCDATE())),
        CONSTRAINT CK_tblStudentMovements_Type CHECK (MovementType IN ('Promotion', 'Transfer')),
        CONSTRAINT FK_tblStudentMovements_Student FOREIGN KEY (StudentSlno) REFERENCES dbo.tblStudents(slno)
    );

    CREATE INDEX IX_tblStudentMovements_StudentSlno ON dbo.tblStudentMovements(StudentSlno, EffectiveDate DESC);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Students_BatchMove
    @StudentSlnos NVARCHAR(MAX),
    @FromClassId INT,
    @ToClassId INT = NULL,
    @IsTransfer BIT,
    @EffectiveDate DATE,
    @ActorSerial INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @ActorSerial <= 0
        THROW 51210, 'The signed-in user is not valid.', 1;

    IF @FromClassId <= 0 OR NOT EXISTS (SELECT 1 FROM dbo.tblclasses WHERE slno = @FromClassId AND deludt IS NULL)
        THROW 51211, 'The current class is unavailable.', 1;

    IF @EffectiveDate > CAST(DATEADD(MINUTE, 330, GETUTCDATE()) AS DATE)
        THROW 51212, 'Effective date cannot be in the future.', 1;

    IF @IsTransfer = 0 AND (@ToClassId IS NULL OR @ToClassId = @FromClassId OR NOT EXISTS
        (SELECT 1 FROM dbo.tblclasses WHERE slno = @ToClassId AND deludt IS NULL))
        THROW 51213, 'Choose a valid next class.', 1;

    DECLARE @Students TABLE (slno INT NOT NULL PRIMARY KEY);
    INSERT @Students (slno)
    SELECT DISTINCT TRY_CONVERT(INT, TRIM(value))
    FROM STRING_SPLIT(@StudentSlnos, ',')
    WHERE TRY_CONVERT(INT, TRIM(value)) IS NOT NULL AND TRY_CONVERT(INT, TRIM(value)) > 0;

    IF NOT EXISTS (SELECT 1 FROM @Students)
        THROW 51214, 'Select at least one student.', 1;

    BEGIN TRANSACTION;

    IF EXISTS
    (
        SELECT 1
        FROM @Students AS selected
        LEFT JOIN dbo.tblStudents AS student WITH (UPDLOCK, HOLDLOCK)
            ON student.slno = selected.slno
           AND student.deludt IS NULL
           AND student.[Status] = 1
           AND student.CurrentClassId = @FromClassId
        WHERE student.slno IS NULL
    )
        THROW 51215, 'One or more selected students are no longer active in the selected class. Refresh and try again.', 1;

    INSERT dbo.tblStudentMovements
        (StudentSlno, MovementType, FromClassId, ToClassId, EffectiveDate, CreatedBy)
    SELECT selected.slno,
           CASE WHEN @IsTransfer = 1 THEN 'Transfer' ELSE 'Promotion' END,
           @FromClassId,
           CASE WHEN @IsTransfer = 1 THEN NULL ELSE @ToClassId END,
           @EffectiveDate,
           @ActorSerial
    FROM @Students AS selected;

    UPDATE student
    SET CurrentClassId = CASE WHEN @IsTransfer = 1 THEN student.CurrentClassId ELSE @ToClassId END,
        [Status] = CASE WHEN @IsTransfer = 1 THEN 4 ELSE 1 END,
        lmodifyby = @ActorSerial,
        lmodifydt = DATEADD(MINUTE, 330, GETUTCDATE()),
        logno = ISNULL(logno, 0) + 1
    FROM dbo.tblStudents AS student
    INNER JOIN @Students AS selected ON selected.slno = student.slno;

    DECLARE @RowsAffected INT = @@ROWCOUNT;
    COMMIT TRANSACTION;

    SELECT @RowsAffected AS RowsAffected;
END;
