-- SchoolManagement: create or upgrade the supplied user/role/designation tables.

-- Existing rows and password hashes are retained. Invalid references or duplicates abort the transaction.

SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
IF DB_ID(N'SchoolManagement') IS NULL EXEC(N'CREATE DATABASE [SchoolManagement]');
GO
USE [SchoolManagement];
GO
SET XACT_ABORT ON;
BEGIN TRY
BEGIN TRANSACTION;

EXEC(N'IF OBJECT_ID(N''dbo.tblRoles'', N''U'') IS NULL BEGIN
CREATE TABLE [tblRoles] (
    [Id] nvarchar(450) NOT NULL,
    [Createdby] nvarchar(450) NULL,
    [CreatedAt] datetime2(3) NOT NULL DEFAULT (SYSUTCDATETIME()),
    [Lmodifyby] nvarchar(450) NULL,
    [Lmodifydt] datetime2(3) NULL,
    [deluid] nvarchar(450) NULL,
    [deludt] datetime2(3) NULL,
    [Name] nvarchar(256) NULL,
    [NormalizedName] nvarchar(256) NULL,
    [ConcurrencyStamp] nvarchar(max) NULL,
    CONSTRAINT [PK_tblRoles] PRIMARY KEY ([Id])
);
END;');

EXEC(N'IF OBJECT_ID(N''dbo.tblDesignations'', N''U'') IS NULL BEGIN
CREATE TABLE [tblDesignations] (
    [DesignationId] int NOT NULL IDENTITY,
    [DesignationName] nvarchar(100) NOT NULL,
    [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
    [Roleid] nvarchar(450) NOT NULL,
    [CreatedAt] datetime2(3) NOT NULL DEFAULT (SYSUTCDATETIME()),
    [CreatedBy] nvarchar(450) NULL,
    [ModifiedAt] datetime2(3) NULL,
    [ModifiedBy] nvarchar(450) NULL,
    [deluid] nvarchar(450) NULL,
    [deludt] datetime2(3) NULL,
    [RowVersion] rowversion NOT NULL,
    CONSTRAINT [PK_tblDesignations] PRIMARY KEY ([DesignationId]),
    CONSTRAINT [FK_tblDesignations_tblRoles_Roleid] FOREIGN KEY ([Roleid]) REFERENCES [tblRoles] ([Id]) ON DELETE NO ACTION
);
END;');

EXEC(N'IF OBJECT_ID(N''dbo.tblRoleClaims'', N''U'') IS NULL BEGIN
CREATE TABLE [tblRoleClaims] (
    [Id] int NOT NULL IDENTITY,
    [RoleId] nvarchar(450) NOT NULL,
    [ClaimType] nvarchar(max) NULL,
    [ClaimValue] nvarchar(max) NULL,
    CONSTRAINT [PK_tblRoleClaims] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_tblRoleClaims_tblRoles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [tblRoles] ([Id]) ON DELETE CASCADE
);
END;');

EXEC(N'IF OBJECT_ID(N''dbo.tblUsers'', N''U'') IS NULL BEGIN
CREATE TABLE [tblUsers] (
    [Id] nvarchar(450) NOT NULL,
    [FullName] nvarchar(150) NOT NULL,
    [designationid] int NULL,
    [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
    [Createdby] nvarchar(450) NULL,
    [CreatedAt] datetime2(3) NOT NULL DEFAULT (SYSUTCDATETIME()),
    [Lmodifyby] nvarchar(450) NULL,
    [Lmodifydt] datetime2(3) NULL,
    [deluid] nvarchar(450) NULL,
    [deludt] datetime2(3) NULL,
    [LastLoginAt] datetime2(3) NULL,
    [InvitationSentAt] datetime2(3) NULL,
    [PasswordSetAt] datetime2(3) NULL,
    [RowVersion] rowversion NOT NULL,
    [UserName] nvarchar(256) NULL,
    [NormalizedUserName] nvarchar(256) NULL,
    [Email] nvarchar(256) NULL,
    [NormalizedEmail] nvarchar(256) NULL,
    [EmailConfirmed] bit NOT NULL,
    [PasswordHash] nvarchar(max) NULL,
    [SecurityStamp] nvarchar(max) NULL,
    [ConcurrencyStamp] nvarchar(max) NULL,
    [PhoneNumber] nvarchar(max) NULL,
    [PhoneNumberConfirmed] bit NOT NULL,
    [TwoFactorEnabled] bit NOT NULL,
    [LockoutEnd] datetimeoffset NULL,
    [LockoutEnabled] bit NOT NULL,
    [AccessFailedCount] int NOT NULL,
    CONSTRAINT [PK_tblUsers] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_tblUsers_tblDesignations_designationid] FOREIGN KEY ([designationid]) REFERENCES [tblDesignations] ([DesignationId]) ON DELETE NO ACTION
);
END;');

EXEC(N'IF OBJECT_ID(N''dbo.tblUserClaims'', N''U'') IS NULL BEGIN
CREATE TABLE [tblUserClaims] (
    [Id] int NOT NULL IDENTITY,
    [UserId] nvarchar(450) NOT NULL,
    [ClaimType] nvarchar(max) NULL,
    [ClaimValue] nvarchar(max) NULL,
    CONSTRAINT [PK_tblUserClaims] PRIMARY KEY ([Id]),
    CONSTRAINT [FK_tblUserClaims_tblUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [tblUsers] ([Id]) ON DELETE CASCADE
);
END;');

EXEC(N'IF OBJECT_ID(N''dbo.tblUserLogins'', N''U'') IS NULL BEGIN
CREATE TABLE [tblUserLogins] (
    [LoginProvider] nvarchar(450) NOT NULL,
    [ProviderKey] nvarchar(450) NOT NULL,
    [ProviderDisplayName] nvarchar(max) NULL,
    [UserId] nvarchar(450) NOT NULL,
    CONSTRAINT [PK_tblUserLogins] PRIMARY KEY ([LoginProvider], [ProviderKey]),
    CONSTRAINT [FK_tblUserLogins_tblUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [tblUsers] ([Id]) ON DELETE CASCADE
);
END;');

EXEC(N'IF OBJECT_ID(N''dbo.tblUserRoles'', N''U'') IS NULL BEGIN
CREATE TABLE [tblUserRoles] (
    [UserId] nvarchar(450) NOT NULL,
    [RoleId] nvarchar(450) NOT NULL,
    CONSTRAINT [PK_tblUserRoles] PRIMARY KEY ([UserId], [RoleId]),
    CONSTRAINT [FK_tblUserRoles_tblRoles_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [tblRoles] ([Id]) ON DELETE CASCADE,
    CONSTRAINT [FK_tblUserRoles_tblUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [tblUsers] ([Id]) ON DELETE CASCADE
);
END;');

EXEC(N'IF OBJECT_ID(N''dbo.tblUserTokens'', N''U'') IS NULL BEGIN
CREATE TABLE [tblUserTokens] (
    [UserId] nvarchar(450) NOT NULL,
    [LoginProvider] nvarchar(450) NOT NULL,
    [Name] nvarchar(450) NOT NULL,
    [Value] nvarchar(max) NULL,
    CONSTRAINT [PK_tblUserTokens] PRIMARY KEY ([UserId], [LoginProvider], [Name]),
    CONSTRAINT [FK_tblUserTokens_tblUsers_UserId] FOREIGN KEY ([UserId]) REFERENCES [tblUsers] ([Id]) ON DELETE CASCADE
);
END;');

EXEC(N'IF COL_LENGTH(''dbo.tblUsers'', ''EmailConfirmed'') IS NULL
    ALTER TABLE dbo.tblUsers ADD EmailConfirmed BIT NOT NULL CONSTRAINT DF_tblUsers_EmailConfirmed DEFAULT(0);
IF COL_LENGTH(''dbo.tblUsers'', ''PhoneNumberConfirmed'') IS NULL
    ALTER TABLE dbo.tblUsers ADD PhoneNumberConfirmed BIT NOT NULL CONSTRAINT DF_tblUsers_PhoneNumberConfirmed DEFAULT(0);
IF COL_LENGTH(''dbo.tblUsers'', ''FullName'') IS NULL
    ALTER TABLE dbo.tblUsers ADD FullName NVARCHAR(150) NOT NULL CONSTRAINT DF_tblUsers_FullName DEFAULT(N'''');
IF COL_LENGTH(''dbo.tblUsers'', ''InvitationSentAt'') IS NULL
    ALTER TABLE dbo.tblUsers ADD InvitationSentAt DATETIME2(3) NULL;
IF COL_LENGTH(''dbo.tblUsers'', ''PasswordSetAt'') IS NULL
    ALTER TABLE dbo.tblUsers ADD PasswordSetAt DATETIME2(3) NULL;
IF COL_LENGTH(''dbo.tblUsers'', ''RowVersion'') IS NULL
    ALTER TABLE dbo.tblUsers ADD RowVersion ROWVERSION NOT NULL;');

EXEC(N'IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(''dbo.tblDesignations'') AND name=''Roleid'' AND system_type_id=56)
    ALTER TABLE dbo.tblDesignations ALTER COLUMN Roleid NVARCHAR(450) NULL;');

EXEC(N'IF EXISTS (SELECT 1 FROM dbo.tblDesignations d LEFT JOIN dbo.tblRoles r ON r.Id=d.Roleid WHERE d.Roleid IS NULL OR r.Id IS NULL)
    THROW 51001, ''Map every designation Roleid to an existing tblRoles.Id before applying this schema.'', 1;
IF EXISTS (SELECT 1 FROM dbo.tblUsers u LEFT JOIN dbo.tblDesignations d ON d.DesignationId=u.designationid WHERE u.designationid IS NOT NULL AND d.DesignationId IS NULL)
    THROW 51002, ''Some users refer to missing designations. Correct those references before applying this schema.'', 1;
IF EXISTS (SELECT 1 FROM sys.columns WHERE object_id=OBJECT_ID(''dbo.tblDesignations'') AND name=''Roleid'' AND is_nullable=1)
    ALTER TABLE dbo.tblDesignations ALTER COLUMN Roleid NVARCHAR(450) NOT NULL;');

EXEC(N'ALTER TABLE dbo.tblUsers ALTER COLUMN Createdby NVARCHAR(450) NULL;
ALTER TABLE dbo.tblUsers ALTER COLUMN Lmodifyby NVARCHAR(450) NULL;
ALTER TABLE dbo.tblUsers ALTER COLUMN deluid NVARCHAR(450) NULL;
ALTER TABLE dbo.tblUsers ALTER COLUMN Lmodifydt DATETIME2(3) NULL;
ALTER TABLE dbo.tblUsers ALTER COLUMN deludt DATETIME2(3) NULL;
ALTER TABLE dbo.tblRoles ALTER COLUMN Createdby NVARCHAR(450) NULL;
ALTER TABLE dbo.tblRoles ALTER COLUMN Lmodifyby NVARCHAR(450) NULL;
ALTER TABLE dbo.tblRoles ALTER COLUMN deluid NVARCHAR(450) NULL;
ALTER TABLE dbo.tblRoles ALTER COLUMN Lmodifydt DATETIME2(3) NULL;
ALTER TABLE dbo.tblRoles ALTER COLUMN deludt DATETIME2(3) NULL;
ALTER TABLE dbo.tblDesignations ALTER COLUMN deluid NVARCHAR(450) NULL;
ALTER TABLE dbo.tblDesignations ALTER COLUMN deludt DATETIME2(3) NULL;');

EXEC(N'UPDATE dbo.tblUsers SET FullName=LEFT(COALESCE(UserName, Email, N''User''),150) WHERE FullName=N'''';
UPDATE dbo.tblUsers SET NormalizedEmail=UPPER(LTRIM(RTRIM(Email))) WHERE Email IS NOT NULL;
UPDATE dbo.tblUsers SET NormalizedUserName=UPPER(LTRIM(RTRIM(UserName))) WHERE UserName IS NOT NULL;
UPDATE dbo.tblUsers SET SecurityStamp=CONVERT(NVARCHAR(36), NEWID()) WHERE SecurityStamp IS NULL;
UPDATE dbo.tblUsers SET ConcurrencyStamp=CONVERT(NVARCHAR(36), NEWID()) WHERE ConcurrencyStamp IS NULL;
UPDATE dbo.tblRoles SET NormalizedName=UPPER(LTRIM(RTRIM(Name))) WHERE Name IS NOT NULL;
UPDATE dbo.tblRoles SET ConcurrencyStamp=CONVERT(NVARCHAR(36), NEWID()) WHERE ConcurrencyStamp IS NULL;');

EXEC(N'IF EXISTS (SELECT NormalizedEmail FROM dbo.tblUsers WHERE NormalizedEmail IS NOT NULL GROUP BY NormalizedEmail HAVING COUNT(*)>1)
    THROW 51003, ''Duplicate user emails exist. Resolve them before applying the unique email index.'', 1;
IF EXISTS (SELECT NormalizedUserName FROM dbo.tblUsers WHERE NormalizedUserName IS NOT NULL GROUP BY NormalizedUserName HAVING COUNT(*)>1)
    THROW 51004, ''Duplicate user names exist. Resolve them before applying the unique username index.'', 1;
IF EXISTS (SELECT NormalizedName FROM dbo.tblRoles WHERE NormalizedName IS NOT NULL GROUP BY NormalizedName HAVING COUNT(*)>1)
    THROW 51005, ''Duplicate role names exist. Resolve them before applying the unique role index.'', 1;');

EXEC(N'IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name=''FK_tblDesignations_tblRoles_Roleid'' AND parent_object_id=OBJECT_ID(''dbo.tblDesignations''))
    ALTER TABLE dbo.tblDesignations WITH CHECK ADD CONSTRAINT FK_tblDesignations_tblRoles_Roleid FOREIGN KEY(Roleid) REFERENCES dbo.tblRoles(Id);
IF NOT EXISTS (SELECT 1 FROM sys.foreign_keys WHERE name=''FK_tblUsers_tblDesignations_designationid'' AND parent_object_id=OBJECT_ID(''dbo.tblUsers''))
    ALTER TABLE dbo.tblUsers WITH CHECK ADD CONSTRAINT FK_tblUsers_tblDesignations_designationid FOREIGN KEY(designationid) REFERENCES dbo.tblDesignations(DesignationId);');

EXEC(N'-- Populate Identity memberships for legacy users from their assigned designation.
INSERT INTO dbo.tblUserRoles(UserId,RoleId)
SELECT u.Id,d.Roleid FROM dbo.tblUsers u JOIN dbo.tblDesignations d ON d.DesignationId=u.designationid
WHERE NOT EXISTS (SELECT 1 FROM dbo.tblUserRoles ur WHERE ur.UserId=u.Id AND ur.RoleId=d.Roleid);');

EXEC(N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N''dbo.tblDesignations'') AND name = N''IX_tblDesignations_DesignationName'') BEGIN
CREATE UNIQUE INDEX [IX_tblDesignations_DesignationName] ON [tblDesignations] ([DesignationName]);
END;');

EXEC(N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N''dbo.tblDesignations'') AND name = N''IX_tblDesignations_Roleid'') BEGIN
CREATE INDEX [IX_tblDesignations_Roleid] ON [tblDesignations] ([Roleid]);
END;');

EXEC(N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N''dbo.tblRoleClaims'') AND name = N''IX_tblRoleClaims_RoleId'') BEGIN
CREATE INDEX [IX_tblRoleClaims_RoleId] ON [tblRoleClaims] ([RoleId]);
END;');

EXEC(N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N''dbo.tblRoles'') AND name = N''RoleNameIndex'') BEGIN
CREATE UNIQUE INDEX [RoleNameIndex] ON [tblRoles] ([NormalizedName]) WHERE [NormalizedName] IS NOT NULL;
END;');

EXEC(N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N''dbo.tblUserClaims'') AND name = N''IX_tblUserClaims_UserId'') BEGIN
CREATE INDEX [IX_tblUserClaims_UserId] ON [tblUserClaims] ([UserId]);
END;');

EXEC(N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N''dbo.tblUserLogins'') AND name = N''IX_tblUserLogins_UserId'') BEGIN
CREATE INDEX [IX_tblUserLogins_UserId] ON [tblUserLogins] ([UserId]);
END;');

EXEC(N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N''dbo.tblUserRoles'') AND name = N''IX_tblUserRoles_RoleId'') BEGIN
CREATE INDEX [IX_tblUserRoles_RoleId] ON [tblUserRoles] ([RoleId]);
END;');

EXEC(N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N''dbo.tblUsers'') AND name = N''EmailIndex'') BEGIN
CREATE UNIQUE INDEX [EmailIndex] ON [tblUsers] ([NormalizedEmail]) WHERE [NormalizedEmail] IS NOT NULL;
END;');

EXEC(N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N''dbo.tblUsers'') AND name = N''IX_tblUsers_designationid'') BEGIN
CREATE INDEX [IX_tblUsers_designationid] ON [tblUsers] ([designationid]);
END;');

EXEC(N'IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N''dbo.tblUsers'') AND name = N''UserNameIndex'') BEGIN
CREATE UNIQUE INDEX [UserNameIndex] ON [tblUsers] ([NormalizedUserName]) WHERE [NormalizedUserName] IS NOT NULL;
END;');

COMMIT TRANSACTION;
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
THROW;
END CATCH;
GO
-- Run against the existing SchoolManagement database before starting this version.
USE [SchoolManagement];
GO
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF COL_LENGTH('dbo.tblUsers','MustChangePassword') IS NULL
    ALTER TABLE dbo.tblUsers ADD MustChangePassword BIT NOT NULL CONSTRAINT DF_tblUsers_MustChangePassword DEFAULT(0);
IF COL_LENGTH('dbo.tblUsers','TemporaryPasswordExpiresAt') IS NULL
    ALTER TABLE dbo.tblUsers ADD TemporaryPasswordExpiresAt DATETIME2(3) NULL;
COMMIT TRANSACTION;
GO

-- Completed application login sessions.
-- Add login/logout history to an existing SchoolManagement database.
-- Run in the target database. This script is safe to run again.
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.tblUserLoginHistory', N'U') IS NULL
    BEGIN
        CREATE TABLE dbo.tblUserLoginHistory
        (
            Id INT IDENTITY(1,1) NOT NULL,
            SessionId UNIQUEIDENTIFIER NOT NULL,
            UserId NVARCHAR(450) NOT NULL,
            LoginAtUtc DATETIME2(3) NOT NULL,
            LastSeenAtUtc DATETIME2(3) NOT NULL,
            ExpiresAtUtc DATETIME2(3) NOT NULL,
            LogoutAtUtc DATETIME2(3) NULL,
            EndedAtUtc DATETIME2(3) NULL,
            EndReason NVARCHAR(32) NULL,
            IpAddress NVARCHAR(45) NULL,
            UserAgent NVARCHAR(512) NULL,
            CONSTRAINT PK_tblUserLoginHistory PRIMARY KEY (Id),
            CONSTRAINT FK_tblUserLoginHistory_tblUsers_UserId
                FOREIGN KEY (UserId) REFERENCES dbo.tblUsers(Id) ON DELETE NO ACTION,
            CONSTRAINT CK_tblUserLoginHistory_Times CHECK
            (
                LastSeenAtUtc >= LoginAtUtc AND ExpiresAtUtc >= LoginAtUtc
                AND (EndedAtUtc IS NULL OR EndedAtUtc >= LoginAtUtc)
                AND (LogoutAtUtc IS NULL OR (LogoutAtUtc >= LoginAtUtc AND EndedAtUtc IS NOT NULL))
            )
        );
    END;

    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.tblUserLoginHistory')
        AND name = N'IX_tblUserLoginHistory_SessionId')
        CREATE UNIQUE INDEX IX_tblUserLoginHistory_SessionId ON dbo.tblUserLoginHistory(SessionId);

    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.tblUserLoginHistory')
        AND name = N'IX_tblUserLoginHistory_UserId_LoginAtUtc')
        CREATE INDEX IX_tblUserLoginHistory_UserId_LoginAtUtc ON dbo.tblUserLoginHistory(UserId, LoginAtUtc);

    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.tblUserLoginHistory')
        AND name = N'IX_tblUserLoginHistory_ExpiresAtUtc')
        CREATE INDEX IX_tblUserLoginHistory_ExpiresAtUtc ON dbo.tblUserLoginHistory(ExpiresAtUtc)
            WHERE EndedAtUtc IS NULL;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

GO

-- Add device and optional, user-shared location metadata to existing login history.
-- Run in the SchoolManagement database. Existing rows are retained; new fields remain NULL on old rows.
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;
SET NUMERIC_ROUNDABORT OFF;
SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.tblUserLoginHistory', N'U') IS NULL
        THROW 51010, 'Apply 20261031_LoginHistory.sql before the device/location upgrade.', 1;

    IF COL_LENGTH('dbo.tblUserLoginHistory', 'DeviceId') IS NULL
        ALTER TABLE dbo.tblUserLoginHistory ADD DeviceId UNIQUEIDENTIFIER NULL;
    IF COL_LENGTH('dbo.tblUserLoginHistory', 'DeviceName') IS NULL
        ALTER TABLE dbo.tblUserLoginHistory ADD DeviceName NVARCHAR(100) NULL;
    IF COL_LENGTH('dbo.tblUserLoginHistory', 'OperatingSystem') IS NULL
        ALTER TABLE dbo.tblUserLoginHistory ADD OperatingSystem NVARCHAR(100) NULL;
    IF COL_LENGTH('dbo.tblUserLoginHistory', 'Browser') IS NULL
        ALTER TABLE dbo.tblUserLoginHistory ADD Browser NVARCHAR(100) NULL;
    IF COL_LENGTH('dbo.tblUserLoginHistory', 'DeviceType') IS NULL
        ALTER TABLE dbo.tblUserLoginHistory ADD DeviceType NVARCHAR(20) NULL;
    IF COL_LENGTH('dbo.tblUserLoginHistory', 'TimeZone') IS NULL
        ALTER TABLE dbo.tblUserLoginHistory ADD TimeZone NVARCHAR(100) NULL;
    IF COL_LENGTH('dbo.tblUserLoginHistory', 'LocationSource') IS NULL
        ALTER TABLE dbo.tblUserLoginHistory ADD LocationSource NVARCHAR(32) NULL;
    IF COL_LENGTH('dbo.tblUserLoginHistory', 'LocationStatus') IS NULL
        ALTER TABLE dbo.tblUserLoginHistory ADD LocationStatus NVARCHAR(32) NULL;
    IF COL_LENGTH('dbo.tblUserLoginHistory', 'Latitude') IS NULL
        ALTER TABLE dbo.tblUserLoginHistory ADD Latitude DECIMAL(9,6) NULL;
    IF COL_LENGTH('dbo.tblUserLoginHistory', 'Longitude') IS NULL
        ALTER TABLE dbo.tblUserLoginHistory ADD Longitude DECIMAL(9,6) NULL;
    IF COL_LENGTH('dbo.tblUserLoginHistory', 'LocationAccuracyMeters') IS NULL
        ALTER TABLE dbo.tblUserLoginHistory ADD LocationAccuracyMeters DECIMAL(10,2) NULL;
    IF COL_LENGTH('dbo.tblUserLoginHistory', 'LocationCapturedAtUtc') IS NULL
        ALTER TABLE dbo.tblUserLoginHistory ADD LocationCapturedAtUtc DATETIME2(3) NULL;

    IF NOT EXISTS (SELECT 1 FROM sys.check_constraints
        WHERE parent_object_id = OBJECT_ID(N'dbo.tblUserLoginHistory') AND name = N'CK_tblUserLoginHistory_Location')
        EXEC(N'ALTER TABLE dbo.tblUserLoginHistory WITH CHECK ADD CONSTRAINT CK_tblUserLoginHistory_Location CHECK
        (
            (Latitude IS NULL AND Longitude IS NULL AND LocationAccuracyMeters IS NULL AND LocationCapturedAtUtc IS NULL)
            OR (Latitude IS NOT NULL AND Longitude IS NOT NULL AND LocationAccuracyMeters IS NOT NULL AND LocationCapturedAtUtc IS NOT NULL
                AND Latitude BETWEEN -90 AND 90 AND Longitude BETWEEN -180 AND 180 AND LocationAccuracyMeters >= 0)
        );');

    IF NOT EXISTS (SELECT 1 FROM sys.indexes
        WHERE object_id = OBJECT_ID(N'dbo.tblUserLoginHistory') AND name = N'IX_tblUserLoginHistory_DeviceId_LoginAtUtc')
        EXEC(N'CREATE INDEX IX_tblUserLoginHistory_DeviceId_LoginAtUtc ON dbo.tblUserLoginHistory(DeviceId, LoginAtUtc)
            WHERE DeviceId IS NOT NULL;');

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;

GO

GO
-- Complete address/GeoLocation upgrade: run in SSMS, then configure the API key and restart.
-- Includes the earlier area columns; no previous area-upgrade step is required.
-- Re-runnable. Existing table rows are preserved; no address is guessed for old logins.
USE [SchoolManagement];
GO
IF OBJECT_ID(N'dbo.tblUserLoginHistory', N'U') IS NULL
    THROW 50001, 'Install the existing login-history table before this upgrade.', 1;
IF COL_LENGTH(N'dbo.tblUserLoginHistory',N'AreaName') IS NULL
    ALTER TABLE dbo.tblUserLoginHistory ADD AreaName NVARCHAR(200) NULL;
IF COL_LENGTH(N'dbo.tblUserLoginHistory',N'AreaRegion') IS NULL
    ALTER TABLE dbo.tblUserLoginHistory ADD AreaRegion NVARCHAR(100) NULL;
IF COL_LENGTH(N'dbo.tblUserLoginHistory',N'AreaCountry') IS NULL
    ALTER TABLE dbo.tblUserLoginHistory ADD AreaCountry NVARCHAR(100) NULL;
IF COL_LENGTH(N'dbo.tblUserLoginHistory',N'AreaSource') IS NULL
    ALTER TABLE dbo.tblUserLoginHistory ADD AreaSource NVARCHAR(32) NULL;
IF COL_LENGTH(N'dbo.tblUserLoginHistory',N'AreaGeoNamesId') IS NULL
    ALTER TABLE dbo.tblUserLoginHistory ADD AreaGeoNamesId INT NULL;
IF COL_LENGTH(N'dbo.tblUserLoginHistory',N'AreaDistanceKm') IS NULL
    ALTER TABLE dbo.tblUserLoginHistory ADD AreaDistanceKm DECIMAL(8,3) NULL;
IF COL_LENGTH(N'dbo.tblUserLoginHistory',N'GeoLocation') IS NULL
    ALTER TABLE dbo.tblUserLoginHistory ADD GeoLocation NVARCHAR(1000) NULL;
IF COL_LENGTH(N'dbo.tblUserLoginHistory',N'DeviceFormFactor') IS NULL
    ALTER TABLE dbo.tblUserLoginHistory ADD DeviceFormFactor NVARCHAR(20) NULL;
IF COL_LENGTH(N'dbo.tblUserLoginHistory',N'LocationResponse') IS NULL
    ALTER TABLE dbo.tblUserLoginHistory ADD LocationResponse NVARCHAR(MAX) NULL;
IF COL_LENGTH(N'dbo.tblUserLoginHistory',N'GeocodingProvider') IS NULL
    ALTER TABLE dbo.tblUserLoginHistory ADD GeocodingProvider NVARCHAR(32) NULL;
IF COL_LENGTH(N'dbo.tblUserLoginHistory',N'GeocodingStatus') IS NULL
    ALTER TABLE dbo.tblUserLoginHistory ADD GeocodingStatus NVARCHAR(32) NULL;
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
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

GO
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

GO
-- Dapper Identity stores. Run in SSMS before starting the EF-free application.
-- Creates/updates procedures only; existing accounts, hashes, roles and history are preserved.
USE [SchoolManagement];
GO
SET ANSI_NULLS ON;
GO
SET QUOTED_IDENTIFIER ON;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_Find
    @kind NVARCHAR(20),
    @value NVARCHAR(450) = NULL,
    @claimType NVARCHAR(MAX) = NULL,
    @claimValue NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.[Id] AS [Id], u.[UserName] AS [UserName], u.[NormalizedUserName] AS [NormalizedUserName], u.[Email] AS [Email], u.[NormalizedEmail] AS [NormalizedEmail], u.[EmailConfirmed] AS [EmailConfirmed], u.[PasswordHash] AS [PasswordHash], u.[SecurityStamp] AS [SecurityStamp], u.[ConcurrencyStamp] AS [ConcurrencyStamp], u.[PhoneNumber] AS [PhoneNumber], u.[PhoneNumberConfirmed] AS [PhoneNumberConfirmed], u.[TwoFactorEnabled] AS [TwoFactorEnabled], u.[LockoutEnd] AS [LockoutEnd], u.[LockoutEnabled] AS [LockoutEnabled], u.[AccessFailedCount] AS [AccessFailedCount], u.[FullName] AS [FullName], u.[designationid] AS [DesignationId], u.[IsActive] AS [IsActive], u.[Createdby] AS [CreatedBy], u.[CreatedAt] AS [CreatedAt], u.[Lmodifyby] AS [ModifiedBy], u.[Lmodifydt] AS [ModifiedAt], u.[deluid] AS [DeletedBy], u.[deludt] AS [DeletedAt], u.[LastLoginAt] AS [LastLoginAt], u.[InvitationSentAt] AS [InvitationSentAt], u.[PasswordSetAt] AS [PasswordSetAt], u.[MustChangePassword] AS [MustChangePassword], u.[TemporaryPasswordExpiresAt] AS [TemporaryPasswordExpiresAt], u.RowVersion
    FROM dbo.tblUsers u
    WHERE (@kind=N'Id' AND u.Id=@value) OR (@kind=N'Name' AND u.NormalizedUserName=@value)
       OR (@kind=N'Email' AND u.NormalizedEmail=@value) OR @kind=N'All'
       OR (@kind=N'Role' AND EXISTS(SELECT 1 FROM dbo.tblUserRoles ur JOIN dbo.tblRoles r ON r.Id=ur.RoleId WHERE ur.UserId=u.Id AND r.NormalizedName=@value))
       OR (@kind=N'Claim' AND EXISTS(SELECT 1 FROM dbo.tblUserClaims c WHERE c.UserId=u.Id AND c.ClaimType=@claimType AND c.ClaimValue=@claimValue));
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_Create
    @Id NVARCHAR(450) = NULL,
    @UserName NVARCHAR(256) = NULL,
    @NormalizedUserName NVARCHAR(256) = NULL,
    @Email NVARCHAR(256) = NULL,
    @NormalizedEmail NVARCHAR(256) = NULL,
    @EmailConfirmed BIT = NULL,
    @PasswordHash NVARCHAR(MAX) = NULL,
    @SecurityStamp NVARCHAR(MAX) = NULL,
    @ConcurrencyStamp NVARCHAR(MAX) = NULL,
    @PhoneNumber NVARCHAR(MAX) = NULL,
    @PhoneNumberConfirmed BIT = NULL,
    @TwoFactorEnabled BIT = NULL,
    @LockoutEnd DATETIMEOFFSET(7) = NULL,
    @LockoutEnabled BIT = NULL,
    @AccessFailedCount INT = NULL,
    @FullName NVARCHAR(150) = NULL,
    @DesignationId INT = NULL,
    @IsActive BIT = NULL,
    @CreatedBy NVARCHAR(450) = NULL,
    @CreatedAt DATETIME2(7) = NULL,
    @ModifiedBy NVARCHAR(450) = NULL,
    @ModifiedAt DATETIME2(7) = NULL,
    @DeletedBy NVARCHAR(450) = NULL,
    @DeletedAt DATETIME2(7) = NULL,
    @LastLoginAt DATETIME2(7) = NULL,
    @InvitationSentAt DATETIME2(7) = NULL,
    @PasswordSetAt DATETIME2(7) = NULL,
    @MustChangePassword BIT = NULL,
    @TemporaryPasswordExpiresAt DATETIME2(7) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblUsers ([Id], [UserName], [NormalizedUserName], [Email], [NormalizedEmail], [EmailConfirmed], [PasswordHash], [SecurityStamp], [ConcurrencyStamp], [PhoneNumber], [PhoneNumberConfirmed], [TwoFactorEnabled], [LockoutEnd], [LockoutEnabled], [AccessFailedCount], [FullName], [designationid], [IsActive], [Createdby], [CreatedAt], [Lmodifyby], [Lmodifydt], [deluid], [deludt], [LastLoginAt], [InvitationSentAt], [PasswordSetAt], [MustChangePassword], [TemporaryPasswordExpiresAt])
    OUTPUT INSERTED.RowVersion
    VALUES (@Id, @UserName, @NormalizedUserName, @Email, @NormalizedEmail, @EmailConfirmed, @PasswordHash, @SecurityStamp, @ConcurrencyStamp, @PhoneNumber, @PhoneNumberConfirmed, @TwoFactorEnabled, @LockoutEnd, @LockoutEnabled, @AccessFailedCount, @FullName, @DesignationId, @IsActive, @CreatedBy, @CreatedAt, @ModifiedBy, @ModifiedAt, @DeletedBy, @DeletedAt, @LastLoginAt, @InvitationSentAt, @PasswordSetAt, @MustChangePassword, @TemporaryPasswordExpiresAt);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_Update
    @Id NVARCHAR(450) = NULL,
    @UserName NVARCHAR(256) = NULL,
    @NormalizedUserName NVARCHAR(256) = NULL,
    @Email NVARCHAR(256) = NULL,
    @NormalizedEmail NVARCHAR(256) = NULL,
    @EmailConfirmed BIT = NULL,
    @PasswordHash NVARCHAR(MAX) = NULL,
    @SecurityStamp NVARCHAR(MAX) = NULL,
    @ConcurrencyStamp NVARCHAR(MAX) = NULL,
    @PhoneNumber NVARCHAR(MAX) = NULL,
    @PhoneNumberConfirmed BIT = NULL,
    @TwoFactorEnabled BIT = NULL,
    @LockoutEnd DATETIMEOFFSET(7) = NULL,
    @LockoutEnabled BIT = NULL,
    @AccessFailedCount INT = NULL,
    @FullName NVARCHAR(150) = NULL,
    @DesignationId INT = NULL,
    @IsActive BIT = NULL,
    @CreatedBy NVARCHAR(450) = NULL,
    @CreatedAt DATETIME2(7) = NULL,
    @ModifiedBy NVARCHAR(450) = NULL,
    @ModifiedAt DATETIME2(7) = NULL,
    @DeletedBy NVARCHAR(450) = NULL,
    @DeletedAt DATETIME2(7) = NULL,
    @LastLoginAt DATETIME2(7) = NULL,
    @InvitationSentAt DATETIME2(7) = NULL,
    @PasswordSetAt DATETIME2(7) = NULL,
    @MustChangePassword BIT = NULL,
    @TemporaryPasswordExpiresAt DATETIME2(7) = NULL,
    @oldStamp NVARCHAR(MAX) = NULL,
    @rowVersion VARBINARY(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblUsers SET [UserName]=@UserName, [NormalizedUserName]=@NormalizedUserName, [Email]=@Email, [NormalizedEmail]=@NormalizedEmail, [EmailConfirmed]=@EmailConfirmed, [PasswordHash]=@PasswordHash, [SecurityStamp]=@SecurityStamp, [ConcurrencyStamp]=@ConcurrencyStamp, [PhoneNumber]=@PhoneNumber, [PhoneNumberConfirmed]=@PhoneNumberConfirmed, [TwoFactorEnabled]=@TwoFactorEnabled, [LockoutEnd]=@LockoutEnd, [LockoutEnabled]=@LockoutEnabled, [AccessFailedCount]=@AccessFailedCount, [FullName]=@FullName, [designationid]=@DesignationId, [IsActive]=@IsActive, [Createdby]=@CreatedBy, [CreatedAt]=@CreatedAt, [Lmodifyby]=@ModifiedBy, [Lmodifydt]=@ModifiedAt, [deluid]=@DeletedBy, [deludt]=@DeletedAt, [LastLoginAt]=@LastLoginAt, [InvitationSentAt]=@InvitationSentAt, [PasswordSetAt]=@PasswordSetAt, [MustChangePassword]=@MustChangePassword, [TemporaryPasswordExpiresAt]=@TemporaryPasswordExpiresAt
    OUTPUT INSERTED.RowVersion
    WHERE Id=@Id AND RowVersion=@rowVersion AND (ConcurrencyStamp=@oldStamp OR (ConcurrencyStamp IS NULL AND @oldStamp IS NULL));
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_Delete
    @id NVARCHAR(450),
    @stamp NVARCHAR(MAX) = NULL,
    @rowVersion VARBINARY(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.tblUsers WHERE Id=@id AND RowVersion=@rowVersion AND (ConcurrencyStamp=@stamp OR (ConcurrencyStamp IS NULL AND @stamp IS NULL));
    SELECT CAST(@@ROWCOUNT AS INT);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_GetRoles
    @userId NVARCHAR(450)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT r.Name FROM dbo.tblUserRoles ur JOIN dbo.tblRoles r ON r.Id=ur.RoleId WHERE ur.UserId=@userId;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_IsInRole
    @userId NVARCHAR(450),
    @name NVARCHAR(256)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT CAST(CASE WHEN EXISTS(SELECT 1 FROM dbo.tblUserRoles ur JOIN dbo.tblRoles r ON r.Id=ur.RoleId WHERE ur.UserId=@userId AND r.NormalizedName=@name) THEN 1 ELSE 0 END AS BIT);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_AddRole
    @userId NVARCHAR(450),
    @name NVARCHAR(256)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @roleId NVARCHAR(450)=(SELECT Id FROM dbo.tblRoles WHERE NormalizedName=@name);
    IF @roleId IS NULL THROW 50001, 'The requested role does not exist.', 1;
    INSERT INTO dbo.tblUserRoles(UserId,RoleId) SELECT @userId,@roleId WHERE NOT EXISTS(SELECT 1 FROM dbo.tblUserRoles WHERE UserId=@userId AND RoleId=@roleId);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_RemoveRole
    @userId NVARCHAR(450),
    @name NVARCHAR(256)
AS
BEGIN
    SET NOCOUNT ON;
    DELETE ur FROM dbo.tblUserRoles ur JOIN dbo.tblRoles r ON r.Id=ur.RoleId WHERE ur.UserId=@userId AND r.NormalizedName=@name;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_GetClaims
    @userId NVARCHAR(450)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id,UserId,ClaimType,ClaimValue FROM dbo.tblUserClaims WHERE UserId=@userId;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_AddClaim
    @userId NVARCHAR(450),
    @type NVARCHAR(MAX),
    @value NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblUserClaims(UserId,ClaimType,ClaimValue) VALUES(@userId,@type,@value);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_RemoveClaim
    @userId NVARCHAR(450),
    @type NVARCHAR(MAX),
    @value NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.tblUserClaims WHERE UserId=@userId AND ClaimType=@type AND ClaimValue=@value;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_ReplaceClaim
    @userId NVARCHAR(450),
    @type NVARCHAR(MAX),
    @value NVARCHAR(MAX),
    @newType NVARCHAR(MAX),
    @newValue NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblUserClaims SET ClaimType=@newType,ClaimValue=@newValue WHERE UserId=@userId AND ClaimType=@type AND ClaimValue=@value;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_GetLogins
    @userId NVARCHAR(450) = NULL,
    @loginProvider NVARCHAR(128) = NULL,
    @providerKey NVARCHAR(128) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UserId,LoginProvider,ProviderKey,ProviderDisplayName FROM dbo.tblUserLogins WHERE (@userId IS NULL OR UserId=@userId) AND (@loginProvider IS NULL OR LoginProvider=@loginProvider) AND (@providerKey IS NULL OR ProviderKey=@providerKey);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_AddLogin
    @userId NVARCHAR(450),
    @loginProvider NVARCHAR(128),
    @providerKey NVARCHAR(128),
    @displayName NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblUserLogins(UserId,LoginProvider,ProviderKey,ProviderDisplayName) VALUES(@userId,@loginProvider,@providerKey,@displayName);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_RemoveLogin
    @userId NVARCHAR(450),
    @loginProvider NVARCHAR(128),
    @providerKey NVARCHAR(128)
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.tblUserLogins WHERE UserId=@userId AND LoginProvider=@loginProvider AND ProviderKey=@providerKey;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_GetToken
    @userId NVARCHAR(450),
    @loginProvider NVARCHAR(128),
    @name NVARCHAR(128)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT UserId,LoginProvider,Name,Value FROM dbo.tblUserTokens WHERE UserId=@userId AND LoginProvider=@loginProvider AND Name=@name;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_SetToken
    @userId NVARCHAR(450),
    @loginProvider NVARCHAR(128),
    @name NVARCHAR(128),
    @value NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblUserTokens WITH(UPDLOCK,SERIALIZABLE) SET Value=@value WHERE UserId=@userId AND LoginProvider=@loginProvider AND Name=@name;
    IF @@ROWCOUNT=0 INSERT INTO dbo.tblUserTokens(UserId,LoginProvider,Name,Value) VALUES(@userId,@loginProvider,@name,@value);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityUser_RemoveToken
    @userId NVARCHAR(450),
    @loginProvider NVARCHAR(128),
    @name NVARCHAR(128)
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.tblUserTokens WHERE UserId=@userId AND LoginProvider=@loginProvider AND Name=@name;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityRole_Find
    @kind NVARCHAR(10),
    @value NVARCHAR(450)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT [Id] AS [Id], [Name] AS [Name], [NormalizedName] AS [NormalizedName], [ConcurrencyStamp] AS [ConcurrencyStamp], [Createdby] AS [CreatedBy], [CreatedAt] AS [CreatedAt], [Lmodifyby] AS [ModifiedBy], [Lmodifydt] AS [ModifiedAt], [deluid] AS [DeletedBy], [deludt] AS [DeletedAt] FROM dbo.tblRoles WHERE (@kind=N'Id' AND Id=@value) OR (@kind=N'Name' AND NormalizedName=@value);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityRole_Create
    @Id NVARCHAR(450) = NULL,
    @Name NVARCHAR(256) = NULL,
    @NormalizedName NVARCHAR(256) = NULL,
    @ConcurrencyStamp NVARCHAR(MAX) = NULL,
    @CreatedBy NVARCHAR(450) = NULL,
    @CreatedAt DATETIME2(7) = NULL,
    @ModifiedBy NVARCHAR(450) = NULL,
    @ModifiedAt DATETIME2(7) = NULL,
    @DeletedBy NVARCHAR(450) = NULL,
    @DeletedAt DATETIME2(7) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblRoles ([Id], [Name], [NormalizedName], [ConcurrencyStamp], [Createdby], [CreatedAt], [Lmodifyby], [Lmodifydt], [deluid], [deludt]) VALUES (@Id, @Name, @NormalizedName, @ConcurrencyStamp, @CreatedBy, @CreatedAt, @ModifiedBy, @ModifiedAt, @DeletedBy, @DeletedAt);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityRole_Update
    @Id NVARCHAR(450) = NULL,
    @Name NVARCHAR(256) = NULL,
    @NormalizedName NVARCHAR(256) = NULL,
    @ConcurrencyStamp NVARCHAR(MAX) = NULL,
    @CreatedBy NVARCHAR(450) = NULL,
    @CreatedAt DATETIME2(7) = NULL,
    @ModifiedBy NVARCHAR(450) = NULL,
    @ModifiedAt DATETIME2(7) = NULL,
    @DeletedBy NVARCHAR(450) = NULL,
    @DeletedAt DATETIME2(7) = NULL,
    @oldStamp NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.tblRoles SET [Name]=@Name, [NormalizedName]=@NormalizedName, [ConcurrencyStamp]=@ConcurrencyStamp, [Createdby]=@CreatedBy, [CreatedAt]=@CreatedAt, [Lmodifyby]=@ModifiedBy, [Lmodifydt]=@ModifiedAt, [deluid]=@DeletedBy, [deludt]=@DeletedAt WHERE Id=@Id AND (ConcurrencyStamp=@oldStamp OR (ConcurrencyStamp IS NULL AND @oldStamp IS NULL));
    SELECT CAST(@@ROWCOUNT AS INT);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityRole_Delete
    @id NVARCHAR(450),
    @stamp NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.tblRoles WHERE Id=@id AND (ConcurrencyStamp=@stamp OR (ConcurrencyStamp IS NULL AND @stamp IS NULL));
    SELECT CAST(@@ROWCOUNT AS INT);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityRole_GetClaims
    @roleId NVARCHAR(450)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT Id,RoleId,ClaimType,ClaimValue FROM dbo.tblRoleClaims WHERE RoleId=@roleId;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityRole_AddClaim
    @roleId NVARCHAR(450),
    @type NVARCHAR(MAX),
    @value NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.tblRoleClaims(RoleId,ClaimType,ClaimValue) VALUES(@roleId,@type,@value);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_IdentityRole_RemoveClaim
    @roleId NVARCHAR(450),
    @type NVARCHAR(MAX),
    @value NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;
    DELETE FROM dbo.tblRoleClaims WHERE RoleId=@roleId AND ClaimType=@type AND ClaimValue=@value;
END;
GO

