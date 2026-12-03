/* Academic Year, Class Section, and Class-Subject Mapping */
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

IF OBJECT_ID(N'dbo.tblAcademicYears', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblAcademicYears
    (
        AcademicYearId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblAcademicYears PRIMARY KEY,
        AcademicYearName VARCHAR(9) NOT NULL,
        StartDate DATE NOT NULL,
        EndDate DATE NOT NULL,
        IsActive BIT NOT NULL CONSTRAINT DF_tblAcademicYears_IsActive DEFAULT (0),
        createby INT NOT NULL,
        createdt DATETIME2(0) NOT NULL CONSTRAINT DF_tblAcademicYears_Createdt DEFAULT (DATEADD(MINUTE, 330, GETUTCDATE())),
        lmodifyby INT NULL,
        lmodifydt DATETIME2(0) NULL,
        deluid INT NULL,
        deludt DATETIME2(0) NULL,
        RowVersion ROWVERSION NOT NULL,
        CONSTRAINT UQ_tblAcademicYears_Name UNIQUE (AcademicYearName),
        CONSTRAINT CK_tblAcademicYears_Dates CHECK (EndDate > StartDate)
    );
    CREATE UNIQUE INDEX UX_tblAcademicYears_Active ON dbo.tblAcademicYears(IsActive) WHERE IsActive = 1 AND deludt IS NULL;
END;
GO

IF OBJECT_ID(N'dbo.tblClassSections', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblClassSections
    (
        SectionId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblClassSections PRIMARY KEY,
        ClassId INT NOT NULL,
        SectionName VARCHAR(50) NOT NULL,
        IsActive BIT NOT NULL CONSTRAINT DF_tblClassSections_IsActive DEFAULT (1),
        createby INT NOT NULL,
        createdt DATETIME2(0) NOT NULL CONSTRAINT DF_tblClassSections_Createdt DEFAULT (DATEADD(MINUTE, 330, GETUTCDATE())),
        lmodifyby INT NULL,
        lmodifydt DATETIME2(0) NULL,
        deluid INT NULL,
        deludt DATETIME2(0) NULL,
        RowVersion ROWVERSION NOT NULL,
        CONSTRAINT FK_tblClassSections_Class FOREIGN KEY (ClassId) REFERENCES dbo.tblclasses(slno)
    );
    CREATE UNIQUE INDEX UX_tblClassSections_Active ON dbo.tblClassSections(ClassId, SectionName) WHERE deludt IS NULL;
END;
GO

IF OBJECT_ID(N'dbo.tblClassSubjects', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblClassSubjects
    (
        ClassSubjectId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblClassSubjects PRIMARY KEY,
        AcademicYearId INT NOT NULL,
        ClassId INT NOT NULL,
        SubjectId INT NOT NULL,
        createby INT NOT NULL,
        createdt DATETIME2(0) NOT NULL CONSTRAINT DF_tblClassSubjects_Createdt DEFAULT (DATEADD(MINUTE, 330, GETUTCDATE())),
        lmodifyby INT NULL,
        lmodifydt DATETIME2(0) NULL,
        deluid INT NULL,
        deludt DATETIME2(0) NULL,
        RowVersion ROWVERSION NOT NULL,
        CONSTRAINT FK_tblClassSubjects_AcademicYear FOREIGN KEY (AcademicYearId) REFERENCES dbo.tblAcademicYears(AcademicYearId),
        CONSTRAINT FK_tblClassSubjects_Class FOREIGN KEY (ClassId) REFERENCES dbo.tblclasses(slno),
        CONSTRAINT FK_tblClassSubjects_Subject FOREIGN KEY (SubjectId) REFERENCES dbo.tblSubjects(SubjectId)
    );
    CREATE UNIQUE INDEX UX_tblClassSubjects_Active ON dbo.tblClassSubjects(AcademicYearId, ClassId, SubjectId) WHERE deludt IS NULL;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Subjects_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT SubjectId, SubjectName
    FROM dbo.tblSubjects
    WHERE deludt IS NULL
    ORDER BY SubjectName, SubjectId;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_AcademicYears_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT AcademicYearId, AcademicYearName, StartDate, EndDate, IsActive
    FROM dbo.tblAcademicYears
    WHERE deludt IS NULL
    ORDER BY IsActive DESC, StartDate DESC, AcademicYearId DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_AcademicYears_Create
    @AcademicYearName VARCHAR(9),
    @StartDate DATE,
    @EndDate DATE,
    @IsActive BIT,
    @ActorSerial INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @AcademicYearName = LTRIM(RTRIM(@AcademicYearName));
    IF @ActorSerial <= 0 THROW 51240, 'The signed-in user is not valid.', 1;
    IF @AcademicYearName NOT LIKE '[0-9][0-9][0-9][0-9]-[0-9][0-9]' OR LEN(@AcademicYearName) <> 7
        THROW 51241, 'Academic year must use format 2026-27.', 1;
    IF @EndDate <= @StartDate THROW 51242, 'End date must be after start date.', 1;

    BEGIN TRANSACTION;
    IF @IsActive = 1
    BEGIN
        UPDATE dbo.tblAcademicYears
        SET IsActive = 0, lmodifyby = @ActorSerial, lmodifydt = DATEADD(MINUTE, 330, GETUTCDATE())
        WHERE IsActive = 1 AND deludt IS NULL;
    END;

    INSERT dbo.tblAcademicYears (AcademicYearName, StartDate, EndDate, IsActive, createby)
    VALUES (@AcademicYearName, @StartDate, @EndDate, @IsActive, @ActorSerial);
    DECLARE @Id INT = SCOPE_IDENTITY();
    COMMIT TRANSACTION;
    SELECT @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ClassSections_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.SectionId, s.ClassId, c.ClassName, s.SectionName, s.IsActive
    FROM dbo.tblClassSections AS s
    INNER JOIN dbo.tblclasses AS c ON c.slno = s.ClassId AND c.deluid IS NULL
    WHERE s.deludt IS NULL
    ORDER BY c.ClassName, s.SectionName, s.SectionId;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ClassSections_Create
    @ClassId INT,
    @SectionName VARCHAR(50),
    @ActorSerial INT
AS
BEGIN
    SET NOCOUNT ON;
    SET @SectionName = LTRIM(RTRIM(@SectionName));

    IF @ActorSerial <= 0 THROW 51240, 'The signed-in user is not valid.', 1;
    IF @SectionName = '' THROW 51243, 'Section name is required.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblclasses WHERE slno = @ClassId AND deluid IS NULL)
        THROW 51244, 'The selected class is unavailable.', 1;

    INSERT dbo.tblClassSections (ClassId, SectionName, createby)
    VALUES (@ClassId, @SectionName, @ActorSerial);
    SELECT CONVERT(INT, SCOPE_IDENTITY());
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ClassSubjects_List
    @AcademicYearId INT = NULL,
    @ClassId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT cs.ClassSubjectId, cs.AcademicYearId, ay.AcademicYearName,
           cs.ClassId, c.ClassName, cs.SubjectId, s.SubjectName
    FROM dbo.tblClassSubjects AS cs
    INNER JOIN dbo.tblAcademicYears AS ay ON ay.AcademicYearId = cs.AcademicYearId AND ay.deludt IS NULL
    INNER JOIN dbo.tblclasses AS c ON c.slno = cs.ClassId AND c.deluid IS NULL
    INNER JOIN dbo.tblSubjects AS s ON s.SubjectId = cs.SubjectId AND s.deludt IS NULL
    WHERE cs.deludt IS NULL
      AND (@AcademicYearId IS NULL OR cs.AcademicYearId = @AcademicYearId)
      AND (@ClassId IS NULL OR cs.ClassId = @ClassId)
    ORDER BY ay.StartDate DESC, c.ClassName, s.SubjectName;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ClassSubjects_Save
    @AcademicYearId INT,
    @ClassId INT,
    @SubjectIds NVARCHAR(MAX),
    @ActorSerial INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @ActorSerial <= 0 THROW 51240, 'The signed-in user is not valid.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblAcademicYears WHERE AcademicYearId = @AcademicYearId AND deludt IS NULL)
        THROW 51245, 'The selected academic year is unavailable.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblclasses WHERE slno = @ClassId AND deluid IS NULL)
        THROW 51244, 'The selected class is unavailable.', 1;

    DECLARE @SelectedSubjects TABLE (SubjectId INT NOT NULL PRIMARY KEY);
    INSERT @SelectedSubjects (SubjectId)
    SELECT DISTINCT TRY_CONVERT(INT, LTRIM(RTRIM(value)))
    FROM STRING_SPLIT(@SubjectIds, ',')
    WHERE TRY_CONVERT(INT, LTRIM(RTRIM(value))) IS NOT NULL
      AND TRY_CONVERT(INT, LTRIM(RTRIM(value))) > 0;

    IF NOT EXISTS (SELECT 1 FROM @SelectedSubjects)
        THROW 51246, 'Select at least one subject.', 1;

    IF EXISTS
    (
        SELECT 1
        FROM @SelectedSubjects AS selected
        LEFT JOIN dbo.tblSubjects AS subject ON subject.SubjectId = selected.SubjectId AND subject.deludt IS NULL
        WHERE subject.SubjectId IS NULL
    )
        THROW 51247, 'One or more selected subjects are unavailable.', 1;

    DECLARE @Now DATETIME2(0) = DATEADD(MINUTE, 330, GETUTCDATE());
    BEGIN TRANSACTION;

    UPDATE existing
    SET deluid = @ActorSerial, deludt = @Now, lmodifyby = @ActorSerial, lmodifydt = @Now
    FROM dbo.tblClassSubjects AS existing
    WHERE existing.AcademicYearId = @AcademicYearId
      AND existing.ClassId = @ClassId
      AND existing.deludt IS NULL
      AND NOT EXISTS (SELECT 1 FROM @SelectedSubjects WHERE SubjectId = existing.SubjectId);

    UPDATE existing
    SET deluid = NULL, deludt = NULL, lmodifyby = @ActorSerial, lmodifydt = @Now
    FROM dbo.tblClassSubjects AS existing
    INNER JOIN @SelectedSubjects AS selected ON selected.SubjectId = existing.SubjectId
    WHERE existing.AcademicYearId = @AcademicYearId
      AND existing.ClassId = @ClassId
      AND existing.deludt IS NOT NULL;

    INSERT dbo.tblClassSubjects (AcademicYearId, ClassId, SubjectId, createby)
    SELECT @AcademicYearId, @ClassId, selected.SubjectId, @ActorSerial
    FROM @SelectedSubjects AS selected
    WHERE NOT EXISTS
    (
        SELECT 1
        FROM dbo.tblClassSubjects AS existing
        WHERE existing.AcademicYearId = @AcademicYearId
          AND existing.ClassId = @ClassId
          AND existing.SubjectId = selected.SubjectId
    );

    COMMIT TRANSACTION;
    SELECT COUNT(*) FROM @SelectedSubjects;
END;
GO

/* Register Academic Setup in ModulePath and grant existing administrators access. */
IF OBJECT_ID(N'dbo.ModulePath', N'U') IS NULL
   OR OBJECT_ID(N'dbo.PageSetting', N'U') IS NULL
   OR OBJECT_ID(N'dbo.PageInRole', N'U') IS NULL
    THROW 51248, 'Page management tables are unavailable. Apply the Page and PageInRole scripts first.', 1;
GO

DECLARE @PathId INT,
        @PageSettingId INT,
        @ActorSerial INT,
        @Now DATETIME2(7) = SYSUTCDATETIME();

SELECT @ActorSerial = MIN(u.slno)
FROM dbo.tblUsers AS u
INNER JOIN dbo.tblUserRoles AS ur ON ur.UserId = u.Id
INNER JOIN dbo.tblRoles AS r ON r.Id = ur.RoleId
WHERE u.IsActive = 1 AND u.deludt IS NULL
  AND r.NormalizedName IN ('ADMIN', 'ADMINISTRATOR', 'SUPER ADMIN');

IF ISNULL(@ActorSerial, 0) <= 0
    THROW 51249, 'No active Administrator user was found. Create the menu page from Module Path after signing in as an administrator.', 1;

SELECT @PathId = PathId, @PageSettingId = PageSettingId
FROM dbo.ModulePath
WHERE ApplicationId = 1 AND deludt IS NULL AND LOWER(PathName) = '/academicsetup';

IF @PathId IS NULL
BEGIN
    INSERT dbo.PageSetting
        (IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport, [Approve 1], [approve 2], UniqueKey, CreatedBy, CreatedDt)
    VALUES
        (1, 1, 1, 0, 0, 0, 0, 0, NEWID(), @ActorSerial, @Now);

    SET @PageSettingId = CONVERT(INT, SCOPE_IDENTITY());

    INSERT dbo.ModulePath
        (PageSettingId, ApplicationId, HierarchyId, PageName, PageSystemName, PathName, PathLowerName,
         UniqueKey, LastLogNo, IsLeafNode, LabelId, SequenceId, FullPath, IsActive, createDate, createBy)
    VALUES
        (@PageSettingId, 1, NULL, 'Academic Setup', 'fi fi-rr-calendar', '/AcademicSetup', '/academicsetup',
         NEWID(), 0, 1, 3, 4, 'Academic Setup', 1, @Now, @ActorSerial);

    SET @PathId = CONVERT(INT, SCOPE_IDENTITY());
END;

INSERT dbo.PageInRole
    (UserId, PathId, DesignationId, IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport,
     Approve1, Approve2, [Type], UniqueKey, LastLogNo, createby, createdt)
SELECT DISTINCT u.slno, @PathId, 0, 1, 1, 1, 0, 0, 0, 0, 0, 1, NEWID(), 0, @ActorSerial, @Now
FROM dbo.tblUsers AS u
INNER JOIN dbo.tblUserRoles AS ur ON ur.UserId = u.Id
INNER JOIN dbo.tblRoles AS r ON r.Id = ur.RoleId
WHERE u.IsActive = 1 AND u.deludt IS NULL
  AND r.NormalizedName IN ('ADMIN', 'ADMINISTRATOR', 'SUPER ADMIN')
  AND NOT EXISTS
  (
      SELECT 1 FROM dbo.PageInRole AS existing
      WHERE existing.UserId = u.slno AND existing.PathId = @PathId AND existing.DesignationId = 0
  );
GO
