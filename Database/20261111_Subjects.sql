

IF OBJECT_ID(N'dbo.tblSubjects', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblSubjects
    (
        SubjectId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblSubjects PRIMARY KEY CLUSTERED,
        SubjectName NVARCHAR(100) NOT NULL CONSTRAINT UQ_tblSubjects_SubjectName UNIQUE,
        createby INT NULL,
        createdt DATETIME NULL,
        lmodifyby INT NULL,
        lmodifydt DATETIME NULL,
        deluid INT NULL,
        deludt DATETIME NULL
    );
END;
GO

IF COL_LENGTH(N'dbo.tblSubjects', N'createby') IS NULL
    ALTER TABLE dbo.tblSubjects ADD createby INT NULL;
IF COL_LENGTH(N'dbo.tblSubjects', N'createdt') IS NULL
    ALTER TABLE dbo.tblSubjects ADD createdt DATETIME NULL;
IF COL_LENGTH(N'dbo.tblSubjects', N'lmodifyby') IS NULL
    ALTER TABLE dbo.tblSubjects ADD lmodifyby INT NULL;
IF COL_LENGTH(N'dbo.tblSubjects', N'lmodifydt') IS NULL
    ALTER TABLE dbo.tblSubjects ADD lmodifydt DATETIME NULL;
IF COL_LENGTH(N'dbo.tblSubjects', N'deluid') IS NULL
    ALTER TABLE dbo.tblSubjects ADD deluid INT NULL;
IF COL_LENGTH(N'dbo.tblSubjects', N'deludt') IS NULL
    ALTER TABLE dbo.tblSubjects ADD deludt DATETIME NULL;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Subjects_List
AS
BEGIN
    SET NOCOUNT ON;

    SELECT SubjectName
    FROM dbo.tblSubjects
    WHERE deludt IS NULL
    ORDER BY SubjectName;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Subjects_Create
    @name NVARCHAR(100),
    @actorId NVARCHAR(450) = NULL,
    @actorSlno INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @slno INT = @actorSlno;
    IF @slno IS NULL AND @actorId IS NOT NULL
    BEGIN
        SELECT @slno = u.slno FROM dbo.tblUsers AS u WHERE u.Id = @actorId;
    END;

    INSERT INTO dbo.tblSubjects (SubjectName, createby, createdt)
    VALUES (@name, @slno, DATEADD(MINUTE, 330, GETUTCDATE()));

    SELECT @@ROWCOUNT;
END;
GO
