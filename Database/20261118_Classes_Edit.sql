/* =========================================================================================
   Migration: 20261118_Classes_Edit.sql
   Purpose: Stored procedures for Classes List, GetById, and Update (with Indian Standard Time)
   ========================================================================================= */

IF OBJECT_ID(N'dbo.tblclasses', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblclasses
    (
        slno INT IDENTITY(1,1) NOT NULL PRIMARY KEY CLUSTERED,
        ClassName VARCHAR(200) NULL,
        Createby INT NULL,
        Createdt DATETIME NULL,
        lmodifyby INT NULL,
        lmodifydt DATETIME NULL,
        deluid INT NULL,
        deludt DATETIME NULL
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_classes_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT slno, ClassName
    FROM dbo.tblclasses
    WHERE deluid IS NULL
    ORDER BY slno;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_classes_GetById
    @slno INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT slno, ClassName
    FROM dbo.tblclasses
    WHERE slno = @slno AND deluid IS NULL;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Classes_Update
    @slno INT,
    @classesName VARCHAR(100),
    @uid INT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM dbo.tblclasses WHERE ClassName = @classesName AND slno <> @slno AND deluid IS NULL)
    BEGIN
        SELECT 2; -- Class name already exists
        RETURN;
    END;

    UPDATE dbo.tblclasses
    SET ClassName = @classesName,
        lmodifyby = @uid,
        lmodifydt = DATEADD(MINUTE, 330, GETUTCDATE())
    WHERE slno = @slno AND deluid IS NULL;

    SELECT @@ROWCOUNT;
END;
GO
