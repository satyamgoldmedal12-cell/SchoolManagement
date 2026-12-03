/* Professional Admin Setup dashboard, menu registration, and administrator rights. */
CREATE OR ALTER PROCEDURE dbo.usp_AdminSetup_Dashboard
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        (SELECT COUNT(*) FROM dbo.tblUsers WHERE IsActive = 1 AND deludt IS NULL) AS ActiveUsers,
        (SELECT COUNT(*) FROM dbo.tblRoles) AS Roles,
        (SELECT COUNT(*) FROM dbo.tblDesignations WHERE IsActive = 1 AND deludt IS NULL) AS Designations,
        (SELECT COUNT(*) FROM dbo.tblclasses WHERE deluid IS NULL) AS Classes,
        (SELECT COUNT(*) FROM dbo.tblSubjects WHERE deludt IS NULL) AS Subjects,
        (SELECT COUNT(*) FROM dbo.tblStudents WHERE [Status] = 1 AND deludt IS NULL) AS ActiveStudents,
        (SELECT COUNT(*) FROM dbo.tblClassSections WHERE IsActive = 1 AND deludt IS NULL) AS Sections,
        (SELECT TOP (1) AcademicYearName FROM dbo.tblAcademicYears WHERE IsActive = 1 AND deludt IS NULL) AS ActiveAcademicYear;
END;
GO

IF OBJECT_ID(N'dbo.ModulePath', N'U') IS NULL
   OR OBJECT_ID(N'dbo.PageSetting', N'U') IS NULL
   OR OBJECT_ID(N'dbo.PageInRole', N'U') IS NULL
    THROW 51260, 'Page management tables are unavailable. Apply the Page and PageInRole scripts first.', 1;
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
    THROW 51261, 'No active Administrator user was found. Create the Admin Setup menu page from Module Path after signing in as an administrator.', 1;

SELECT @PathId = PathId, @PageSettingId = PageSettingId
FROM dbo.ModulePath
WHERE ApplicationId = 1 AND deludt IS NULL AND LOWER(PathName) = '/adminsetup';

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
        (@PageSettingId, 1, NULL, 'Admin Setup', 'fi fi-rr-settings', '/AdminSetup', '/adminsetup',
         NEWID(), 0, 1, 0, 0, 'Admin Setup', 1, @Now, @ActorSerial);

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
