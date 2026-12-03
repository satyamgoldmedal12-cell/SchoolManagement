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

