USE [SchoolManagement];
GO

/* Database validation mirrors the Student admission and edit form validation. */
CREATE OR ALTER PROCEDURE dbo.usp_Students_Create
    @AdmissionNo VARCHAR(50), @AdmissionDate DATE, @FirstName NVARCHAR(100), @MiddleName NVARCHAR(100) = NULL,
    @LastName NVARCHAR(100), @DateOfBirth DATE, @Gender CHAR(1), @BloodGroup VARCHAR(5) = NULL,
    @Email NVARCHAR(256) = NULL, @MobileNumber VARCHAR(20), @EmergencyContact VARCHAR(20) = NULL,
    @AddressLine1 NVARCHAR(250), @AddressLine2 NVARCHAR(250) = NULL, @City NVARCHAR(100) = NULL,
    @State NVARCHAR(100) = NULL, @PostalCode VARCHAR(20) = NULL, @CurrentClassId INT,
    @CurrentSectionId INT = NULL, @RollNo INT = NULL, @PhotoPath NVARCHAR(500) = NULL,
    @Status TINYINT = 1, @createid INT = NULL, @createby INT = NULL, @NewStudentSlno INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF NULLIF(LTRIM(RTRIM(@AdmissionNo)), '') IS NULL
        THROW 51100, 'Admission number is required.', 1;
    IF @AdmissionDate > CAST(GETDATE() AS DATE) OR @DateOfBirth >= CAST(GETDATE() AS DATE) OR @DateOfBirth > @AdmissionDate
        THROW 51101, 'Admission date or date of birth is invalid.', 1;
    IF @Gender NOT IN ('M', 'F', 'O')
        THROW 51102, 'Student gender is invalid.', 1;
    IF @Status NOT BETWEEN 1 AND 5
        THROW 51103, 'Student status is invalid.', 1;
    IF @RollNo IS NOT NULL AND @RollNo <= 0
        THROW 51104, 'Roll number must be greater than zero.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblclasses WHERE slno = @CurrentClassId AND deludt IS NULL)
        THROW 51105, 'The selected class is unavailable.', 1;
    IF EXISTS (SELECT 1 FROM dbo.tblStudents WHERE AdmissionNo = @AdmissionNo AND deludt IS NULL)
        THROW 51106, 'Admission Number already exists.', 1;

    INSERT dbo.tblStudents
    (
        AdmissionNo, AdmissionDate, FirstName, MiddleName, LastName, DateOfBirth, Gender, BloodGroup,
        Email, MobileNumber, EmergencyContact, AddressLine1, AddressLine2, City, State, PostalCode,
        CurrentClassId, CurrentSectionId, RollNo, PhotoPath, Status, createid, createby, createdt, logno
    )
    VALUES
    (
        LTRIM(RTRIM(@AdmissionNo)), @AdmissionDate, LTRIM(RTRIM(@FirstName)), NULLIF(LTRIM(RTRIM(@MiddleName)), ''),
        LTRIM(RTRIM(@LastName)), @DateOfBirth, @Gender, NULLIF(LTRIM(RTRIM(@BloodGroup)), ''),
        NULLIF(LTRIM(RTRIM(@Email)), ''), LTRIM(RTRIM(@MobileNumber)), NULLIF(LTRIM(RTRIM(@EmergencyContact)), ''),
        LTRIM(RTRIM(@AddressLine1)), NULLIF(LTRIM(RTRIM(@AddressLine2)), ''), NULLIF(LTRIM(RTRIM(@City)), ''),
        NULLIF(LTRIM(RTRIM(@State)), ''), NULLIF(LTRIM(RTRIM(@PostalCode)), ''), @CurrentClassId, @CurrentSectionId,
        @RollNo, @PhotoPath, @Status, @createid, @createby, DATEADD(MINUTE, 330, GETUTCDATE()), 1
    );

    SET @NewStudentSlno = CONVERT(INT, SCOPE_IDENTITY());
    SELECT @NewStudentSlno AS NewStudentSlno;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Students_Update
    @slno INT, @AdmissionNo VARCHAR(50), @AdmissionDate DATE, @FirstName NVARCHAR(100), @MiddleName NVARCHAR(100) = NULL,
    @LastName NVARCHAR(100), @DateOfBirth DATE, @Gender CHAR(1), @BloodGroup VARCHAR(5) = NULL,
    @Email NVARCHAR(256) = NULL, @MobileNumber VARCHAR(20), @EmergencyContact VARCHAR(20) = NULL,
    @AddressLine1 NVARCHAR(250), @AddressLine2 NVARCHAR(250) = NULL, @City NVARCHAR(100) = NULL,
    @State NVARCHAR(100) = NULL, @PostalCode VARCHAR(20) = NULL, @CurrentClassId INT,
    @CurrentSectionId INT = NULL, @RollNo INT = NULL, @PhotoPath NVARCHAR(500) = NULL,
    @Status TINYINT = 1, @lmodifyby INT = NULL, @RowVersion VARCHAR(16) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    IF @AdmissionDate > CAST(GETDATE() AS DATE) OR @DateOfBirth >= CAST(GETDATE() AS DATE) OR @DateOfBirth > @AdmissionDate
        THROW 51101, 'Admission date or date of birth is invalid.', 1;
    IF @Gender NOT IN ('M', 'F', 'O') OR @Status NOT BETWEEN 1 AND 5
        THROW 51103, 'Student status or gender is invalid.', 1;
    IF @RollNo IS NOT NULL AND @RollNo <= 0
        THROW 51104, 'Roll number must be greater than zero.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblclasses WHERE slno = @CurrentClassId AND deludt IS NULL)
        THROW 51105, 'The selected class is unavailable.', 1;
    IF EXISTS (SELECT 1 FROM dbo.tblStudents WHERE AdmissionNo = @AdmissionNo AND slno <> @slno AND deludt IS NULL)
        THROW 51106, 'Admission Number already exists.', 1;
    IF @RowVersion IS NOT NULL AND NOT EXISTS
    (
        SELECT 1 FROM dbo.tblStudents
        WHERE slno = @slno AND deludt IS NULL
          AND CONVERT(VARCHAR(16), CONVERT(BINARY(8), RowVersion), 2) = @RowVersion
    )
        THROW 51107, 'This student was changed by another user. Refresh and try again.', 1;

    UPDATE dbo.tblStudents
    SET AdmissionNo = LTRIM(RTRIM(@AdmissionNo)), AdmissionDate = @AdmissionDate,
        FirstName = LTRIM(RTRIM(@FirstName)), MiddleName = NULLIF(LTRIM(RTRIM(@MiddleName)), ''),
        LastName = LTRIM(RTRIM(@LastName)), DateOfBirth = @DateOfBirth, Gender = @Gender,
        BloodGroup = NULLIF(LTRIM(RTRIM(@BloodGroup)), ''), Email = NULLIF(LTRIM(RTRIM(@Email)), ''),
        MobileNumber = LTRIM(RTRIM(@MobileNumber)), EmergencyContact = NULLIF(LTRIM(RTRIM(@EmergencyContact)), ''),
        AddressLine1 = LTRIM(RTRIM(@AddressLine1)), AddressLine2 = NULLIF(LTRIM(RTRIM(@AddressLine2)), ''),
        City = NULLIF(LTRIM(RTRIM(@City)), ''), State = NULLIF(LTRIM(RTRIM(@State)), ''),
        PostalCode = NULLIF(LTRIM(RTRIM(@PostalCode)), ''), CurrentClassId = @CurrentClassId,
        CurrentSectionId = @CurrentSectionId, RollNo = @RollNo, PhotoPath = COALESCE(@PhotoPath, PhotoPath),
        Status = @Status, lmodifyby = @lmodifyby, lmodifydt = DATEADD(MINUTE, 330, GETUTCDATE()), logno = logno + 1
    WHERE slno = @slno AND deludt IS NULL;

    SELECT @@ROWCOUNT AS RowsAffected;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Students_Delete @slno INT, @deluid INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRANSACTION;

    UPDATE dbo.tblStudents
    SET deluid = @deluid, deludt = DATEADD(MINUTE, 330, GETUTCDATE()), logno = logno + 1
    WHERE slno = @slno AND deludt IS NULL;
    DECLARE @RowsAffected INT = @@ROWCOUNT;

    UPDATE dbo.tblStudentGuardians
    SET deluid = @deluid, deludt = DATEADD(MINUTE, 330, GETUTCDATE()), logno = logno + 1
    WHERE StudentSlno = @slno AND deludt IS NULL;

    COMMIT TRANSACTION;
    SELECT @RowsAffected AS RowsAffected;
END;
GO
