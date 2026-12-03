USE [SchoolManagement];
GO

/*
   Designation inheritance
   - Type 2 saves are copied to active users in that designation as inherited Type 1 rows.
   - A Type 1 save turns that row into a direct user override.
   - Matching Identity roles receive rows in PageInRoleRole.
   - Role rights are applied to every active user who has that Identity role.
*/

IF COL_LENGTH(N'dbo.PageInRole', N'IsInherited') IS NULL
    ALTER TABLE dbo.PageInRole ADD IsInherited BIT NOT NULL
        CONSTRAINT DF_PageInRole_IsInherited DEFAULT (0);
GO

IF COL_LENGTH(N'dbo.PageInRole', N'SourceDesignationId') IS NULL
    ALTER TABLE dbo.PageInRole ADD SourceDesignationId INT NULL;
GO

IF OBJECT_ID(N'dbo.PageInRoleRole', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.PageInRoleRole
    (
        RoleId NVARCHAR(450) NOT NULL,
        PathId INT NOT NULL,
        SourceDesignationId INT NOT NULL,
        IsAdd BIT NOT NULL CONSTRAINT DF_PageInRoleRole_IsAdd DEFAULT (0),
        IsEdit BIT NOT NULL CONSTRAINT DF_PageInRoleRole_IsEdit DEFAULT (0),
        IsRead BIT NOT NULL CONSTRAINT DF_PageInRoleRole_IsRead DEFAULT (0),
        IsDelete BIT NOT NULL CONSTRAINT DF_PageInRoleRole_IsDelete DEFAULT (0),
        IsImport BIT NOT NULL CONSTRAINT DF_PageInRoleRole_IsImport DEFAULT (0),
        IsExport BIT NOT NULL CONSTRAINT DF_PageInRoleRole_IsExport DEFAULT (0),
        Approve1 BIT NOT NULL CONSTRAINT DF_PageInRoleRole_Approve1 DEFAULT (0),
        Approve2 BIT NOT NULL CONSTRAINT DF_PageInRoleRole_Approve2 DEFAULT (0),
        RowVersion ROWVERSION NOT NULL,
        UniqueKey UNIQUEIDENTIFIER NOT NULL CONSTRAINT DF_PageInRoleRole_UniqueKey DEFAULT (NEWID()),
        LastLogNo BIGINT NOT NULL CONSTRAINT DF_PageInRoleRole_LastLogNo DEFAULT (0),
        createby INT NULL,
        createdt DATETIME NOT NULL CONSTRAINT DF_PageInRoleRole_createdt DEFAULT (GETUTCDATE()),
        Lmodifyby INT NULL,
        Lmodifydt DATETIME NULL,
        CONSTRAINT PK_PageInRoleRole PRIMARY KEY (RoleId, PathId, SourceDesignationId),
        CONSTRAINT FK_PageInRoleRole_Role FOREIGN KEY (RoleId) REFERENCES dbo.tblRoles(Id),
        CONSTRAINT FK_PageInRoleRole_Path FOREIGN KEY (PathId) REFERENCES dbo.ModulePath(PathId)
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_PageInRole_Save
    @Type INT,
    @TargetId INT,
    @PathId INT,
    @RowVersion VARCHAR(16),
    @IsAdd BIT,
    @IsEdit BIT,
    @IsRead BIT,
    @IsDelete BIT,
    @IsImport BIT,
    @IsExport BIT,
    @Approve1 BIT,
    @Approve2 BIT,
    @ActorId NVARCHAR(450),
    @SessionId UNIQUEIDENTIFIER = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @Type NOT IN (1, 2) OR @TargetId <= 0
        THROW 51040, 'Choose a valid user or designation.', 1;

    DECLARE @UserId INT = CASE WHEN @Type = 1 THEN @TargetId ELSE 0 END,
            @DesignationId INT = CASE WHEN @Type = 2 THEN @TargetId ELSE 0 END,
            @ActorSerial INT, @PageSettingId INT, @CurrentVersion BINARY(8), @CurrentType INT,
            @LastLogNo BIGINT = 0, @Now DATETIME = GETUTCDATE();
    DECLARE @ExpectedVersion BINARY(8) = TRY_CONVERT(BINARY(8), @RowVersion, 2);
    DECLARE @Saved TABLE ([RowVersion] BINARY(8));
    DECLARE @DesignationUsers TABLE (UserId INT NOT NULL PRIMARY KEY);
    DECLARE @RoleIds TABLE (RoleId NVARCHAR(450) NOT NULL PRIMARY KEY);

    BEGIN TRANSACTION;

    SELECT @ActorSerial = slno
    FROM dbo.tblUsers WITH (HOLDLOCK)
    WHERE Id = @ActorId AND IsActive = 1 AND deludt IS NULL;

    IF ISNULL(@ActorSerial, 0) <= 0
        THROW 51040, 'The signed-in user does not have a valid serial number.', 1;

    IF (@Type = 1 AND NOT EXISTS
        (SELECT 1 FROM dbo.tblUsers WITH (HOLDLOCK)
         WHERE slno = @UserId AND IsActive = 1 AND deludt IS NULL))
       OR (@Type = 2 AND
           ((COL_LENGTH(N'dbo.PageInRole', N'DesignationId') = 1 AND @DesignationId > 255)
            OR NOT EXISTS
               (SELECT 1 FROM dbo.tblDesignations WITH (HOLDLOCK)
                WHERE DesignationId = @DesignationId AND IsActive = 1 AND deludt IS NULL)))
        THROW 51040, 'The selected user or designation is unavailable.', 1;

    SELECT @PageSettingId = m.PageSettingId
    FROM dbo.ModulePath AS m WITH (HOLDLOCK)
    INNER JOIN dbo.PageSetting AS p WITH (HOLDLOCK) ON p.PageSettingId = m.PageSettingId
    WHERE m.PathId = @PathId AND m.ApplicationId = 1 AND m.IsActive = 1
      AND m.IsLeafNode = 1 AND m.deludt IS NULL AND p.DeletedDt IS NULL;

    IF @PageSettingId IS NULL
        THROW 51041, 'The selected page is unavailable or is a folder.', 1;

    IF EXISTS
    (
        SELECT 1 FROM dbo.PageSetting
        WHERE PageSettingId = @PageSettingId
          AND ((@IsAdd = 1 AND IsAdd = 0) OR (@IsEdit = 1 AND IsEdit = 0)
            OR (@IsRead = 1 AND IsRead = 0) OR (@IsDelete = 1 AND IsDelete = 0)
            OR (@IsImport = 1 AND IsImport = 0) OR (@IsExport = 1 AND IsExport = 0)
            OR (@Approve1 = 1 AND ISNULL([Approve 1], 0) = 0)
            OR (@Approve2 = 1 AND ISNULL([approve 2], 0) = 0))
    )
        THROW 51042, 'One or more rights are disabled in Page Setting. Search again before editing.', 1;

    SELECT @CurrentVersion = [RowVersion], @CurrentType = [Type]
    FROM dbo.PageInRole WITH (UPDLOCK, HOLDLOCK)
    WHERE UserId = @UserId AND PathId = @PathId AND DesignationId = @DesignationId;

    IF (@RowVersion IS NOT NULL AND (@ExpectedVersion IS NULL OR LEN(@RowVersion) <> 16))
       OR (@CurrentVersion IS NULL AND @RowVersion IS NOT NULL)
       OR (@CurrentVersion IS NOT NULL AND
          (@ExpectedVersion IS NULL OR @CurrentVersion <> @ExpectedVersion OR @CurrentType <> @Type))
        THROW 51043, 'These rights changed after the search. Refresh the page and try again.', 1;

    SELECT @LastLogNo = Id
    FROM dbo.tblUserLoginHistory
    WHERE SessionId = @SessionId AND UserId = @ActorId;

    IF @CurrentVersion IS NULL
    BEGIN
        INSERT dbo.PageInRole
        (
            UserId, PathId, DesignationId, IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport,
            Approve1, Approve2, [Type], UniqueKey, LastLogNo, createby, createdt, IsInherited, SourceDesignationId
        )
        OUTPUT INSERTED.[RowVersion] INTO @Saved
        VALUES
        (
            @UserId, @PathId, @DesignationId, @IsAdd, @IsEdit, @IsRead, @IsDelete, @IsImport, @IsExport,
            @Approve1, @Approve2, @Type, NEWID(), @LastLogNo, @ActorSerial, @Now,
            0, NULL
        );
    END
    ELSE
    BEGIN
        UPDATE dbo.PageInRole
        SET IsAdd = @IsAdd, IsEdit = @IsEdit, IsRead = @IsRead, IsDelete = @IsDelete,
            IsImport = @IsImport, IsExport = @IsExport, Approve1 = @Approve1, Approve2 = @Approve2,
            LastLogNo = @LastLogNo, Lmodifyby = @ActorSerial, Lmodifydt = @Now,
            IsInherited = CASE WHEN @Type = 1 THEN 0 ELSE IsInherited END,
            SourceDesignationId = CASE WHEN @Type = 1 THEN NULL ELSE SourceDesignationId END
        OUTPUT INSERTED.[RowVersion] INTO @Saved
        WHERE UserId = @UserId AND PathId = @PathId AND DesignationId = @DesignationId;
    END;

    IF @Type = 2
    BEGIN
        INSERT @DesignationUsers(UserId)
        SELECT slno
        FROM dbo.tblUsers WITH (UPDLOCK, HOLDLOCK)
        WHERE DesignationId = @DesignationId AND IsActive = 1 AND deludt IS NULL;

        /* Update only inherited copies. A direct user right is never overwritten. */
        UPDATE userRight
        SET IsAdd = @IsAdd, IsEdit = @IsEdit, IsRead = @IsRead, IsDelete = @IsDelete,
            IsImport = @IsImport, IsExport = @IsExport, Approve1 = @Approve1, Approve2 = @Approve2,
            LastLogNo = @LastLogNo, Lmodifyby = @ActorSerial, Lmodifydt = @Now
        FROM dbo.PageInRole userRight
        INNER JOIN @DesignationUsers users ON users.UserId = userRight.UserId
        WHERE userRight.[Type] = 1 AND userRight.PathId = @PathId AND userRight.DesignationId = 0
          AND userRight.IsInherited = 1 AND userRight.SourceDesignationId = @DesignationId;

        INSERT dbo.PageInRole
        (
            UserId, PathId, DesignationId, IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport,
            Approve1, Approve2, [Type], UniqueKey, LastLogNo, createby, createdt, IsInherited, SourceDesignationId
        )
        SELECT users.UserId, @PathId, 0, @IsAdd, @IsEdit, @IsRead, @IsDelete, @IsImport, @IsExport,
               @Approve1, @Approve2, 1, NEWID(), @LastLogNo, @ActorSerial, @Now, 1, @DesignationId
        FROM @DesignationUsers users
        WHERE NOT EXISTS
        (
            SELECT 1 FROM dbo.PageInRole existingRight WITH (UPDLOCK, HOLDLOCK)
            WHERE existingRight.UserId = users.UserId AND existingRight.PathId = @PathId
              AND existingRight.DesignationId = 0
        );

        /* Distinct Identity roles used by the designation receive their own inherited row. */
        INSERT @RoleIds(RoleId)
        SELECT DISTINCT userRole.RoleId
        FROM dbo.tblUserRoles userRole
        INNER JOIN dbo.tblUsers users ON users.Id = userRole.UserId
        INNER JOIN @DesignationUsers selectedUser ON selectedUser.UserId = users.slno
        INNER JOIN dbo.tblRoles roles ON roles.Id = userRole.RoleId AND roles.deludt IS NULL;

        UPDATE roleRight
        SET IsAdd = @IsAdd, IsEdit = @IsEdit, IsRead = @IsRead, IsDelete = @IsDelete,
            IsImport = @IsImport, IsExport = @IsExport, Approve1 = @Approve1, Approve2 = @Approve2,
            LastLogNo = @LastLogNo, Lmodifyby = @ActorSerial, Lmodifydt = @Now
        FROM dbo.PageInRoleRole roleRight
        INNER JOIN @RoleIds roles ON roles.RoleId = roleRight.RoleId
        WHERE roleRight.PathId = @PathId AND roleRight.SourceDesignationId = @DesignationId;

        INSERT dbo.PageInRoleRole
        (
            RoleId, PathId, SourceDesignationId, IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport,
            Approve1, Approve2, UniqueKey, LastLogNo, createby, createdt
        )
        SELECT roles.RoleId, @PathId, @DesignationId, @IsAdd, @IsEdit, @IsRead, @IsDelete, @IsImport, @IsExport,
               @Approve1, @Approve2, NEWID(), @LastLogNo, @ActorSerial, @Now
        FROM @RoleIds roles
        WHERE NOT EXISTS
        (
            SELECT 1 FROM dbo.PageInRoleRole existingRight WITH (UPDLOCK, HOLDLOCK)
            WHERE existingRight.RoleId = roles.RoleId AND existingRight.PathId = @PathId
              AND existingRight.SourceDesignationId = @DesignationId
        );
    END;

    COMMIT TRANSACTION;
    SELECT CONVERT(VARCHAR(16), [RowVersion], 2) AS [RowVersion] FROM @Saved;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_PageInRole_UserMenu
    @IdentityUserId NVARCHAR(450)
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH RoleRights AS
    (
        SELECT userRole.UserId, roleRight.PathId,
               CONVERT(BIT, MAX(CONVERT(TINYINT, roleRight.IsRead))) AS IsRead,
               CONVERT(BIT, MAX(CONVERT(TINYINT, roleRight.IsAdd))) AS IsAdd
        FROM dbo.tblUserRoles userRole
        INNER JOIN dbo.PageInRoleRole roleRight ON roleRight.RoleId = userRole.RoleId
        GROUP BY userRole.UserId, roleRight.PathId
    )
    SELECT m.PathId, ISNULL(m.HierarchyId, 0) AS HierarchyId, m.PageName,
           m.PageSystemName, m.PathName, m.IsLeafNode,
           CONVERT(BIT, CASE WHEN m.IsLeafNode = 1 AND p.IsRead = 1
               THEN COALESCE(directUserRight.IsRead, roleRight.IsRead, inheritedUserRight.IsRead, designationRight.IsRead, 0)
               ELSE 0 END) AS CanRead,
           CONVERT(BIT, CASE WHEN m.IsLeafNode = 1 AND p.IsAdd = 1
               THEN COALESCE(directUserRight.IsAdd, roleRight.IsAdd, inheritedUserRight.IsAdd, designationRight.IsAdd, 0)
               ELSE 0 END) AS CanAdd
    FROM dbo.tblUsers u
    CROSS JOIN dbo.ModulePath m
    INNER JOIN dbo.PageSetting p ON p.PageSettingId = m.PageSettingId
    LEFT JOIN dbo.tblDesignations d ON d.DesignationId = u.DesignationId AND d.IsActive = 1 AND d.deludt IS NULL
    LEFT JOIN dbo.PageInRole directUserRight ON directUserRight.PathId = m.PathId
        AND directUserRight.[Type] = 1 AND directUserRight.UserId = u.slno AND directUserRight.DesignationId = 0
        AND directUserRight.IsInherited = 0
    LEFT JOIN dbo.PageInRole inheritedUserRight ON inheritedUserRight.PathId = m.PathId
        AND inheritedUserRight.[Type] = 1 AND inheritedUserRight.UserId = u.slno AND inheritedUserRight.DesignationId = 0
        AND inheritedUserRight.IsInherited = 1 AND inheritedUserRight.SourceDesignationId = u.DesignationId
    LEFT JOIN RoleRights roleRight ON roleRight.UserId = u.Id AND roleRight.PathId = m.PathId
    LEFT JOIN dbo.PageInRole designationRight ON designationRight.PathId = m.PathId
        AND designationRight.[Type] = 2 AND designationRight.UserId = 0 AND designationRight.DesignationId = d.DesignationId
    WHERE u.Id = @IdentityUserId AND u.IsActive = 1 AND u.deludt IS NULL
      AND m.ApplicationId = 1 AND m.IsActive = 1 AND m.deludt IS NULL AND p.DeletedDt IS NULL
    ORDER BY m.SequenceId, m.PageName, m.PathId;
END;
GO
