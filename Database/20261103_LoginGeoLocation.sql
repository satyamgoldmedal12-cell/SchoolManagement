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
