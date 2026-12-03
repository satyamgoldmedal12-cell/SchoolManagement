USE [SchoolManagement];
GO

/*
   Input is tblUsers.slno.
   Returns only readable leaf pages, plus their parent folders.
   Priority: direct user right, copied designation-user right, designation right.
*/
CREATE OR ALTER PROCEDURE dbo.usp_PageInRole_UserMenu
    @IdentityUserId INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @UserSerial INT = @IdentityUserId, @DesignationId INT, @UserExists BIT = 0;

    SELECT @DesignationId = u.DesignationId, @UserExists = 1
    FROM dbo.tblUsers AS u
    WHERE u.slno = @UserSerial
      AND u.IsActive = 1
      AND u.deludt IS NULL;

    IF @UserExists = 0
    BEGIN
        SELECT TOP (0)
            CAST(0 AS INT) AS PathId,
            CAST(0 AS INT) AS HierarchyId,
            CAST(N'' AS NVARCHAR(100)) AS PageName,
            CAST(N'' AS VARCHAR(64)) AS PageSystemName,
            CAST(N'' AS VARCHAR(400)) AS PathName,
            CAST(0 AS BIT) AS IsLeafNode,
            CAST(0 AS BIT) AS CanRead,
            CAST(0 AS BIT) AS CanAdd;
        RETURN;
    END;

    ;WITH AccessibleLeaves AS
    (
        SELECT m.PathId,
               ISNULL(m.HierarchyId, 0) AS HierarchyId,
               m.PageName,
               m.PageSystemName,
               m.PathName,
               m.IsLeafNode,
               m.SequenceId,
               CONVERT(BIT, CASE WHEN setting.IsRead = 1 THEN ISNULL(rights.IsRead, 0) ELSE 0 END) AS CanRead,
               CONVERT(BIT, CASE WHEN setting.IsAdd = 1 THEN ISNULL(rights.IsAdd, 0) ELSE 0 END) AS CanAdd
        FROM dbo.ModulePath AS m
        INNER JOIN dbo.PageSetting AS setting ON setting.PageSettingId = m.PageSettingId
        OUTER APPLY
        (
            SELECT TOP (1) permission.IsRead, permission.IsAdd
            FROM dbo.PageInRole AS permission
            WHERE permission.PathId = m.PathId
              AND
              (
                    (permission.[Type] = 1 AND permission.UserId = @UserSerial AND permission.DesignationId = 0)
                 OR (permission.[Type] = 2 AND permission.UserId = @UserSerial AND permission.DesignationId = @DesignationId)
                 OR (permission.[Type] = 2 AND permission.UserId = 0 AND permission.DesignationId = @DesignationId)
              )
            ORDER BY CASE
                WHEN permission.[Type] = 1 AND permission.UserId = @UserSerial THEN 1
                WHEN permission.[Type] = 2 AND permission.UserId = @UserSerial THEN 2
                ELSE 3
            END
        ) AS rights
        WHERE m.ApplicationId = 1
          AND m.IsActive = 1
          AND m.deludt IS NULL
          AND setting.DeletedDt IS NULL
          AND m.IsLeafNode = 1
    ),
    MenuTree AS
    (
        SELECT PathId, HierarchyId, PageName, PageSystemName, PathName, IsLeafNode, SequenceId, CanRead, CanAdd
        FROM AccessibleLeaves
        WHERE CanRead = 1

        UNION ALL

        SELECT parent.PathId,
               ISNULL(parent.HierarchyId, 0),
               parent.PageName,
               parent.PageSystemName,
               parent.PathName,
               parent.IsLeafNode,
               parent.SequenceId,
               CAST(0 AS BIT),
               CAST(0 AS BIT)
        FROM dbo.ModulePath AS parent
        INNER JOIN MenuTree AS child ON child.HierarchyId = parent.PathId
        INNER JOIN dbo.PageSetting AS setting ON setting.PageSettingId = parent.PageSettingId
        WHERE parent.ApplicationId = 1
          AND parent.IsActive = 1
          AND parent.deludt IS NULL
          AND setting.DeletedDt IS NULL
    )
    SELECT PathId,
           HierarchyId,
           PageName,
           PageSystemName,
           PathName,
           IsLeafNode,
           CONVERT(BIT, MAX(CONVERT(TINYINT, CanRead))) AS CanRead,
           CONVERT(BIT, MAX(CONVERT(TINYINT, CanAdd))) AS CanAdd
    FROM MenuTree
    GROUP BY PathId, HierarchyId, PageName, PageSystemName, PathName, IsLeafNode
    ORDER BY MIN(SequenceId), MIN(PageName), MIN(PathId)
    OPTION (MAXRECURSION 32767);
END;
GO

/*
   Test example
   EXEC dbo.usp_PageInRole_UserMenu 4;
*/
