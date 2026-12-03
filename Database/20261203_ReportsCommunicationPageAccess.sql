/* Reports & Communication: ModulePath, PageSetting, and administrator PageInRole entries. */
IF COL_LENGTH(N'dbo.ModulePath', N'PageSystemName') BETWEEN 1 AND 63
    ALTER TABLE dbo.ModulePath ALTER COLUMN PageSystemName VARCHAR(64) NOT NULL;
GO

SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @ActorSerial INT, @FolderPathId INT, @FolderPageSettingId INT,
        @Now DATETIME2(7) = SYSUTCDATETIME();

SELECT @ActorSerial = MIN(u.slno)
FROM dbo.tblUsers AS u
INNER JOIN dbo.tblUserRoles AS ur ON ur.UserId = u.Id
INNER JOIN dbo.tblRoles AS r ON r.Id = ur.RoleId
WHERE u.IsActive = 1 AND u.deludt IS NULL
  AND r.NormalizedName IN ('ADMIN', 'ADMINISTRATOR', 'SUPER ADMIN');

IF ISNULL(@ActorSerial, 0) <= 0
    THROW 51350, 'No active Administrator user was found.', 1;

SELECT @FolderPathId = PathId, @FolderPageSettingId = PageSettingId
FROM dbo.ModulePath
WHERE ApplicationId = 1 AND deludt IS NULL AND LOWER(PathName) = '/reports';

IF @FolderPathId IS NOT NULL
BEGIN
    UPDATE dbo.ModulePath
    SET PathName = '#', PathLowerName = '#', IsLeafNode = 0, FullPath = 'Reports & Communication',
        modifyBy = @ActorSerial, modifyDate = @Now
    WHERE PathId = @FolderPathId;

    UPDATE dbo.PageSetting
    SET IsAdd = 0, IsEdit = 0, IsRead = 0, IsDelete = 0, IsImport = 0, IsExport = 0,
        ModifyBy = @ActorSerial, ModifyDt = @Now
    WHERE PageSettingId = @FolderPageSettingId;
END
ELSE
BEGIN
    SELECT @FolderPathId = PathId, @FolderPageSettingId = PageSettingId
    FROM dbo.ModulePath
    WHERE ApplicationId = 1 AND deludt IS NULL AND PathName = '#'
      AND PageName = 'Reports & Communication' AND HierarchyId IS NULL;

    IF @FolderPathId IS NULL
    BEGIN
        INSERT dbo.PageSetting
            (IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport, [Approve 1], [approve 2], UniqueKey, CreatedBy, CreatedDt)
        VALUES (0, 0, 0, 0, 0, 0, 0, 0, NEWID(), @ActorSerial, @Now);
        SET @FolderPageSettingId = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.ModulePath
            (PageSettingId, ApplicationId, HierarchyId, PageName, PageSystemName, PathName, PathLowerName,
             UniqueKey, LastLogNo, IsLeafNode, LabelId, SequenceId, FullPath, IsActive, createDate, createBy)
        VALUES
            (@FolderPageSettingId, 1, NULL, 'Reports & Communication', 'fi fi-rr-chart-pie', '#', '#',
             NEWID(), 0, 0, 6, 7, 'Reports & Communication', 1, @Now, @ActorSerial);
        SET @FolderPathId = CONVERT(INT, SCOPE_IDENTITY());
    END;
END;

DECLARE @Pages TABLE (PageName VARCHAR(100), PathName VARCHAR(400), Icon VARCHAR(64), SequenceId INT, CanAdd BIT);
INSERT @Pages VALUES
    ('Report Card', '/Reports/ReportCard', 'fi fi-rr-graduation-cap', 1, 0),
    ('Student / Parent Reports', '/Reports/StudentParentReports', 'fi fi-rr-users', 2, 0),
    ('Email Notifications', '/Reports/Notifications', 'fi fi-rr-envelope', 3, 1);

DECLARE @PageName VARCHAR(100), @PathName VARCHAR(400), @Icon VARCHAR(64), @SequenceId INT, @CanAdd BIT,
        @PathId INT, @PageSettingId INT;
DECLARE page_cursor CURSOR LOCAL FAST_FORWARD FOR SELECT PageName, PathName, Icon, SequenceId, CanAdd FROM @Pages ORDER BY SequenceId;
OPEN page_cursor;
FETCH NEXT FROM page_cursor INTO @PageName, @PathName, @Icon, @SequenceId, @CanAdd;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @PathId = NULL;
    SELECT @PathId = PathId FROM dbo.ModulePath WHERE ApplicationId = 1 AND deludt IS NULL AND LOWER(PathName) = LOWER(@PathName);
    IF @PathId IS NULL
    BEGIN
        INSERT dbo.PageSetting
            (IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport, [Approve 1], [approve 2], UniqueKey, CreatedBy, CreatedDt)
        VALUES (@CanAdd, 0, 1, 0, 0, 0, 0, 0, NEWID(), @ActorSerial, @Now);
        SET @PageSettingId = CONVERT(INT, SCOPE_IDENTITY());
        INSERT dbo.ModulePath
            (PageSettingId, ApplicationId, HierarchyId, PageName, PageSystemName, PathName, PathLowerName,
             UniqueKey, LastLogNo, IsLeafNode, LabelId, SequenceId, FullPath, IsActive, createDate, createBy)
        VALUES
            (@PageSettingId, 1, @FolderPathId, @PageName, @Icon, @PathName, LOWER(@PathName),
             NEWID(), 0, 1, 6, @SequenceId, CONCAT('Reports & Communication >> ', @PageName), 1, @Now, @ActorSerial);
        SET @PathId = CONVERT(INT, SCOPE_IDENTITY());
    END;

    INSERT dbo.PageInRole
        (UserId, PathId, DesignationId, IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport,
         Approve1, Approve2, [Type], UniqueKey, LastLogNo, createby, createdt)
    SELECT DISTINCT u.slno, @PathId, 0, @CanAdd, 0, 1, 0, 0, 0, 0, 0, 1, NEWID(), 0, @ActorSerial, @Now
    FROM dbo.tblUsers u INNER JOIN dbo.tblUserRoles ur ON ur.UserId=u.Id INNER JOIN dbo.tblRoles r ON r.Id=ur.RoleId
    WHERE u.IsActive=1 AND u.deludt IS NULL AND r.NormalizedName IN ('ADMIN','ADMINISTRATOR','SUPER ADMIN')
      AND NOT EXISTS (SELECT 1 FROM dbo.PageInRole x WHERE x.UserId=u.slno AND x.PathId=@PathId AND x.DesignationId=0);
    FETCH NEXT FROM page_cursor INTO @PageName, @PathName, @Icon, @SequenceId, @CanAdd;
END;
CLOSE page_cursor;
DEALLOCATE page_cursor;
COMMIT TRANSACTION;
GO
