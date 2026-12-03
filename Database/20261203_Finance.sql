/* Finance: fee structure, collection, due report, receipts, menu, and page rights. */
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

/* Older databases created PageSystemName as VARCHAR(20); icon keys require more space. */
IF COL_LENGTH(N'dbo.ModulePath', N'PageSystemName') BETWEEN 1 AND 63
    ALTER TABLE dbo.ModulePath ALTER COLUMN PageSystemName VARCHAR(64) NOT NULL;
GO

IF OBJECT_ID(N'dbo.tblFeeStructures', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblFeeStructures
    (
        FeeStructureId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblFeeStructures PRIMARY KEY,
        AcademicYearId INT NOT NULL,
        ClassId INT NOT NULL,
        FeeName NVARCHAR(100) NOT NULL,
        Amount DECIMAL(12,2) NOT NULL,
        DueDate DATE NULL,
        IsActive BIT NOT NULL CONSTRAINT DF_tblFeeStructures_IsActive DEFAULT (1),
        createby INT NOT NULL,
        createdt DATETIME2(0) NOT NULL CONSTRAINT DF_tblFeeStructures_Createdt DEFAULT (DATEADD(MINUTE, 330, GETUTCDATE())),
        lmodifyby INT NULL,
        lmodifydt DATETIME2(0) NULL,
        deluid INT NULL,
        deludt DATETIME2(0) NULL,
        RowVersion ROWVERSION NOT NULL,
        CONSTRAINT CK_tblFeeStructures_Amount CHECK (Amount > 0),
        CONSTRAINT FK_tblFeeStructures_AcademicYear FOREIGN KEY (AcademicYearId) REFERENCES dbo.tblAcademicYears(AcademicYearId),
        CONSTRAINT FK_tblFeeStructures_Class FOREIGN KEY (ClassId) REFERENCES dbo.tblclasses(slno)
    );
    CREATE UNIQUE INDEX UX_tblFeeStructures_ActiveName
        ON dbo.tblFeeStructures(AcademicYearId, ClassId, FeeName) WHERE deludt IS NULL;
    CREATE INDEX IX_tblFeeStructures_ClassYear
        ON dbo.tblFeeStructures(AcademicYearId, ClassId) WHERE deludt IS NULL AND IsActive = 1;
END;
GO

IF OBJECT_ID(N'dbo.tblFeePayments', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblFeePayments
    (
        PaymentId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblFeePayments PRIMARY KEY,
        ReceiptNo VARCHAR(30) NULL,
        AcademicYearId INT NOT NULL,
        StudentSlno INT NOT NULL,
        PaymentDate DATE NOT NULL,
        PaymentMode VARCHAR(20) NOT NULL,
        ReferenceNo VARCHAR(100) NULL,
        Remarks NVARCHAR(300) NULL,
        TotalAmount DECIMAL(12,2) NOT NULL,
        createby INT NOT NULL,
        createdt DATETIME2(0) NOT NULL CONSTRAINT DF_tblFeePayments_Createdt DEFAULT (DATEADD(MINUTE, 330, GETUTCDATE())),
        lmodifyby INT NULL,
        lmodifydt DATETIME2(0) NULL,
        deluid INT NULL,
        deludt DATETIME2(0) NULL,
        RowVersion ROWVERSION NOT NULL,
        CONSTRAINT CK_tblFeePayments_TotalAmount CHECK (TotalAmount > 0),
        CONSTRAINT CK_tblFeePayments_Mode CHECK (PaymentMode IN ('Cash', 'UPI', 'Card', 'Bank Transfer', 'Cheque')),
        CONSTRAINT FK_tblFeePayments_AcademicYear FOREIGN KEY (AcademicYearId) REFERENCES dbo.tblAcademicYears(AcademicYearId),
        CONSTRAINT FK_tblFeePayments_Student FOREIGN KEY (StudentSlno) REFERENCES dbo.tblStudents(slno)
    );
    CREATE UNIQUE INDEX UX_tblFeePayments_ReceiptNo ON dbo.tblFeePayments(ReceiptNo) WHERE ReceiptNo IS NOT NULL;
    CREATE INDEX IX_tblFeePayments_StudentYear ON dbo.tblFeePayments(StudentSlno, AcademicYearId) WHERE deludt IS NULL;
END;
GO

IF OBJECT_ID(N'dbo.tblFeePaymentItems', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblFeePaymentItems
    (
        PaymentItemId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblFeePaymentItems PRIMARY KEY,
        PaymentId INT NOT NULL,
        FeeStructureId INT NOT NULL,
        Amount DECIMAL(12,2) NOT NULL,
        CONSTRAINT UQ_tblFeePaymentItems_PaymentFee UNIQUE (PaymentId, FeeStructureId),
        CONSTRAINT CK_tblFeePaymentItems_Amount CHECK (Amount > 0),
        CONSTRAINT FK_tblFeePaymentItems_Payment FOREIGN KEY (PaymentId) REFERENCES dbo.tblFeePayments(PaymentId),
        CONSTRAINT FK_tblFeePaymentItems_FeeStructure FOREIGN KEY (FeeStructureId) REFERENCES dbo.tblFeeStructures(FeeStructureId)
    );
    CREATE INDEX IX_tblFeePaymentItems_FeeStructure ON dbo.tblFeePaymentItems(FeeStructureId, PaymentId);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_FeeStructures_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT f.FeeStructureId, f.AcademicYearId, ay.AcademicYearName, f.ClassId, c.ClassName,
           f.FeeName, f.Amount, f.DueDate, f.IsActive
    FROM dbo.tblFeeStructures AS f
    INNER JOIN dbo.tblAcademicYears AS ay ON ay.AcademicYearId = f.AcademicYearId AND ay.deludt IS NULL
    INNER JOIN dbo.tblclasses AS c ON c.slno = f.ClassId AND c.deluid IS NULL
    WHERE f.deludt IS NULL
    ORDER BY ay.StartDate DESC, c.ClassName, f.FeeName, f.FeeStructureId;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_FeeStructures_Create
    @AcademicYearId INT,
    @ClassId INT,
    @FeeName NVARCHAR(100),
    @Amount DECIMAL(12,2),
    @DueDate DATE = NULL,
    @ActorSerial INT
AS
BEGIN
    SET NOCOUNT ON;

    SET @FeeName = LTRIM(RTRIM(@FeeName));
    IF @ActorSerial <= 0 THROW 51310, 'The signed-in user is not valid.', 1;
    IF NULLIF(@FeeName, N'') IS NULL THROW 51311, 'Fee name is required.', 1;
    IF @Amount <= 0 THROW 51312, 'Fee amount must be greater than zero.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblAcademicYears WHERE AcademicYearId = @AcademicYearId AND deludt IS NULL)
        THROW 51313, 'The selected academic year is unavailable.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblclasses WHERE slno = @ClassId AND deluid IS NULL)
        THROW 51314, 'The selected class is unavailable.', 1;
    IF EXISTS
    (
        SELECT 1 FROM dbo.tblFeeStructures
        WHERE AcademicYearId = @AcademicYearId AND ClassId = @ClassId AND FeeName = @FeeName AND deludt IS NULL
    )
        THROW 51315, 'This fee name already exists for the selected class and academic year.', 1;

    INSERT dbo.tblFeeStructures (AcademicYearId, ClassId, FeeName, Amount, DueDate, createby)
    VALUES (@AcademicYearId, @ClassId, @FeeName, @Amount, @DueDate, @ActorSerial);
    SELECT CONVERT(VARCHAR(20), SCOPE_IDENTITY());
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_FeeCollection_Load
    @AcademicYearId INT,
    @StudentSlno INT
AS
BEGIN
    SET NOCOUNT ON;

    IF NOT EXISTS (SELECT 1 FROM dbo.tblAcademicYears WHERE AcademicYearId = @AcademicYearId AND deludt IS NULL)
        THROW 51313, 'The selected academic year is unavailable.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblStudents WHERE slno = @StudentSlno AND [Status] = 1 AND deludt IS NULL)
        THROW 51316, 'The selected active student is unavailable.', 1;

    SELECT FullName AS StudentName, AdmissionNo
    FROM dbo.tblStudents
    WHERE slno = @StudentSlno;

    SELECT f.FeeStructureId, f.FeeName, f.Amount,
           ISNULL(SUM(paymentItem.Amount), 0) AS PaidAmount,
           f.Amount - ISNULL(SUM(paymentItem.Amount), 0) AS DueAmount,
           CONVERT(DECIMAL(12,2), 0) AS PayingAmount
    FROM dbo.tblFeeStructures AS f
    INNER JOIN dbo.tblStudents AS student ON student.slno = @StudentSlno AND student.CurrentClassId = f.ClassId
    LEFT JOIN dbo.tblFeePaymentItems AS paymentItem
        INNER JOIN dbo.tblFeePayments AS payment
            ON payment.PaymentId = paymentItem.PaymentId
           AND payment.StudentSlno = @StudentSlno
           AND payment.AcademicYearId = @AcademicYearId
           AND payment.deludt IS NULL
        ON paymentItem.FeeStructureId = f.FeeStructureId
    WHERE f.AcademicYearId = @AcademicYearId AND f.IsActive = 1 AND f.deludt IS NULL
    GROUP BY f.FeeStructureId, f.FeeName, f.Amount
    HAVING f.Amount > ISNULL(SUM(paymentItem.Amount), 0)
    ORDER BY f.DueDate, f.FeeName, f.FeeStructureId;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_FeeCollection_Save
    @AcademicYearId INT,
    @StudentSlno INT,
    @PaymentDate DATE,
    @PaymentMode VARCHAR(20),
    @ReferenceNo VARCHAR(100) = NULL,
    @Remarks NVARCHAR(300) = NULL,
    @PaymentItems NVARCHAR(MAX),
    @ActorSerial INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    SET @PaymentMode = LTRIM(RTRIM(@PaymentMode));
    SET @ReferenceNo = NULLIF(LTRIM(RTRIM(@ReferenceNo)), '');
    SET @Remarks = NULLIF(LTRIM(RTRIM(@Remarks)), N'');
    IF @ActorSerial <= 0 THROW 51310, 'The signed-in user is not valid.', 1;
    IF @PaymentDate IS NULL OR @PaymentDate > CONVERT(DATE, DATEADD(MINUTE, 330, GETUTCDATE()))
        THROW 51317, 'Payment date cannot be in the future.', 1;
    IF @PaymentMode NOT IN ('Cash', 'UPI', 'Card', 'Bank Transfer', 'Cheque')
        THROW 51318, 'Choose a valid payment mode.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblAcademicYears WHERE AcademicYearId = @AcademicYearId AND deludt IS NULL)
        THROW 51313, 'The selected academic year is unavailable.', 1;
    IF ISJSON(@PaymentItems) <> 1 THROW 51319, 'Payment rows are invalid.', 1;

    DECLARE @Rows TABLE
    (
        FeeStructureId INT NOT NULL PRIMARY KEY,
        Amount DECIMAL(12,2) NOT NULL
    );

    INSERT @Rows (FeeStructureId, Amount)
    SELECT FeeStructureId, SUM(PayingAmount)
    FROM OPENJSON(@PaymentItems)
    WITH
    (
        FeeStructureId INT '$.feeStructureId',
        PayingAmount DECIMAL(12,2) '$.payingAmount'
    )
    WHERE FeeStructureId > 0 AND PayingAmount > 0
    GROUP BY FeeStructureId;

    IF NOT EXISTS (SELECT 1 FROM @Rows) THROW 51320, 'Enter an amount for at least one fee.', 1;

    DECLARE @CurrentClassId INT;
    SELECT @CurrentClassId = CurrentClassId
    FROM dbo.tblStudents WITH (UPDLOCK, HOLDLOCK)
    WHERE slno = @StudentSlno AND [Status] = 1 AND deludt IS NULL;

    IF @CurrentClassId IS NULL THROW 51316, 'The selected active student is unavailable.', 1;

    BEGIN TRANSACTION;

    IF EXISTS
    (
        SELECT 1
        FROM @Rows AS rowItem
        LEFT JOIN dbo.tblFeeStructures AS fee WITH (UPDLOCK, HOLDLOCK)
            ON fee.FeeStructureId = rowItem.FeeStructureId
           AND fee.AcademicYearId = @AcademicYearId
           AND fee.ClassId = @CurrentClassId
           AND fee.IsActive = 1
           AND fee.deludt IS NULL
        WHERE fee.FeeStructureId IS NULL
    )
        THROW 51321, 'One or more selected fee rows are unavailable. Reload the student dues.', 1;

    DECLARE @Outstanding TABLE
    (
        FeeStructureId INT NOT NULL PRIMARY KEY,
        DueAmount DECIMAL(12,2) NOT NULL
    );

    INSERT @Outstanding (FeeStructureId, DueAmount)
    SELECT rowItem.FeeStructureId, fee.Amount - ISNULL(paid.PaidAmount, 0)
    FROM @Rows AS rowItem
    INNER JOIN dbo.tblFeeStructures AS fee WITH (UPDLOCK, HOLDLOCK) ON fee.FeeStructureId = rowItem.FeeStructureId
    LEFT JOIN
    (
        SELECT paymentItem.FeeStructureId, SUM(paymentItem.Amount) AS PaidAmount
        FROM dbo.tblFeePaymentItems AS paymentItem WITH (UPDLOCK, HOLDLOCK)
        INNER JOIN dbo.tblFeePayments AS payment WITH (UPDLOCK, HOLDLOCK)
            ON payment.PaymentId = paymentItem.PaymentId
           AND payment.StudentSlno = @StudentSlno
           AND payment.AcademicYearId = @AcademicYearId
           AND payment.deludt IS NULL
        GROUP BY paymentItem.FeeStructureId
    ) AS paid ON paid.FeeStructureId = rowItem.FeeStructureId;

    IF EXISTS
    (
        SELECT 1 FROM @Rows AS rowItem
        INNER JOIN @Outstanding AS due ON due.FeeStructureId = rowItem.FeeStructureId
        WHERE due.DueAmount <= 0 OR rowItem.Amount > due.DueAmount
    )
        THROW 51322, 'A payment amount is greater than the current outstanding fee. Reload the student dues.', 1;

    DECLARE @TotalAmount DECIMAL(12,2) = (SELECT SUM(Amount) FROM @Rows),
            @PaymentId INT,
            @ReceiptNo VARCHAR(30);

    INSERT dbo.tblFeePayments
        (AcademicYearId, StudentSlno, PaymentDate, PaymentMode, ReferenceNo, Remarks, TotalAmount, createby)
    VALUES
        (@AcademicYearId, @StudentSlno, @PaymentDate, @PaymentMode, @ReferenceNo, @Remarks, @TotalAmount, @ActorSerial);

    SET @PaymentId = CONVERT(INT, SCOPE_IDENTITY());
    SET @ReceiptNo = CONCAT('RCT-', CONVERT(CHAR(8), @PaymentDate, 112), '-', RIGHT(CONCAT('000000', @PaymentId), 6));

    UPDATE dbo.tblFeePayments SET ReceiptNo = @ReceiptNo WHERE PaymentId = @PaymentId;

    INSERT dbo.tblFeePaymentItems (PaymentId, FeeStructureId, Amount)
    SELECT @PaymentId, FeeStructureId, Amount FROM @Rows;

    COMMIT TRANSACTION;
    SELECT @ReceiptNo;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_FeeDueReport_List
    @AcademicYearId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH FeeRows AS
    (
        SELECT student.slno AS StudentSlno, student.AdmissionNo, student.FullName AS StudentName,
               class.ClassName, fee.FeeStructureId, fee.Amount
        FROM dbo.tblStudents AS student
        INNER JOIN dbo.tblclasses AS class ON class.slno = student.CurrentClassId AND class.deluid IS NULL
        INNER JOIN dbo.tblFeeStructures AS fee
            ON fee.ClassId = student.CurrentClassId AND fee.IsActive = 1 AND fee.deludt IS NULL
        WHERE student.[Status] = 1 AND student.deludt IS NULL
          AND (@AcademicYearId IS NULL OR fee.AcademicYearId = @AcademicYearId)
    ),
    PaidRows AS
    (
        SELECT payment.StudentSlno, paymentItem.FeeStructureId, SUM(paymentItem.Amount) AS PaidAmount
        FROM dbo.tblFeePayments AS payment
        INNER JOIN dbo.tblFeePaymentItems AS paymentItem ON paymentItem.PaymentId = payment.PaymentId
        WHERE payment.deludt IS NULL
          AND (@AcademicYearId IS NULL OR payment.AcademicYearId = @AcademicYearId)
        GROUP BY payment.StudentSlno, paymentItem.FeeStructureId
    )
    SELECT fee.StudentSlno, fee.AdmissionNo, fee.StudentName, fee.ClassName,
           SUM(fee.Amount) AS TotalFee,
           SUM(ISNULL(paid.PaidAmount, 0)) AS PaidAmount,
           SUM(fee.Amount - ISNULL(paid.PaidAmount, 0)) AS DueAmount
    FROM FeeRows AS fee
    LEFT JOIN PaidRows AS paid ON paid.StudentSlno = fee.StudentSlno AND paid.FeeStructureId = fee.FeeStructureId
    GROUP BY fee.StudentSlno, fee.AdmissionNo, fee.StudentName, fee.ClassName
    HAVING SUM(fee.Amount - ISNULL(paid.PaidAmount, 0)) > 0
    ORDER BY fee.ClassName, fee.StudentName, fee.AdmissionNo;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_FeeReceipts_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT payment.PaymentId, payment.ReceiptNo, payment.PaymentDate, payment.PaymentMode, payment.ReferenceNo,
           payment.Remarks, year.AcademicYearName, student.AdmissionNo, student.FullName AS StudentName,
           class.ClassName, payment.TotalAmount
    FROM dbo.tblFeePayments AS payment
    INNER JOIN dbo.tblAcademicYears AS year ON year.AcademicYearId = payment.AcademicYearId
    INNER JOIN dbo.tblStudents AS student ON student.slno = payment.StudentSlno
    INNER JOIN dbo.tblclasses AS class ON class.slno = student.CurrentClassId
    WHERE payment.deludt IS NULL
    ORDER BY payment.PaymentDate DESC, payment.PaymentId DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_FeeReceipt_Get
    @PaymentId INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT payment.PaymentId, payment.ReceiptNo, payment.PaymentDate, payment.PaymentMode, payment.ReferenceNo,
           payment.Remarks, year.AcademicYearName, student.AdmissionNo, student.FullName AS StudentName,
           class.ClassName, payment.TotalAmount
    FROM dbo.tblFeePayments AS payment
    INNER JOIN dbo.tblAcademicYears AS year ON year.AcademicYearId = payment.AcademicYearId
    INNER JOIN dbo.tblStudents AS student ON student.slno = payment.StudentSlno
    INNER JOIN dbo.tblclasses AS class ON class.slno = student.CurrentClassId
    WHERE payment.PaymentId = @PaymentId AND payment.deludt IS NULL;

    SELECT fee.FeeName, item.Amount
    FROM dbo.tblFeePaymentItems AS item
    INNER JOIN dbo.tblFeeStructures AS fee ON fee.FeeStructureId = item.FeeStructureId
    WHERE item.PaymentId = @PaymentId
    ORDER BY fee.FeeName, item.PaymentItemId;
END;
GO

/* The Finance root is a folder; each child page has its own access right. */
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
    THROW 51330, 'No active Administrator user was found.', 1;

SELECT @FolderPathId = PathId, @FolderPageSettingId = PageSettingId
FROM dbo.ModulePath
WHERE ApplicationId = 1 AND deludt IS NULL AND LOWER(PathName) = '/finance';

IF @FolderPathId IS NOT NULL
BEGIN
    UPDATE dbo.ModulePath
    SET PathName = '#', PathLowerName = '#', IsLeafNode = 0, FullPath = 'Finance',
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
      AND PageName = 'Finance' AND HierarchyId IS NULL;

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
            (@FolderPageSettingId, 1, NULL, 'Finance', 'fi fi-rr-money-bill-wave', '#', '#',
             NEWID(), 0, 0, 5, 6, 'Finance', 1, @Now, @ActorSerial);
        SET @FolderPathId = CONVERT(INT, SCOPE_IDENTITY());
    END;
END;

DECLARE @Pages TABLE
(
    PageName VARCHAR(100) NOT NULL,
    PathName VARCHAR(400) NOT NULL,
    PageSystemName VARCHAR(64) NOT NULL,
    SequenceId INT NOT NULL,
    CanAdd BIT NOT NULL
);

INSERT @Pages (PageName, PathName, PageSystemName, SequenceId, CanAdd)
VALUES
    ('Fee Structure', '/Finance/FeeStructure', 'fi fi-rr-money-bill-wave', 1, 1),
    ('Fee Collection', '/Finance/FeeCollection', 'fi fi-rr-hand-holding-usd', 2, 1),
    ('Due Report', '/Finance/DueReport', 'fi fi-rr-chart-histogram', 3, 0),
    ('Receipt', '/Finance/Receipts', 'fi fi-rr-receipt', 4, 0);

DECLARE @PageName VARCHAR(100), @PathName VARCHAR(400), @Icon VARCHAR(64), @SequenceId INT, @CanAdd BIT,
        @PathId INT, @PageSettingId INT;
DECLARE finance_page_cursor CURSOR LOCAL FAST_FORWARD FOR
    SELECT PageName, PathName, PageSystemName, SequenceId, CanAdd FROM @Pages ORDER BY SequenceId;

OPEN finance_page_cursor;
FETCH NEXT FROM finance_page_cursor INTO @PageName, @PathName, @Icon, @SequenceId, @CanAdd;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @PathId = NULL;
    SELECT @PathId = PathId FROM dbo.ModulePath
    WHERE ApplicationId = 1 AND deludt IS NULL AND LOWER(PathName) = LOWER(@PathName);

    IF @PathId IS NULL
    BEGIN
        INSERT dbo.PageSetting
            (IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport, [Approve 1], [approve 2], UniqueKey, CreatedBy, CreatedDt)
        VALUES (@CanAdd, 1, 1, 0, 0, 0, 0, 0, NEWID(), @ActorSerial, @Now);
        SET @PageSettingId = CONVERT(INT, SCOPE_IDENTITY());

        INSERT dbo.ModulePath
            (PageSettingId, ApplicationId, HierarchyId, PageName, PageSystemName, PathName, PathLowerName,
             UniqueKey, LastLogNo, IsLeafNode, LabelId, SequenceId, FullPath, IsActive, createDate, createBy)
        VALUES
            (@PageSettingId, 1, @FolderPathId, @PageName, @Icon, @PathName, LOWER(@PathName),
             NEWID(), 0, 1, 5, @SequenceId, CONCAT('Finance >> ', @PageName), 1, @Now, @ActorSerial);
        SET @PathId = CONVERT(INT, SCOPE_IDENTITY());
    END;

    INSERT dbo.PageInRole
        (UserId, PathId, DesignationId, IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport,
         Approve1, Approve2, [Type], UniqueKey, LastLogNo, createby, createdt)
    SELECT DISTINCT u.slno, @PathId, 0, @CanAdd, 1, 1, 0, 0, 0, 0, 0, 1, NEWID(), 0, @ActorSerial, @Now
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

    FETCH NEXT FROM finance_page_cursor INTO @PageName, @PathName, @Icon, @SequenceId, @CanAdd;
END;

CLOSE finance_page_cursor;
DEALLOCATE finance_page_cursor;
COMMIT TRANSACTION;
GO
