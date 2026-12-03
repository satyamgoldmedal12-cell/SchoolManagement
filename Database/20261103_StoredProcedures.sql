-- School Management: application stored procedures (20).
-- Run this complete file in SSMS against your existing SchoolManagement database,
-- then restart the updated application. GO is an SSMS/sqlcmd batch separator.
-- Re-runnable: CREATE OR ALTER preserves existing procedure permissions.
-- This script creates/updates procedures only; it does not execute them or change table data.
-- Existing user, role, designation and login-history tables/columns must already exist.
USE [SchoolManagement];
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Users_List
    @Search NVARCHAR(MAX) = NULL,
    @Offset INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        u.Id, u.FullName, u.Email, u.PhoneNumber,
        d.DesignationName, r.Name AS RoleName,
        u.IsActive, u.MustChangePassword, u.LastLoginAt,
        u.InvitationSentAt, u.PasswordSetAt, u.RowVersion
    FROM dbo.tblUsers u
    LEFT JOIN dbo.tblDesignations d ON d.DesignationId = u.designationid
    LEFT JOIN dbo.tblRoles r ON r.Id = d.Roleid
    WHERE u.deludt IS NULL
        AND (
            @Search IS NULL
            OR CHARINDEX(@Search, u.FullName) > 0
            OR CHARINDEX(@Search, u.Email) > 0
        )
    ORDER BY u.FullName, u.Id
    OFFSET @Offset ROWS FETCH NEXT 51 ROWS ONLY;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Designations_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        d.DesignationId, d.DesignationName,
        r.Name AS RoleName, d.IsActive
    FROM dbo.tblDesignations d
    JOIN dbo.tblRoles r ON r.Id = d.Roleid
    WHERE d.deludt IS NULL
    ORDER BY d.DesignationName
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Roles_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, Name, CreatedAt
    FROM dbo.tblRoles
    WHERE deludt IS NULL
    ORDER BY Name
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Designations_Options
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        CONVERT(nvarchar(12), d.DesignationId) AS Id,
        d.DesignationName + N' (' + r.Name + N')' AS Name
    FROM dbo.tblDesignations d
    JOIN dbo.tblRoles r ON r.Id = d.Roleid
    WHERE d.IsActive = 1
        AND d.deludt IS NULL
        AND r.deludt IS NULL
    ORDER BY d.DesignationName
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Designations_Find
    @id INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        d.DesignationId AS Id,
        d.DesignationName AS Name,
        d.Roleid AS RoleId,
        r.Name AS RoleName,
        CAST(CASE
            WHEN d.IsActive = 1 AND d.deludt IS NULL AND r.deludt IS NULL THEN 1
            ELSE 0
        END AS bit) AS IsActive
    FROM dbo.tblDesignations d
    JOIN dbo.tblRoles r ON r.Id = d.Roleid
    WHERE d.DesignationId = @id
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Users_Find
    @id NVARCHAR(450)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id, FullName, Email, IsActive, MustChangePassword
    FROM dbo.tblUsers
    WHERE Id = @id AND deludt IS NULL
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Users_MarkEmailSent
    @id NVARCHAR(450),
    @actorId NVARCHAR(450) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblUsers
    SET InvitationSentAt = SYSUTCDATETIME(),
        Lmodifydt = SYSUTCDATETIME(),
        Lmodifyby = @actorId
    WHERE Id = @id
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Users_SetActive
    @id NVARCHAR(450),
    @active BIT,
    @rowVersion VARBINARY(MAX),
    @actorId NVARCHAR(450),
    @stamp NVARCHAR(450),
    @concurrency NVARCHAR(450)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblUsers
    SET IsActive = @active,
        SecurityStamp = @stamp,
        ConcurrencyStamp = @concurrency,
        Lmodifydt = SYSUTCDATETIME(),
        Lmodifyby = @actorId
    WHERE Id = @id AND RowVersion = @rowVersion AND deludt IS NULL
    SELECT CAST(@@ROWCOUNT AS INT);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Designations_Create
    @name NVARCHAR(100),
    @roleId NVARCHAR(450),
    @actorId NVARCHAR(450)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblDesignations (DesignationName, Roleid, IsActive, CreatedBy, CreatedAt)
    SELECT @name, @roleId, 1, @actorId, SYSUTCDATETIME()
    WHERE EXISTS (
        SELECT 1 FROM dbo.tblRoles WHERE Id = @roleId AND deludt IS NULL
    );
    SELECT CAST(@@ROWCOUNT AS int);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LoginHistory_Create
    @SessionId UNIQUEIDENTIFIER,
    @UserId NVARCHAR(450),
    @LoginAtUtc DATETIME2(7),
    @LastSeenAtUtc DATETIME2(7),
    @ExpiresAtUtc DATETIME2(7),
    @LogoutAtUtc DATETIME2(7) = NULL,
    @EndedAtUtc DATETIME2(7) = NULL,
    @EndReason NVARCHAR(32) = NULL,
    @IpAddress NVARCHAR(45) = NULL,
    @UserAgent NVARCHAR(512) = NULL,
    @DeviceId UNIQUEIDENTIFIER = NULL,
    @DeviceName NVARCHAR(100) = NULL,
    @OperatingSystem NVARCHAR(100) = NULL,
    @Browser NVARCHAR(100) = NULL,
    @DeviceType NVARCHAR(20) = NULL,
    @TimeZone NVARCHAR(100) = NULL,
    @LocationSource NVARCHAR(32) = NULL,
    @LocationStatus NVARCHAR(32) = NULL,
    @Latitude DECIMAL(9,6) = NULL,
    @Longitude DECIMAL(9,6) = NULL,
    @LocationAccuracyMeters DECIMAL(10,2) = NULL,
    @LocationCapturedAtUtc DATETIME2(7) = NULL,
    @AreaName NVARCHAR(200) = NULL,
    @AreaRegion NVARCHAR(100) = NULL,
    @AreaCountry NVARCHAR(100) = NULL,
    @AreaSource NVARCHAR(32) = NULL,
    @AreaGeoNamesId INT = NULL,
    @AreaDistanceKm DECIMAL(8,3) = NULL,
    @GeoLocation NVARCHAR(1000) = NULL,
    @DeviceFormFactor NVARCHAR(20) = NULL,
    @LocationResponse NVARCHAR(MAX) = NULL,
    @GeocodingProvider NVARCHAR(32) = NULL,
    @GeocodingStatus NVARCHAR(32) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblUserLoginHistory (
        SessionId, UserId, LoginAtUtc, LastSeenAtUtc, ExpiresAtUtc,
        LogoutAtUtc, EndedAtUtc, EndReason, IpAddress, UserAgent,
        DeviceId, DeviceName, OperatingSystem, Browser, DeviceType, TimeZone,
        LocationSource, LocationStatus, Latitude, Longitude,
        LocationAccuracyMeters, LocationCapturedAtUtc,
        AreaName, AreaRegion, AreaCountry, AreaSource, AreaGeoNamesId, AreaDistanceKm,
        GeoLocation, DeviceFormFactor, LocationResponse, GeocodingProvider, GeocodingStatus)
    OUTPUT INSERTED.Id
    VALUES (
        @SessionId, @UserId, @LoginAtUtc, @LastSeenAtUtc, @ExpiresAtUtc,
        @LogoutAtUtc, @EndedAtUtc, @EndReason, @IpAddress, @UserAgent,
        @DeviceId, @DeviceName, @OperatingSystem, @Browser, @DeviceType, @TimeZone,
        @LocationSource, @LocationStatus, @Latitude, @Longitude,
        @LocationAccuracyMeters, @LocationCapturedAtUtc,
        @AreaName, @AreaRegion, @AreaCountry, @AreaSource, @AreaGeoNamesId, @AreaDistanceKm,
        @GeoLocation, @DeviceFormFactor, @LocationResponse, @GeocodingProvider, @GeocodingStatus);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LoginHistory_Touch
    @sessionId UNIQUEIDENTIFIER,
    @userId NVARCHAR(450),
    @seenAtUtc DATETIME2(7),
    @expiresAtUtc DATETIME2(7)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblUserLoginHistory
    SET LastSeenAtUtc = CASE WHEN LastSeenAtUtc < @seenAtUtc THEN @seenAtUtc ELSE LastSeenAtUtc END,
        ExpiresAtUtc = CASE WHEN ExpiresAtUtc < @expiresAtUtc THEN @expiresAtUtc ELSE ExpiresAtUtc END
    WHERE SessionId = @sessionId AND UserId = @userId
        AND EndedAtUtc IS NULL AND ExpiresAtUtc > @seenAtUtc;
    SELECT CAST(@@ROWCOUNT AS INT);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LoginHistory_EndSession
    @sessionId UNIQUEIDENTIFIER,
    @userId NVARCHAR(450),
    @reason NVARCHAR(32),
    @endedAtUtc DATETIME2(7),
    @logoutAtUtc DATETIME2(7) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblUserLoginHistory
    SET EndedAtUtc = @endedAtUtc, LogoutAtUtc = @logoutAtUtc, EndReason = @reason
    WHERE SessionId = @sessionId AND UserId = @userId AND EndedAtUtc IS NULL;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LoginHistory_EndUserSessions
    @userId NVARCHAR(450),
    @reason NVARCHAR(32),
    @endedAtUtc DATETIME2(7)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblUserLoginHistory
    SET EndedAtUtc = @endedAtUtc, EndReason = @reason
    WHERE UserId = @userId AND EndedAtUtc IS NULL;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LoginHistory_CloseExpired
    @reason NVARCHAR(32),
    @nowUtc DATETIME2(7)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblUserLoginHistory
    SET EndedAtUtc = ExpiresAtUtc, EndReason = @reason
    WHERE EndedAtUtc IS NULL AND ExpiresAtUtc <= @nowUtc;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_LoginHistory_List
    @search NVARCHAR(MAX) = NULL,
    @offset INT = 0
