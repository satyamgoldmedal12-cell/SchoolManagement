/* Convert Daily Operations into a folder with independent page permissions. */
/* Older databases created PageSystemName as VARCHAR(20); Flaticon icon keys need more space. */
IF COL_LENGTH(N'dbo.ModulePath', N'PageSystemName') BETWEEN 1 AND 63
    ALTER TABLE dbo.ModulePath ALTER COLUMN PageSystemName VARCHAR(64) NOT NULL;
GO

SET XACT_ABORT ON;
BEGIN TRANSACTION;

DECLARE @FolderPathId INT,
        @FolderPageSettingId INT,
        @ActorSerial INT,
        @Now DATETIME2(7) = SYSUTCDATETIME();

SELECT @ActorSerial = MIN(u.slno)
FROM dbo.tblUsers AS u
INNER JOIN dbo.tblUserRoles AS ur ON ur.UserId = u.Id
INNER JOIN dbo.tblRoles AS r ON r.Id = ur.RoleId
WHERE u.IsActive = 1 AND u.deludt IS NULL
  AND r.NormalizedName IN ('ADMIN', 'ADMINISTRATOR', 'SUPER ADMIN');

IF ISNULL(@ActorSerial, 0) <= 0
    THROW 51290, 'No active Administrator user was found.', 1;

SELECT @FolderPathId = PathId, @FolderPageSettingId = PageSettingId
FROM dbo.ModulePath
WHERE ApplicationId = 1 AND deludt IS NULL AND LOWER(PathName) = '/dailyoperations';

IF @FolderPathId IS NOT NULL
BEGIN
    /* The former clickable dashboard becomes a non-clickable parent folder. */
    UPDATE dbo.ModulePath
    SET PathName = '#', PathLowerName = '#', IsLeafNode = 0, FullPath = 'Daily Operations',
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
        (@FolderPageSettingId, 1, NULL, 'Daily Operations', 'fi fi-rr-clipboard-check', '#', '#',
         NEWID(), 0, 0, 4, 5, 'Daily Operations', 1, @Now, @ActorSerial);

    SET @FolderPathId = CONVERT(INT, SCOPE_IDENTITY());
END;

DECLARE @Pages TABLE
(
    PageName VARCHAR(100) NOT NULL,
    PathName VARCHAR(400) NOT NULL,
    PageSystemName VARCHAR(64) NOT NULL,
    SequenceId INT NOT NULL
);

INSERT @Pages (PageName, PathName, PageSystemName, SequenceId)
VALUES
    ('Attendance', '/DailyOperations/Attendance', 'fi fi-rr-clipboard-check', 1),
    ('Homework', '/DailyOperations/Homework', 'fi fi-rr-book-open-cover', 2),
    ('Timetable', '/DailyOperations/Timetable', 'fi fi-rr-calendar-week', 3),
    ('Exams', '/DailyOperations/Exams', 'fi fi-rr-assessment', 4),
    ('Marks', '/DailyOperations/Marks', 'fi fi-rr-chart-histogram', 5);

DECLARE @PageName VARCHAR(100), @PathName VARCHAR(400), @Icon VARCHAR(64), @SequenceId INT,
        @PathId INT, @PageSettingId INT;
DECLARE daily_page_cursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT PageName, PathName, PageSystemName, SequenceId FROM @Pages ORDER BY SequenceId;

OPEN daily_page_cursor;
FETCH NEXT FROM daily_page_cursor INTO @PageName, @PathName, @Icon, @SequenceId;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @PathId = NULL;
    SELECT @PathId = PathId FROM dbo.ModulePath
    WHERE ApplicationId = 1 AND deludt IS NULL AND LOWER(PathName) = LOWER(@PathName);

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
             NEWID(), 0, 1, 4, @SequenceId, CONCAT('Daily Operations >> ', @PageName), 1, @Now, @ActorSerial);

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

    FETCH NEXT FROM daily_page_cursor INTO @PageName, @PathName, @Icon, @SequenceId;
END;

CLOSE daily_page_cursor;
DEALLOCATE daily_page_cursor;
COMMIT TRANSACTION;
GO
