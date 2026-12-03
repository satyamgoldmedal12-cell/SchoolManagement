/* Convert Academic Setup into a folder with independent page permissions. */
SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @FolderPathId INT, @FolderPageSettingId INT, @ActorSerial INT, @Now DATETIME2(7) = SYSUTCDATETIME();

SELECT @ActorSerial = MIN(u.slno)
FROM dbo.tblUsers AS u
INNER JOIN dbo.tblUserRoles AS ur ON ur.UserId = u.Id
INNER JOIN dbo.tblRoles AS r ON r.Id = ur.RoleId
WHERE u.IsActive = 1 AND u.deludt IS NULL
  AND r.NormalizedName IN ('ADMIN', 'ADMINISTRATOR', 'SUPER ADMIN');

IF ISNULL(@ActorSerial, 0) <= 0 THROW 51300, 'No active Administrator user was found.', 1;

SELECT @FolderPathId = PathId, @FolderPageSettingId = PageSettingId
FROM dbo.ModulePath
WHERE ApplicationId = 1 AND deludt IS NULL AND LOWER(PathName) = '/academicsetup';

IF @FolderPathId IS NOT NULL
BEGIN
    UPDATE dbo.ModulePath
    SET PathName = '#', PathLowerName = '#', IsLeafNode = 0, FullPath = 'Academic Setup',
        modifyBy = @ActorSerial, modifyDate = @Now
    WHERE PathId = @FolderPathId;

    UPDATE dbo.PageSetting
    SET IsAdd = 0, IsEdit = 0, IsRead = 0, IsDelete = 0, IsImport = 0, IsExport = 0,
        ModifyBy = @ActorSerial, ModifyDt = @Now
    WHERE PageSettingId = @FolderPageSettingId;
END
ELSE
BEGIN
    INSERT dbo.PageSetting
        (IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport, [Approve 1], [approve 2], UniqueKey, CreatedBy, CreatedDt)
    VALUES (0, 0, 0, 0, 0, 0, 0, 0, NEWID(), @ActorSerial, @Now);
    SET @FolderPageSettingId = CONVERT(INT, SCOPE_IDENTITY());

    INSERT dbo.ModulePath
        (PageSettingId, ApplicationId, HierarchyId, PageName, PageSystemName, PathName, PathLowerName,
         UniqueKey, LastLogNo, IsLeafNode, LabelId, SequenceId, FullPath, IsActive, createDate, createBy)
    VALUES
        (@FolderPageSettingId, 1, NULL, 'Academic Setup', 'fi fi-rr-calendar', '#', '#',
         NEWID(), 0, 0, 3, 4, 'Academic Setup', 1, @Now, @ActorSerial);
    SET @FolderPathId = CONVERT(INT, SCOPE_IDENTITY());
END;

DECLARE @Pages TABLE (PageName VARCHAR(100), PathName VARCHAR(400), PageSystemName VARCHAR(64), SequenceId INT);
INSERT @Pages VALUES
    ('Academic Years', '/AcademicSetup/AcademicYears', 'fi fi-rr-calendar', 1),
    ('Class Sections', '/AcademicSetup/Sections', 'fi fi-rr-folder', 2),
    ('Class Subjects', '/AcademicSetup/ClassSubjects', 'fi fi-rr-book-open-cover', 3);

DECLARE @PageName VARCHAR(100), @PathName VARCHAR(400), @Icon VARCHAR(64), @SequenceId INT, @PathId INT, @PageSettingId INT;
DECLARE academic_page_cursor CURSOR LOCAL FAST_FORWARD FOR SELECT PageName, PathName, PageSystemName, SequenceId FROM @Pages ORDER BY SequenceId;
OPEN academic_page_cursor;
FETCH NEXT FROM academic_page_cursor INTO @PageName, @PathName, @Icon, @SequenceId;

WHILE @@FETCH_STATUS = 0
BEGIN
    SET @PathId = NULL;
    SELECT @PathId = PathId FROM dbo.ModulePath WHERE ApplicationId = 1 AND deludt IS NULL AND LOWER(PathName) = LOWER(@PathName);

    IF @PathId IS NULL
    BEGIN
        INSERT dbo.PageSetting
            (IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport, [Approve 1], [approve 2], UniqueKey, CreatedBy, CreatedDt)
        VALUES (1, 1, 1, 0, 0, 0, 0, 0, NEWID(), @ActorSerial, @Now);
        SET @PageSettingId = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.ModulePath
            (PageSettingId, ApplicationId, HierarchyId, PageName, PageSystemName, PathName, PathLowerName,
             UniqueKey, LastLogNo, IsLeafNode, LabelId, SequenceId, FullPath, IsActive, createDate, createBy)
        VALUES
            (@PageSettingId, 1, @FolderPathId, @PageName, @Icon, @PathName, LOWER(@PathName),
             NEWID(), 0, 1, 3, @SequenceId, CONCAT('Academic Setup >> ', @PageName), 1, @Now, @ActorSerial);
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
      AND NOT EXISTS (SELECT 1 FROM dbo.PageInRole AS existing WHERE existing.UserId = u.slno AND existing.PathId = @PathId AND existing.DesignationId = 0);

    FETCH NEXT FROM academic_page_cursor INTO @PageName, @PathName, @Icon, @SequenceId;
END;

CLOSE academic_page_cursor;
DEALLOCATE academic_page_cursor;
COMMIT TRANSACTION;
GO