AS
BEGIN
    SET NOCOUNT ON;
    SELECT h.Id, u.FullName, COALESCE(u.Email, N'') AS Email,
        h.LoginAtUtc, h.LastSeenAtUtc, h.ExpiresAtUtc, h.LogoutAtUtc, h.EndedAtUtc,
        h.EndReason, h.IpAddress, h.UserAgent, h.DeviceId, h.DeviceName,
        h.OperatingSystem, h.Browser, h.DeviceType, h.TimeZone,
        h.LocationSource, h.LocationStatus, h.Latitude, h.Longitude,
        h.LocationAccuracyMeters, h.LocationCapturedAtUtc,
        h.AreaName, h.AreaRegion, h.AreaCountry, h.AreaSource, h.AreaGeoNamesId, h.AreaDistanceKm,
        h.GeoLocation, h.DeviceFormFactor, h.LocationResponse, h.GeocodingProvider, h.GeocodingStatus
    FROM dbo.tblUserLoginHistory h
    JOIN dbo.tblUsers u ON u.Id = h.UserId
    WHERE @search IS NULL OR CHARINDEX(@search, u.FullName) > 0 OR CHARINDEX(@search, u.Email) > 0
    ORDER BY h.LoginAtUtc DESC, h.Id DESC
    OFFSET @offset ROWS FETCH NEXT 51 ROWS ONLY;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Designations_IsActive
    @id INT,
    @roleId NVARCHAR(450)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(CASE WHEN EXISTS (
        SELECT 1 FROM dbo.tblDesignations d
        JOIN dbo.tblRoles r ON r.Id = d.Roleid
        WHERE d.DesignationId = @id AND d.Roleid = @roleId
            AND d.IsActive = 1 AND d.deludt IS NULL AND r.deludt IS NULL
    ) THEN 1 ELSE 0 END AS bit);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Users_UpdateLastLogin
    @id NVARCHAR(450),
    @loginAtUtc DATETIME2(7)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblUsers SET LastLoginAt = @loginAtUtc WHERE Id = @id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Administration_Exists
    @name NVARCHAR(256)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(CASE WHEN EXISTS (
        SELECT 1 FROM dbo.tblUserRoles membership
        JOIN dbo.tblRoles role ON role.Id = membership.RoleId
        WHERE role.NormalizedName = @name
    ) THEN 1 ELSE 0 END AS bit);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Administration_FindDesignation
    @name NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT DesignationId, DesignationName, Roleid AS RoleId, IsActive, deludt AS DeletedAt
    FROM dbo.tblDesignations WHERE DesignationName = @name;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Administration_CreateDesignation
    @name NVARCHAR(100),
    @roleId NVARCHAR(450)
AS
BEGIN
    SET NOCOUNT ON;
        INSERT INTO dbo.tblDesignations (DesignationName, Roleid, IsActive, CreatedAt)
        OUTPUT INSERTED.DesignationId
        VALUES (@name, @roleId, 1, SYSUTCDATETIME());
END;
GO
