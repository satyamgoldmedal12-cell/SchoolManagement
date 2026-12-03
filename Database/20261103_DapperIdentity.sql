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
