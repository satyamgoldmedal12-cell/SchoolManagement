USE [SchoolManagement];
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* =========================================================================================
   1. TABLE: dbo.tblStudents (Primary Student Master)
   Compulsory columns: slno, createid, createby, lmodifyby, lmodifydt, deluid, deludt, logno
   ========================================================================================= */
IF OBJECT_ID(N'dbo.tblStudents', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblStudents
    (
        slno INT IDENTITY(1,1) NOT NULL,
        AdmissionNo VARCHAR(50) NOT NULL,
        AdmissionDate DATE NOT NULL CONSTRAINT DF_tblStudents_AdmissionDate DEFAULT (CAST(GETDATE() AS DATE)),
        FirstName NVARCHAR(100) NOT NULL,
        MiddleName NVARCHAR(100) NULL,
        LastName NVARCHAR(100) NOT NULL,
        FullName AS (LTRIM(RTRIM(CONCAT(FirstName, N' ', CASE WHEN MiddleName IS NOT NULL AND LTRIM(RTRIM(MiddleName)) <> N'' THEN CONCAT(MiddleName, N' ') ELSE N'' END, LastName)))) PERSISTED,
        DateOfBirth DATE NOT NULL,
        Gender CHAR(1) NOT NULL CONSTRAINT CK_tblStudents_Gender CHECK (Gender IN ('M', 'F', 'O')),
        BloodGroup VARCHAR(5) NULL,
        Email NVARCHAR(256) NULL,
        MobileNumber VARCHAR(20) NOT NULL,
        EmergencyContact VARCHAR(20) NULL,
        AddressLine1 NVARCHAR(250) NOT NULL,
        AddressLine2 NVARCHAR(250) NULL,
        City NVARCHAR(100) NULL,
        State NVARCHAR(100) NULL,
        PostalCode VARCHAR(20) NULL,
        CurrentClassId INT NOT NULL,
        CurrentSectionId INT NULL,
        RollNo INT NULL,
        PhotoPath NVARCHAR(500) NULL,
        [Status] TINYINT NOT NULL CONSTRAINT DF_tblStudents_Status DEFAULT (1), -- 1: Active, 2: Inactive, 3: Suspended, 4: Transferred, 5: Alumni
        
        -- Compulsory Audit Columns
        createid INT NULL,
        createby INT NULL,
        createdt DATETIME NOT NULL CONSTRAINT DF_tblStudents_createdt DEFAULT (DATEADD(MINUTE, 330, GETUTCDATE())),
        lmodifyby INT NULL,
        lmodifydt DATETIME NULL,
        deluid INT NULL,
        deludt DATETIME NULL,
        logno BIGINT NOT NULL CONSTRAINT DF_tblStudents_logno DEFAULT (1),
        [RowVersion] ROWVERSION NOT NULL,

        CONSTRAINT PK_tblStudents PRIMARY KEY CLUSTERED (slno),
        CONSTRAINT UQ_tblStudents_AdmissionNo UNIQUE NONCLUSTERED (AdmissionNo)
    );

    CREATE NONCLUSTERED INDEX IX_tblStudents_Class_Section ON dbo.tblStudents (CurrentClassId, CurrentSectionId) WHERE deludt IS NULL;
    CREATE NONCLUSTERED INDEX IX_tblStudents_Status ON dbo.tblStudents ([Status]) WHERE deludt IS NULL;
    CREATE NONCLUSTERED INDEX IX_tblStudents_Deludt ON dbo.tblStudents (deludt);
END;
GO

/* =========================================================================================
   2. TABLE: dbo.tblStudentGuardians (Parent / Guardian Details)
   Compulsory columns: slno, createid, createby, lmodifyby, lmodifydt, deluid, deludt, logno
   ========================================================================================= */
IF OBJECT_ID(N'dbo.tblStudentGuardians', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblStudentGuardians
    (
        slno INT IDENTITY(1,1) NOT NULL,
        StudentSlno INT NOT NULL,
        RelationshipType VARCHAR(20) NOT NULL CONSTRAINT CK_tblStudentGuardians_Type CHECK (RelationshipType IN ('Father', 'Mother', 'Guardian', 'Other')),
        GuardianName NVARCHAR(150) NOT NULL,
        Occupation NVARCHAR(100) NULL,
        MobileNumber VARCHAR(20) NOT NULL,
        Email NVARCHAR(256) NULL,
        AnnualIncome DECIMAL(18,2) NULL,
        IsPrimaryContact BIT NOT NULL CONSTRAINT DF_tblStudentGuardians_IsPrimary DEFAULT (0),

        -- Compulsory Audit Columns
        createid INT NULL,
        createby INT NULL,
        createdt DATETIME NOT NULL CONSTRAINT DF_tblStudentGuardians_createdt DEFAULT (DATEADD(MINUTE, 330, GETUTCDATE())),
        lmodifyby INT NULL,
        lmodifydt DATETIME NULL,
        deluid INT NULL,
        deludt DATETIME NULL,
        logno BIGINT NOT NULL CONSTRAINT DF_tblStudentGuardians_logno DEFAULT (1),
        [RowVersion] ROWVERSION NOT NULL,

        CONSTRAINT PK_tblStudentGuardians PRIMARY KEY CLUSTERED (slno),
        CONSTRAINT FK_tblStudentGuardians_Student FOREIGN KEY (StudentSlno) REFERENCES dbo.tblStudents (slno) ON DELETE CASCADE
    );

    CREATE NONCLUSTERED INDEX IX_tblStudentGuardians_StudentSlno ON dbo.tblStudentGuardians (StudentSlno) WHERE deludt IS NULL;
END;
GO

/* =========================================================================================
   3. STORED PROCEDURE: dbo.usp_Students_List
   Retrieves paginated, searchable list of students for DataGrid
   ========================================================================================= */
CREATE OR ALTER PROCEDURE dbo.usp_Students_List
    @Search NVARCHAR(100) = NULL,
    @ClassId INT = NULL,
    @SectionId INT = NULL,
    @Status TINYINT = NULL,
    @PageNumber INT = 1,
    @PageSize INT = 20
AS
BEGIN
    SET NOCOUNT ON;

    SET @PageNumber = CASE WHEN @PageNumber < 1 THEN 1 ELSE @PageNumber END;
    SET @PageSize = CASE WHEN @PageSize < 1 THEN 20 ELSE @PageSize END;
    SET @Search = NULLIF(LTRIM(RTRIM(@Search)), N'');

    DECLARE @Offset INT = (@PageNumber - 1) * @PageSize;

    ;WITH FilteredStudents AS
    (
        SELECT s.slno,
               s.AdmissionNo,
               s.AdmissionDate,
               s.FullName,
               s.FirstName,
               s.LastName,
               s.Gender,
               s.DateOfBirth,
               s.MobileNumber,
               s.Email,
               s.CurrentClassId,
               s.CurrentSectionId,
               s.RollNo,
               s.PhotoPath,
               s.[Status],
               s.createdt,
               s.logno,
               g.GuardianName AS PrimaryGuardianName,
               g.MobileNumber AS PrimaryGuardianMobile
        FROM dbo.tblStudents AS s
        OUTER APPLY
        (
            SELECT TOP (1) bg.GuardianName, bg.MobileNumber
            FROM dbo.tblStudentGuardians AS bg
            WHERE bg.StudentSlno = s.slno AND bg.deludt IS NULL
            ORDER BY bg.IsPrimaryContact DESC, bg.slno ASC
        ) AS g
        WHERE s.deludt IS NULL
          AND (@ClassId IS NULL OR s.CurrentClassId = @ClassId)
          AND (@SectionId IS NULL OR s.CurrentSectionId = @SectionId)
          AND (@Status IS NULL OR s.[Status] = @Status)
          AND (@Search IS NULL OR s.AdmissionNo LIKE '%' + @Search + '%'
                               OR s.FullName LIKE '%' + @Search + '%'
                               OR s.MobileNumber LIKE '%' + @Search + '%'
                               OR g.GuardianName LIKE '%' + @Search + '%')
    )
    SELECT *,
           COUNT(*) OVER () AS TotalCount
    FROM FilteredStudents
    ORDER BY slno DESC
    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END;
GO

/* =========================================================================================
   4. STORED PROCEDURE: dbo.usp_Students_GetBySlno
   Retrieves single student profile with associated guardian contacts
   ========================================================================================= */
CREATE OR ALTER PROCEDURE dbo.usp_Students_GetBySlno
    @slno INT
AS
BEGIN
    SET NOCOUNT ON;

    -- Result Set 1: Student Details
    SELECT s.slno,
           s.AdmissionNo,
           s.AdmissionDate,
           s.FirstName,
           s.MiddleName,
           s.LastName,
           s.FullName,
           s.DateOfBirth,
           s.Gender,
           s.BloodGroup,
           s.Email,
           s.MobileNumber,
           s.EmergencyContact,
           s.AddressLine1,
           s.AddressLine2,
           s.City,
           s.State,
           s.PostalCode,
           s.CurrentClassId,
           s.CurrentSectionId,
           s.RollNo,
           s.PhotoPath,
           s.[Status],
           s.createid,
           s.createby,
           s.createdt,
           s.lmodifyby,
           s.lmodifydt,
           s.logno,
           CONVERT(VARCHAR(16), CONVERT(BINARY(8), s.[RowVersion]), 2) AS [RowVersion]
    FROM dbo.tblStudents AS s
    WHERE s.slno = @slno AND s.deludt IS NULL;

    -- Result Set 2: Guardian Contacts
    SELECT g.slno,
           g.StudentSlno,
           g.RelationshipType,
           g.GuardianName,
           g.Occupation,
           g.MobileNumber,
           g.Email,
           g.AnnualIncome,
           g.IsPrimaryContact,
           g.createid,
           g.createby,
           g.createdt,
           g.logno
    FROM dbo.tblStudentGuardians AS g
    WHERE g.StudentSlno = @slno AND g.deludt IS NULL
    ORDER BY g.IsPrimaryContact DESC, g.slno ASC;
END;
GO

/* =========================================================================================
   5. STORED PROCEDURE: dbo.usp_Students_Create
   Inserts a new student and returns the new slno
   ========================================================================================= */
CREATE OR ALTER PROCEDURE dbo.usp_Students_Create
    @AdmissionNo VARCHAR(50),
    @AdmissionDate DATE,
    @FirstName NVARCHAR(100),
    @MiddleName NVARCHAR(100) = NULL,
    @LastName NVARCHAR(100),
    @DateOfBirth DATE,
    @Gender CHAR(1),
    @BloodGroup VARCHAR(5) = NULL,
    @Email NVARCHAR(256) = NULL,
    @MobileNumber VARCHAR(20),
    @EmergencyContact VARCHAR(20) = NULL,
    @AddressLine1 NVARCHAR(250),
    @AddressLine2 NVARCHAR(250) = NULL,
    @City NVARCHAR(100) = NULL,
    @State NVARCHAR(100) = NULL,
    @PostalCode VARCHAR(20) = NULL,
    @CurrentClassId INT,
    @CurrentSectionId INT = NULL,
    @RollNo INT = NULL,
    @PhotoPath NVARCHAR(500) = NULL,
    @Status TINYINT = 1,
    @createid INT = NULL,
    @createby INT = NULL,
    @NewStudentSlno INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate unique admission number
    IF EXISTS (SELECT 1 FROM dbo.tblStudents WHERE AdmissionNo = @AdmissionNo AND deludt IS NULL)
    BEGIN
        RAISERROR(N'Admission Number already exists.', 16, 1);
        RETURN;
    END;

    INSERT INTO dbo.tblStudents
    (
        AdmissionNo, AdmissionDate, FirstName, MiddleName, LastName,
        DateOfBirth, Gender, BloodGroup, Email, MobileNumber, EmergencyContact,
        AddressLine1, AddressLine2, City, State, PostalCode,
        CurrentClassId, CurrentSectionId, RollNo, PhotoPath, [Status],
        createid, createby, createdt, logno
    )
    VALUES
    (
        @AdmissionNo, @AdmissionDate, @FirstName, @MiddleName, @LastName,
        @DateOfBirth, @Gender, @BloodGroup, @Email, @MobileNumber, @EmergencyContact,
        @AddressLine1, @AddressLine2, @City, @State, @PostalCode,
        @CurrentClassId, @CurrentSectionId, @RollNo, @PhotoPath, @Status,
        @createid, @createby, DATEADD(MINUTE, 330, GETUTCDATE()), 1
    );

    SET @NewStudentSlno = SCOPE_IDENTITY();
    SELECT @NewStudentSlno AS NewStudentSlno;
END;
GO

/* =========================================================================================
   6. STORED PROCEDURE: dbo.usp_Students_Update
   Updates existing student and increments logno
   ========================================================================================= */
CREATE OR ALTER PROCEDURE dbo.usp_Students_Update
    @slno INT,
    @AdmissionNo VARCHAR(50),
    @AdmissionDate DATE,
    @FirstName NVARCHAR(100),
    @MiddleName NVARCHAR(100) = NULL,
    @LastName NVARCHAR(100),
    @DateOfBirth DATE,
    @Gender CHAR(1),
    @BloodGroup VARCHAR(5) = NULL,
    @Email NVARCHAR(256) = NULL,
    @MobileNumber VARCHAR(20),
    @EmergencyContact VARCHAR(20) = NULL,
    @AddressLine1 NVARCHAR(250),
    @AddressLine2 NVARCHAR(250) = NULL,
    @City NVARCHAR(100) = NULL,
    @State NVARCHAR(100) = NULL,
    @PostalCode VARCHAR(20) = NULL,
    @CurrentClassId INT,
    @CurrentSectionId INT = NULL,
    @RollNo INT = NULL,
    @PhotoPath NVARCHAR(500) = NULL,
    @Status TINYINT = 1,
    @lmodifyby INT = NULL,
    @RowVersion VARCHAR(16) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    -- Concurrency Check (if RowVersion is supplied)
    IF @RowVersion IS NOT NULL
    BEGIN
        IF NOT EXISTS (
            SELECT 1 FROM dbo.tblStudents
            WHERE slno = @slno
              AND CONVERT(VARCHAR(16), CONVERT(BINARY(8), [RowVersion]), 2) = @RowVersion
        )
        BEGIN
            RAISERROR(N'The student record was modified by another user. Please refresh and try again.', 16, 1);
            RETURN;
        END;
    END;

    UPDATE dbo.tblStudents
    SET AdmissionNo       = @AdmissionNo,
        AdmissionDate     = @AdmissionDate,
        FirstName         = @FirstName,
        MiddleName        = @MiddleName,
        LastName          = @LastName,
        DateOfBirth       = @DateOfBirth,
        Gender            = @Gender,
        BloodGroup        = @BloodGroup,
        Email             = @Email,
        MobileNumber      = @MobileNumber,
        EmergencyContact  = @EmergencyContact,
        AddressLine1      = @AddressLine1,
        AddressLine2      = @AddressLine2,
        City              = @City,
        State             = @State,
        PostalCode        = @PostalCode,
        CurrentClassId    = @CurrentClassId,
        CurrentSectionId  = @CurrentSectionId,
        RollNo            = @RollNo,
        PhotoPath         = COALESCE(@PhotoPath, PhotoPath),
        [Status]          = @Status,
        lmodifyby         = @lmodifyby,
        lmodifydt         = DATEADD(MINUTE, 330, GETUTCDATE()),
        logno             = logno + 1
    WHERE slno = @slno AND deludt IS NULL;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO

/* =========================================================================================
   7. STORED PROCEDURE: dbo.usp_Students_Delete
   Soft deletes a student by setting deluid, deludt, and increments logno
   ========================================================================================= */
CREATE OR ALTER PROCEDURE dbo.usp_Students_Delete
    @slno INT,
    @deluid INT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE dbo.tblStudents
    SET deluid    = @deluid,
        deludt    = DATEADD(MINUTE, 330, GETUTCDATE()),
        logno     = logno + 1
    WHERE slno = @slno AND deludt IS NULL;

    -- Also soft-delete associated guardian records
    UPDATE dbo.tblStudentGuardians
    SET deluid    = @deluid,
        deludt    = DATEADD(MINUTE, 330, GETUTCDATE()),
        logno     = logno + 1
    WHERE StudentSlno = @slno AND deludt IS NULL;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO

/* =========================================================================================
   8. STORED PROCEDURE: dbo.usp_StudentGuardians_Upsert
   Adds or updates guardian contacts for a student
   ========================================================================================= */
CREATE OR ALTER PROCEDURE dbo.usp_StudentGuardians_Upsert
    @slno INT = 0,
    @StudentSlno INT,
    @RelationshipType VARCHAR(20),
    @GuardianName NVARCHAR(150),
    @Occupation NVARCHAR(100) = NULL,
    @MobileNumber VARCHAR(20),
    @Email NVARCHAR(256) = NULL,
    @AnnualIncome DECIMAL(18,2) = NULL,
    @IsPrimaryContact BIT = 0,
    @actorId INT
AS
BEGIN
    SET NOCOUNT ON;

    -- If marking this guardian as primary, unmark others for the same student
    IF @IsPrimaryContact = 1
    BEGIN
        UPDATE dbo.tblStudentGuardians
        SET IsPrimaryContact = 0,
            lmodifyby = @actorId,
            lmodifydt = DATEADD(MINUTE, 330, GETUTCDATE()),
            logno = logno + 1
        WHERE StudentSlno = @StudentSlno AND deludt IS NULL;
    END;

    IF @slno > 0 AND EXISTS (SELECT 1 FROM dbo.tblStudentGuardians WHERE slno = @slno AND deludt IS NULL)
    BEGIN
        UPDATE dbo.tblStudentGuardians
        SET RelationshipType = @RelationshipType,
            GuardianName     = @GuardianName,
            Occupation       = @Occupation,
            MobileNumber     = @MobileNumber,
            Email            = @Email,
            AnnualIncome     = @AnnualIncome,
            IsPrimaryContact = @IsPrimaryContact,
            lmodifyby        = @actorId,
            lmodifydt        = DATEADD(MINUTE, 330, GETUTCDATE()),
            logno            = logno + 1
        WHERE slno = @slno;

        SELECT @slno AS GuardianSlno;
    END
    ELSE
    BEGIN
        INSERT INTO dbo.tblStudentGuardians
        (
            StudentSlno, RelationshipType, GuardianName, Occupation,
            MobileNumber, Email, AnnualIncome, IsPrimaryContact,
            createid, createby, createdt, logno
        )
        VALUES
        (
            @StudentSlno, @RelationshipType, @GuardianName, @Occupation,
            @MobileNumber, @Email, @AnnualIncome, @IsPrimaryContact,
            @actorId, @actorId, DATEADD(MINUTE, 330, GETUTCDATE()), 1
        );

        SELECT SCOPE_IDENTITY() AS GuardianSlno;
    END;
END;
GO


/* =========================================================================================
   9. OPTIONAL SEED: Register 'Students' page in ModulePath and PageSetting for Navigation
   ========================================================================================= */
IF OBJECT_ID(N'dbo.ModulePath', N'U') IS NOT NULL AND OBJECT_ID(N'dbo.PageSetting', N'U') IS NOT NULL
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.ModulePath WHERE PathName = '/Students' AND deludt IS NULL)
    BEGIN
        DECLARE @NewPageSettingId INT;
        INSERT INTO dbo.PageSetting (IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport, [Approve 1], [approve 2], CreatedDt)
        VALUES (1, 1, 1, 1, 0, 1, 0, 0, DATEADD(MINUTE, 330, GETUTCDATE()));
        SET @NewPageSettingId = SCOPE_IDENTITY();

        INSERT INTO dbo.ModulePath (ApplicationId, PageSettingId, PageName, PageSystemName, PathName, HierarchyId, FullPath, LabelId, SequenceId, IsLeafNode, IsActive, createDate, createBy)
        VALUES (1, @NewPageSettingId, 'Students', 'fi-rr-graduation-cap', '/Students', NULL, 'Students', 0, 20, 1, 1, DATEADD(MINUTE, 330, GETUTCDATE()), 1);
    END;
END;
GO
