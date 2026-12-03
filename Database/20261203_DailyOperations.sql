/* Daily Operations: attendance, homework, timetable, menu, and rights. */
/* Older databases created PageSystemName as VARCHAR(20); Flaticon icon keys need more space. */
IF COL_LENGTH(N'dbo.ModulePath', N'PageSystemName') BETWEEN 1 AND 63
    ALTER TABLE dbo.ModulePath ALTER COLUMN PageSystemName VARCHAR(64) NOT NULL;
GO

IF OBJECT_ID(N'dbo.tblStudentAttendance', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblStudentAttendance
    (
        AttendanceId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblStudentAttendance PRIMARY KEY,
        AcademicYearId INT NOT NULL,
        StudentSlno INT NOT NULL,
        AttendanceDate DATE NOT NULL,
        [Status] TINYINT NOT NULL,
        Remarks NVARCHAR(250) NULL,
        createby INT NOT NULL,
        createdt DATETIME2(0) NOT NULL CONSTRAINT DF_tblStudentAttendance_Createdt DEFAULT (DATEADD(MINUTE, 330, GETUTCDATE())),
        lmodifyby INT NULL,
        lmodifydt DATETIME2(0) NULL,
        RowVersion ROWVERSION NOT NULL,
        CONSTRAINT UQ_tblStudentAttendance UNIQUE (AcademicYearId, StudentSlno, AttendanceDate),
        CONSTRAINT CK_tblStudentAttendance_Status CHECK ([Status] IN (1, 2, 3, 4)),
        CONSTRAINT FK_tblStudentAttendance_Year FOREIGN KEY (AcademicYearId) REFERENCES dbo.tblAcademicYears(AcademicYearId),
        CONSTRAINT FK_tblStudentAttendance_Student FOREIGN KEY (StudentSlno) REFERENCES dbo.tblStudents(slno)
    );
    CREATE INDEX IX_tblStudentAttendance_Date ON dbo.tblStudentAttendance(AcademicYearId, AttendanceDate, StudentSlno);
END;
GO

IF OBJECT_ID(N'dbo.tblHomework', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblHomework
    (
        HomeworkId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblHomework PRIMARY KEY,
        AcademicYearId INT NOT NULL,
        ClassId INT NOT NULL,
        SectionId INT NULL,
        SubjectId INT NOT NULL,
        Title NVARCHAR(150) NOT NULL,
        Description NVARCHAR(2000) NULL,
        AssignedDate DATE NOT NULL,
        DueDate DATE NOT NULL,
        createby INT NOT NULL,
        createdt DATETIME2(0) NOT NULL CONSTRAINT DF_tblHomework_Createdt DEFAULT (DATEADD(MINUTE, 330, GETUTCDATE())),
        lmodifyby INT NULL,
        lmodifydt DATETIME2(0) NULL,
        deluid INT NULL,
        deludt DATETIME2(0) NULL,
        RowVersion ROWVERSION NOT NULL,
        CONSTRAINT CK_tblHomework_Dates CHECK (DueDate >= AssignedDate),
        CONSTRAINT FK_tblHomework_Year FOREIGN KEY (AcademicYearId) REFERENCES dbo.tblAcademicYears(AcademicYearId),
        CONSTRAINT FK_tblHomework_Class FOREIGN KEY (ClassId) REFERENCES dbo.tblclasses(slno),
        CONSTRAINT FK_tblHomework_Section FOREIGN KEY (SectionId) REFERENCES dbo.tblClassSections(SectionId),
        CONSTRAINT FK_tblHomework_Subject FOREIGN KEY (SubjectId) REFERENCES dbo.tblSubjects(SubjectId)
    );
    CREATE INDEX IX_tblHomework_List ON dbo.tblHomework(AcademicYearId, ClassId, DueDate) WHERE deludt IS NULL;
END;
GO

IF OBJECT_ID(N'dbo.tblTimetable', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblTimetable
    (
        TimetableId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblTimetable PRIMARY KEY,
        AcademicYearId INT NOT NULL,
        ClassId INT NOT NULL,
        SectionId INT NULL,
        SubjectId INT NOT NULL,
        DayOfWeek TINYINT NOT NULL,
        PeriodNo TINYINT NOT NULL,
        StartTime TIME NULL,
        EndTime TIME NULL,
        RoomName NVARCHAR(50) NULL,
        IsActive BIT NOT NULL CONSTRAINT DF_tblTimetable_IsActive DEFAULT (1),
        createby INT NOT NULL,
        createdt DATETIME2(0) NOT NULL CONSTRAINT DF_tblTimetable_Createdt DEFAULT (DATEADD(MINUTE, 330, GETUTCDATE())),
        lmodifyby INT NULL,
        lmodifydt DATETIME2(0) NULL,
        deluid INT NULL,
        deludt DATETIME2(0) NULL,
        RowVersion ROWVERSION NOT NULL,
        CONSTRAINT CK_tblTimetable_Day CHECK (DayOfWeek BETWEEN 1 AND 7),
        CONSTRAINT CK_tblTimetable_Period CHECK (PeriodNo BETWEEN 1 AND 12),
        CONSTRAINT CK_tblTimetable_Time CHECK (StartTime IS NULL OR EndTime IS NULL OR EndTime > StartTime),
        CONSTRAINT FK_tblTimetable_Year FOREIGN KEY (AcademicYearId) REFERENCES dbo.tblAcademicYears(AcademicYearId),
        CONSTRAINT FK_tblTimetable_Class FOREIGN KEY (ClassId) REFERENCES dbo.tblclasses(slno),
        CONSTRAINT FK_tblTimetable_Section FOREIGN KEY (SectionId) REFERENCES dbo.tblClassSections(SectionId),
        CONSTRAINT FK_tblTimetable_Subject FOREIGN KEY (SubjectId) REFERENCES dbo.tblSubjects(SubjectId)
    );
    CREATE INDEX IX_tblTimetable_Conflict ON dbo.tblTimetable(AcademicYearId, ClassId, SectionId, DayOfWeek, PeriodNo) WHERE deludt IS NULL AND IsActive = 1;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Attendance_Load
    @AcademicYearId INT,
    @ClassId INT,
    @SectionId INT = NULL,
    @AttendanceDate DATE
AS
BEGIN
    SET NOCOUNT ON;
    SELECT s.slno AS StudentSlno, s.AdmissionNo,
           s.FullName AS StudentName, section.SectionName, s.RollNo,
           ISNULL(a.[Status], 1) AS [Status], a.Remarks
    FROM dbo.tblStudents AS s
    LEFT JOIN dbo.tblClassSections AS section ON section.SectionId = s.CurrentSectionId AND section.deludt IS NULL
    LEFT JOIN dbo.tblStudentAttendance AS a ON a.StudentSlno = s.slno AND a.AcademicYearId = @AcademicYearId
        AND a.AttendanceDate = @AttendanceDate
    WHERE s.CurrentClassId = @ClassId AND s.[Status] = 1 AND s.deludt IS NULL
      AND (@SectionId IS NULL OR s.CurrentSectionId = @SectionId)
    ORDER BY ISNULL(s.RollNo, 2147483647), s.FullName, s.slno;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Attendance_Save
    @AcademicYearId INT,
    @ClassId INT,
    @SectionId INT = NULL,
    @AttendanceDate DATE,
    @AttendanceRows NVARCHAR(MAX),
    @ActorSerial INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @ActorSerial <= 0 THROW 51270, 'The signed-in user is not valid.', 1;
    IF @AttendanceDate > CAST(DATEADD(MINUTE, 330, GETUTCDATE()) AS DATE) THROW 51271, 'Attendance cannot be marked for a future date.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblAcademicYears WHERE AcademicYearId = @AcademicYearId AND deludt IS NULL) THROW 51272, 'The academic year is unavailable.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblclasses WHERE slno = @ClassId AND deluid IS NULL) THROW 51273, 'The class is unavailable.', 1;
    IF @SectionId IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.tblClassSections WHERE SectionId = @SectionId AND ClassId = @ClassId AND IsActive = 1 AND deludt IS NULL) THROW 51274, 'The selected section is unavailable for this class.', 1;
    IF ISJSON(@AttendanceRows) <> 1 THROW 51275, 'Attendance rows are invalid.', 1;

    DECLARE @Rows TABLE (StudentSlno INT NOT NULL PRIMARY KEY, [Status] TINYINT NOT NULL, Remarks NVARCHAR(250) NULL);
    INSERT @Rows (StudentSlno, [Status], Remarks)
    SELECT StudentSlno, MAX([Status]), MAX(NULLIF(LTRIM(RTRIM(Remarks)), N''))
    FROM OPENJSON(@AttendanceRows)
    WITH (StudentSlno INT '$.studentSlno', [Status] TINYINT '$.status', Remarks NVARCHAR(250) '$.remarks')
    WHERE StudentSlno > 0
    GROUP BY StudentSlno;

    IF NOT EXISTS (SELECT 1 FROM @Rows) OR EXISTS (SELECT 1 FROM @Rows WHERE [Status] NOT BETWEEN 1 AND 4)
        THROW 51275, 'Attendance rows are invalid.', 1;

    BEGIN TRANSACTION;
    IF EXISTS
    (
        SELECT 1 FROM @Rows AS r LEFT JOIN dbo.tblStudents AS s WITH (UPDLOCK, HOLDLOCK)
            ON s.slno = r.StudentSlno AND s.CurrentClassId = @ClassId AND s.[Status] = 1 AND s.deludt IS NULL
            AND (@SectionId IS NULL OR s.CurrentSectionId = @SectionId)
        WHERE s.slno IS NULL
    ) THROW 51276, 'One or more selected students are not active in the selected class. Refresh and try again.', 1;

    IF EXISTS
    (
        SELECT 1 FROM dbo.tblStudents AS s WITH (UPDLOCK, HOLDLOCK)
        WHERE s.CurrentClassId = @ClassId AND s.[Status] = 1 AND s.deludt IS NULL
          AND (@SectionId IS NULL OR s.CurrentSectionId = @SectionId)
          AND NOT EXISTS (SELECT 1 FROM @Rows WHERE StudentSlno = s.slno)
    ) THROW 51277, 'Attendance must include every active student in the selected class.', 1;

    UPDATE existing SET [Status] = rows.[Status], Remarks = rows.Remarks, lmodifyby = @ActorSerial, lmodifydt = DATEADD(MINUTE, 330, GETUTCDATE())
    FROM dbo.tblStudentAttendance AS existing INNER JOIN @Rows AS rows ON rows.StudentSlno = existing.StudentSlno
    WHERE existing.AcademicYearId = @AcademicYearId AND existing.AttendanceDate = @AttendanceDate;

    INSERT dbo.tblStudentAttendance (AcademicYearId, StudentSlno, AttendanceDate, [Status], Remarks, createby)
    SELECT @AcademicYearId, rows.StudentSlno, @AttendanceDate, rows.[Status], rows.Remarks, @ActorSerial
    FROM @Rows AS rows
    WHERE NOT EXISTS (SELECT 1 FROM dbo.tblStudentAttendance AS existing WHERE existing.AcademicYearId = @AcademicYearId AND existing.StudentSlno = rows.StudentSlno AND existing.AttendanceDate = @AttendanceDate);

    COMMIT TRANSACTION;
    SELECT COUNT(*) FROM @Rows;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Homework_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT h.HomeworkId, ay.AcademicYearName, c.ClassName, section.SectionName, subject.SubjectName,
           h.Title, h.Description, h.AssignedDate, h.DueDate
    FROM dbo.tblHomework AS h
    INNER JOIN dbo.tblAcademicYears AS ay ON ay.AcademicYearId = h.AcademicYearId
    INNER JOIN dbo.tblclasses AS c ON c.slno = h.ClassId
    INNER JOIN dbo.tblSubjects AS subject ON subject.SubjectId = h.SubjectId
    LEFT JOIN dbo.tblClassSections AS section ON section.SectionId = h.SectionId
    WHERE h.deludt IS NULL
    ORDER BY h.DueDate DESC, h.HomeworkId DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Homework_Create
    @AcademicYearId INT, @ClassId INT, @SectionId INT = NULL, @SubjectId INT,
    @Title NVARCHAR(150), @Description NVARCHAR(2000) = NULL, @AssignedDate DATE, @DueDate DATE, @ActorSerial INT
AS
BEGIN
    SET NOCOUNT ON;
    SET @Title = LTRIM(RTRIM(@Title)); SET @Description = NULLIF(LTRIM(RTRIM(@Description)), N'');
    IF @ActorSerial <= 0 THROW 51270, 'The signed-in user is not valid.', 1;
    IF @Title = '' THROW 51278, 'Homework title is required.', 1;
    IF @DueDate < @AssignedDate THROW 51279, 'Due date cannot be before assigned date.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblClassSubjects WHERE AcademicYearId=@AcademicYearId AND ClassId=@ClassId AND SubjectId=@SubjectId AND deludt IS NULL) THROW 51280, 'This subject is not mapped to the selected class and academic year.', 1;
    IF @SectionId IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.tblClassSections WHERE SectionId=@SectionId AND ClassId=@ClassId AND IsActive=1 AND deludt IS NULL) THROW 51274, 'The selected section is unavailable for this class.', 1;
    INSERT dbo.tblHomework (AcademicYearId, ClassId, SectionId, SubjectId, Title, Description, AssignedDate, DueDate, createby)
    VALUES (@AcademicYearId, @ClassId, @SectionId, @SubjectId, @Title, @Description, @AssignedDate, @DueDate, @ActorSerial);
    SELECT CONVERT(INT, SCOPE_IDENTITY());
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Timetable_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT t.TimetableId, ay.AcademicYearName, c.ClassName, section.SectionName, subject.SubjectName,
           t.DayOfWeek, t.PeriodNo, t.StartTime, t.EndTime, t.RoomName
    FROM dbo.tblTimetable AS t
    INNER JOIN dbo.tblAcademicYears AS ay ON ay.AcademicYearId = t.AcademicYearId
    INNER JOIN dbo.tblclasses AS c ON c.slno = t.ClassId
    INNER JOIN dbo.tblSubjects AS subject ON subject.SubjectId = t.SubjectId
    LEFT JOIN dbo.tblClassSections AS section ON section.SectionId = t.SectionId
    WHERE t.deludt IS NULL AND t.IsActive = 1
    ORDER BY ay.StartDate DESC, c.ClassName, t.DayOfWeek, t.PeriodNo;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Timetable_Create
    @AcademicYearId INT, @ClassId INT, @SectionId INT = NULL, @SubjectId INT,
    @DayOfWeek TINYINT, @PeriodNo TINYINT, @StartTime TIME = NULL, @EndTime TIME = NULL,
    @RoomName NVARCHAR(50) = NULL, @ActorSerial INT
AS
BEGIN
    SET NOCOUNT ON;
    SET @RoomName = NULLIF(LTRIM(RTRIM(@RoomName)), N'');
    IF @ActorSerial <= 0 THROW 51270, 'The signed-in user is not valid.', 1;
    IF @DayOfWeek NOT BETWEEN 1 AND 7 OR @PeriodNo NOT BETWEEN 1 AND 12 THROW 51281, 'Choose a valid day and period.', 1;
    IF @StartTime IS NOT NULL AND @EndTime IS NOT NULL AND @EndTime <= @StartTime THROW 51282, 'End time must be after start time.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblClassSubjects WHERE AcademicYearId=@AcademicYearId AND ClassId=@ClassId AND SubjectId=@SubjectId AND deludt IS NULL) THROW 51280, 'This subject is not mapped to the selected class and academic year.', 1;
    IF @SectionId IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.tblClassSections WHERE SectionId=@SectionId AND ClassId=@ClassId AND IsActive=1 AND deludt IS NULL) THROW 51274, 'The selected section is unavailable for this class.', 1;
    IF EXISTS (SELECT 1 FROM dbo.tblTimetable WHERE AcademicYearId=@AcademicYearId AND ClassId=@ClassId AND DayOfWeek=@DayOfWeek AND PeriodNo=@PeriodNo AND IsActive=1 AND deludt IS NULL AND (SectionId IS NULL OR @SectionId IS NULL OR SectionId=@SectionId)) THROW 51283, 'A timetable period already exists for this class, section, day, and period.', 1;
    INSERT dbo.tblTimetable (AcademicYearId, ClassId, SectionId, SubjectId, DayOfWeek, PeriodNo, StartTime, EndTime, RoomName, createby)
    VALUES (@AcademicYearId, @ClassId, @SectionId, @SubjectId, @DayOfWeek, @PeriodNo, @StartTime, @EndTime, @RoomName, @ActorSerial);
    SELECT CONVERT(INT, SCOPE_IDENTITY());
END;
GO

IF OBJECT_ID(N'dbo.ModulePath', N'U') IS NULL OR OBJECT_ID(N'dbo.PageSetting', N'U') IS NULL OR OBJECT_ID(N'dbo.PageInRole', N'U') IS NULL
    THROW 51284, 'Page management tables are unavailable. Apply the Page and PageInRole scripts first.', 1;
GO

DECLARE @PathId INT, @PageSettingId INT, @ActorSerial INT, @Now DATETIME2(7) = SYSUTCDATETIME();
SELECT @ActorSerial = MIN(u.slno)
FROM dbo.tblUsers AS u
INNER JOIN dbo.tblUserRoles AS ur ON ur.UserId = u.Id
INNER JOIN dbo.tblRoles AS r ON r.Id = ur.RoleId
WHERE u.IsActive = 1 AND u.deludt IS NULL AND r.NormalizedName IN ('ADMIN', 'ADMINISTRATOR', 'SUPER ADMIN');

IF ISNULL(@ActorSerial, 0) <= 0 THROW 51285, 'No active Administrator user was found.', 1;

SELECT @PathId = PathId FROM dbo.ModulePath WHERE ApplicationId = 1 AND deludt IS NULL AND LOWER(PathName) = '/dailyoperations';
IF @PathId IS NULL
BEGIN
    INSERT dbo.PageSetting (IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport, [Approve 1], [approve 2], UniqueKey, CreatedBy, CreatedDt)
    VALUES (1, 1, 1, 0, 0, 0, 0, 0, NEWID(), @ActorSerial, @Now);
    SET @PageSettingId = CONVERT(INT, SCOPE_IDENTITY());
    INSERT dbo.ModulePath (PageSettingId, ApplicationId, HierarchyId, PageName, PageSystemName, PathName, PathLowerName,
        UniqueKey, LastLogNo, IsLeafNode, LabelId, SequenceId, FullPath, IsActive, createDate, createBy)
    VALUES (@PageSettingId, 1, NULL, 'Daily Operations', 'fi fi-rr-clipboard-check', '/DailyOperations', '/dailyoperations',
        NEWID(), 0, 1, 4, 5, 'Daily Operations', 1, @Now, @ActorSerial);
    SET @PathId = CONVERT(INT, SCOPE_IDENTITY());
END;

INSERT dbo.PageInRole (UserId, PathId, DesignationId, IsAdd, IsEdit, IsRead, IsDelete, IsImport, IsExport, Approve1, Approve2, [Type], UniqueKey, LastLogNo, createby, createdt)
SELECT DISTINCT u.slno, @PathId, 0, 1, 1, 1, 0, 0, 0, 0, 0, 1, NEWID(), 0, @ActorSerial, @Now
FROM dbo.tblUsers AS u
INNER JOIN dbo.tblUserRoles AS ur ON ur.UserId = u.Id
INNER JOIN dbo.tblRoles AS r ON r.Id = ur.RoleId
WHERE u.IsActive = 1 AND u.deludt IS NULL AND r.NormalizedName IN ('ADMIN', 'ADMINISTRATOR', 'SUPER ADMIN')
  AND NOT EXISTS (SELECT 1 FROM dbo.PageInRole AS existing WHERE existing.UserId = u.slno AND existing.PathId = @PathId AND existing.DesignationId = 0);
GO

IF OBJECT_ID(N'dbo.tblExams', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblExams
    (
        ExamId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblExams PRIMARY KEY,
        AcademicYearId INT NOT NULL,
        ExamName NVARCHAR(100) NOT NULL,
        StartDate DATE NOT NULL,
        EndDate DATE NOT NULL,
        IsPublished BIT NOT NULL CONSTRAINT DF_tblExams_IsPublished DEFAULT (0),
        createby INT NOT NULL,
        createdt DATETIME2(0) NOT NULL CONSTRAINT DF_tblExams_Createdt DEFAULT (DATEADD(MINUTE, 330, GETUTCDATE())),
        lmodifyby INT NULL,
        lmodifydt DATETIME2(0) NULL,
        deluid INT NULL,
        deludt DATETIME2(0) NULL,
        RowVersion ROWVERSION NOT NULL,
        CONSTRAINT CK_tblExams_Dates CHECK (EndDate >= StartDate),
        CONSTRAINT FK_tblExams_Year FOREIGN KEY (AcademicYearId) REFERENCES dbo.tblAcademicYears(AcademicYearId)
    );
    CREATE UNIQUE INDEX UX_tblExams_Active ON dbo.tblExams(AcademicYearId, ExamName) WHERE deludt IS NULL;
END;
GO

IF OBJECT_ID(N'dbo.tblExamSchedules', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblExamSchedules
    (
        ExamScheduleId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblExamSchedules PRIMARY KEY,
        ExamId INT NOT NULL,
        ClassId INT NOT NULL,
        SubjectId INT NOT NULL,
        ExamDate DATE NOT NULL,
        MaxMarks DECIMAL(8,2) NOT NULL,
        PassMarks DECIMAL(8,2) NOT NULL,
        StartTime TIME NULL,
        EndTime TIME NULL,
        createby INT NOT NULL,
        createdt DATETIME2(0) NOT NULL CONSTRAINT DF_tblExamSchedules_Createdt DEFAULT (DATEADD(MINUTE, 330, GETUTCDATE())),
        lmodifyby INT NULL,
        lmodifydt DATETIME2(0) NULL,
        deluid INT NULL,
        deludt DATETIME2(0) NULL,
        RowVersion ROWVERSION NOT NULL,
        CONSTRAINT CK_tblExamSchedules_Marks CHECK (MaxMarks > 0 AND PassMarks >= 0 AND PassMarks <= MaxMarks),
        CONSTRAINT CK_tblExamSchedules_Time CHECK (StartTime IS NULL OR EndTime IS NULL OR EndTime > StartTime),
        CONSTRAINT FK_tblExamSchedules_Exam FOREIGN KEY (ExamId) REFERENCES dbo.tblExams(ExamId),
        CONSTRAINT FK_tblExamSchedules_Class FOREIGN KEY (ClassId) REFERENCES dbo.tblclasses(slno),
        CONSTRAINT FK_tblExamSchedules_Subject FOREIGN KEY (SubjectId) REFERENCES dbo.tblSubjects(SubjectId)
    );
    CREATE UNIQUE INDEX UX_tblExamSchedules_Active ON dbo.tblExamSchedules(ExamId, ClassId, SubjectId) WHERE deludt IS NULL;
END;
GO

IF OBJECT_ID(N'dbo.tblStudentExamMarks', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.tblStudentExamMarks
    (
        ExamMarkId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_tblStudentExamMarks PRIMARY KEY,
        ExamScheduleId INT NOT NULL,
        StudentSlno INT NOT NULL,
        ObtainedMarks DECIMAL(8,2) NULL,
        IsAbsent BIT NOT NULL CONSTRAINT DF_tblStudentExamMarks_IsAbsent DEFAULT (0),
        Remarks NVARCHAR(250) NULL,
        createby INT NOT NULL,
        createdt DATETIME2(0) NOT NULL CONSTRAINT DF_tblStudentExamMarks_Createdt DEFAULT (DATEADD(MINUTE, 330, GETUTCDATE())),
        lmodifyby INT NULL,
        lmodifydt DATETIME2(0) NULL,
        RowVersion ROWVERSION NOT NULL,
        CONSTRAINT UQ_tblStudentExamMarks UNIQUE (ExamScheduleId, StudentSlno),
        CONSTRAINT CK_tblStudentExamMarks_Value CHECK ((IsAbsent = 1 AND ObtainedMarks IS NULL) OR (IsAbsent = 0 AND ObtainedMarks IS NOT NULL AND ObtainedMarks >= 0)),
        CONSTRAINT FK_tblStudentExamMarks_Schedule FOREIGN KEY (ExamScheduleId) REFERENCES dbo.tblExamSchedules(ExamScheduleId),
        CONSTRAINT FK_tblStudentExamMarks_Student FOREIGN KEY (StudentSlno) REFERENCES dbo.tblStudents(slno)
    );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Exams_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT e.ExamId, ay.AcademicYearName, e.ExamName, e.StartDate, e.EndDate, e.IsPublished
    FROM dbo.tblExams AS e INNER JOIN dbo.tblAcademicYears AS ay ON ay.AcademicYearId = e.AcademicYearId
    WHERE e.deludt IS NULL
    ORDER BY e.IsPublished, e.StartDate DESC, e.ExamId DESC;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Exams_Create
    @AcademicYearId INT, @ExamName NVARCHAR(100), @StartDate DATE, @EndDate DATE, @ActorSerial INT
AS
BEGIN
    SET NOCOUNT ON;
    SET @ExamName = LTRIM(RTRIM(@ExamName));
    IF @ActorSerial <= 0 THROW 51286, 'The signed-in user is not valid.', 1;
    IF @ExamName = '' THROW 51287, 'Exam name is required.', 1;
    IF @EndDate < @StartDate THROW 51288, 'End date cannot be before start date.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblAcademicYears WHERE AcademicYearId = @AcademicYearId AND deludt IS NULL) THROW 51272, 'The academic year is unavailable.', 1;
    INSERT dbo.tblExams (AcademicYearId, ExamName, StartDate, EndDate, createby) VALUES (@AcademicYearId, @ExamName, @StartDate, @EndDate, @ActorSerial);
    SELECT CONVERT(INT, SCOPE_IDENTITY());
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ExamSchedules_List
AS
BEGIN
    SET NOCOUNT ON;
    SELECT es.ExamScheduleId, e.ExamId, e.ExamName, ay.AcademicYearName, c.ClassName, subject.SubjectName,
           es.ExamDate, es.MaxMarks, es.PassMarks, es.StartTime, es.EndTime
    FROM dbo.tblExamSchedules AS es
    INNER JOIN dbo.tblExams AS e ON e.ExamId = es.ExamId AND e.deludt IS NULL
    INNER JOIN dbo.tblAcademicYears AS ay ON ay.AcademicYearId = e.AcademicYearId
    INNER JOIN dbo.tblclasses AS c ON c.slno = es.ClassId
    INNER JOIN dbo.tblSubjects AS subject ON subject.SubjectId = es.SubjectId
    WHERE es.deludt IS NULL
    ORDER BY e.StartDate DESC, e.ExamName, c.ClassName, es.ExamDate, subject.SubjectName;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ExamSchedules_Create
    @ExamId INT, @ClassId INT, @SubjectId INT, @ExamDate DATE, @MaxMarks DECIMAL(8,2), @PassMarks DECIMAL(8,2),
    @StartTime TIME = NULL, @EndTime TIME = NULL, @ActorSerial INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @AcademicYearId INT, @StartDate DATE, @EndDate DATE, @IsPublished BIT;
    SELECT @AcademicYearId = AcademicYearId, @StartDate = StartDate, @EndDate = EndDate, @IsPublished = IsPublished
    FROM dbo.tblExams WHERE ExamId = @ExamId AND deludt IS NULL;
    IF @ActorSerial <= 0 THROW 51286, 'The signed-in user is not valid.', 1;
    IF @AcademicYearId IS NULL THROW 51289, 'The selected exam is unavailable.', 1;
    IF @IsPublished = 1 THROW 51289, 'Published exams cannot be changed.', 1;
    IF @ExamDate NOT BETWEEN @StartDate AND @EndDate THROW 51288, 'Exam date must be within the exam dates.', 1;
    IF @MaxMarks <= 0 OR @PassMarks < 0 OR @PassMarks > @MaxMarks THROW 51288, 'Enter valid maximum and pass marks.', 1;
    IF @StartTime IS NOT NULL AND @EndTime IS NOT NULL AND @EndTime <= @StartTime THROW 51282, 'End time must be after start time.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblClassSubjects WHERE AcademicYearId=@AcademicYearId AND ClassId=@ClassId AND SubjectId=@SubjectId AND deludt IS NULL) THROW 51280, 'This subject is not mapped to the selected class and academic year.', 1;
    IF EXISTS (SELECT 1 FROM dbo.tblExamSchedules WHERE ExamId=@ExamId AND ClassId=@ClassId AND ExamDate=@ExamDate AND deludt IS NULL AND ((StartTime IS NULL OR @StartTime IS NULL) OR (@StartTime < EndTime AND @EndTime > StartTime))) THROW 51283, 'This class already has a conflicting exam schedule.', 1;
    INSERT dbo.tblExamSchedules (ExamId, ClassId, SubjectId, ExamDate, MaxMarks, PassMarks, StartTime, EndTime, createby)
    VALUES (@ExamId, @ClassId, @SubjectId, @ExamDate, @MaxMarks, @PassMarks, @StartTime, @EndTime, @ActorSerial);
    SELECT CONVERT(INT, SCOPE_IDENTITY());
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ExamMarks_Load @ExamScheduleId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT es.ExamScheduleId, e.ExamId, e.ExamName, ay.AcademicYearName, c.ClassName, subject.SubjectName,
           es.ExamDate, es.MaxMarks, es.PassMarks, es.StartTime, es.EndTime
    FROM dbo.tblExamSchedules AS es
    INNER JOIN dbo.tblExams AS e ON e.ExamId = es.ExamId AND e.deludt IS NULL
    INNER JOIN dbo.tblAcademicYears AS ay ON ay.AcademicYearId = e.AcademicYearId
    INNER JOIN dbo.tblclasses AS c ON c.slno = es.ClassId
    INNER JOIN dbo.tblSubjects AS subject ON subject.SubjectId = es.SubjectId
    WHERE es.ExamScheduleId = @ExamScheduleId AND es.deludt IS NULL;

    SELECT s.slno AS StudentSlno, s.AdmissionNo, s.FullName AS StudentName, s.RollNo,
           m.ObtainedMarks, ISNULL(m.IsAbsent, 0) AS IsAbsent, m.Remarks
    FROM dbo.tblExamSchedules AS es
    INNER JOIN dbo.tblStudents AS s ON s.CurrentClassId = es.ClassId AND s.[Status] = 1 AND s.deludt IS NULL
    LEFT JOIN dbo.tblStudentExamMarks AS m ON m.ExamScheduleId = es.ExamScheduleId AND m.StudentSlno = s.slno
    WHERE es.ExamScheduleId = @ExamScheduleId AND es.deludt IS NULL
    ORDER BY ISNULL(s.RollNo, 2147483647), s.FullName, s.slno;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ExamMarks_Save
    @ExamScheduleId INT, @MarkRows NVARCHAR(MAX), @ActorSerial INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    DECLARE @ClassId INT, @MaxMarks DECIMAL(8,2), @Published BIT;
    SELECT @ClassId = es.ClassId, @MaxMarks = es.MaxMarks, @Published = e.IsPublished
    FROM dbo.tblExamSchedules AS es INNER JOIN dbo.tblExams AS e ON e.ExamId = es.ExamId
    WHERE es.ExamScheduleId = @ExamScheduleId AND es.deludt IS NULL AND e.deludt IS NULL;
    IF @ActorSerial <= 0 THROW 51286, 'The signed-in user is not valid.', 1;
    IF @ClassId IS NULL THROW 51289, 'The exam schedule is unavailable.', 1;
    IF @Published = 1 THROW 51289, 'Published exam marks cannot be changed.', 1;
    IF ISJSON(@MarkRows) <> 1 THROW 51275, 'Marks rows are invalid.', 1;
    DECLARE @Rows TABLE (StudentSlno INT NOT NULL PRIMARY KEY, ObtainedMarks DECIMAL(8,2) NULL, IsAbsent BIT NOT NULL, Remarks NVARCHAR(250) NULL);
    INSERT @Rows (StudentSlno, ObtainedMarks, IsAbsent, Remarks)
    SELECT StudentSlno,
           CASE WHEN MAX(CONVERT(TINYINT, IsAbsent)) = 1 THEN NULL ELSE MAX(ObtainedMarks) END,
           CONVERT(BIT, MAX(CONVERT(TINYINT, IsAbsent))),
           MAX(NULLIF(LTRIM(RTRIM(Remarks)), N''))
    FROM OPENJSON(@MarkRows) WITH (StudentSlno INT '$.studentSlno', ObtainedMarks DECIMAL(8,2) '$.obtainedMarks', IsAbsent BIT '$.isAbsent', Remarks NVARCHAR(250) '$.remarks')
    WHERE StudentSlno > 0 GROUP BY StudentSlno;
    IF NOT EXISTS (SELECT 1 FROM @Rows) OR EXISTS (SELECT 1 FROM @Rows WHERE (IsAbsent=0 AND (ObtainedMarks IS NULL OR ObtainedMarks < 0 OR ObtainedMarks > @MaxMarks))) THROW 51275, 'Enter valid marks or mark the student absent.', 1;
    BEGIN TRANSACTION;
    IF EXISTS (SELECT 1 FROM @Rows r LEFT JOIN dbo.tblStudents s WITH (UPDLOCK,HOLDLOCK) ON s.slno=r.StudentSlno AND s.CurrentClassId=@ClassId AND s.[Status]=1 AND s.deludt IS NULL WHERE s.slno IS NULL) THROW 51276, 'One or more students are unavailable. Refresh and try again.', 1;
    IF EXISTS (SELECT 1 FROM dbo.tblStudents s WITH (UPDLOCK,HOLDLOCK) WHERE s.CurrentClassId=@ClassId AND s.[Status]=1 AND s.deludt IS NULL AND NOT EXISTS (SELECT 1 FROM @Rows r WHERE r.StudentSlno=s.slno)) THROW 51277, 'Marks must include every active student in the class.', 1;
    UPDATE marks SET ObtainedMarks=rows.ObtainedMarks, IsAbsent=rows.IsAbsent, Remarks=rows.Remarks, lmodifyby=@ActorSerial, lmodifydt=DATEADD(MINUTE,330,GETUTCDATE()) FROM dbo.tblStudentExamMarks marks INNER JOIN @Rows rows ON rows.StudentSlno=marks.StudentSlno WHERE marks.ExamScheduleId=@ExamScheduleId;
    INSERT dbo.tblStudentExamMarks (ExamScheduleId, StudentSlno, ObtainedMarks, IsAbsent, Remarks, createby) SELECT @ExamScheduleId, StudentSlno, ObtainedMarks, IsAbsent, Remarks, @ActorSerial FROM @Rows rows WHERE NOT EXISTS (SELECT 1 FROM dbo.tblStudentExamMarks marks WHERE marks.ExamScheduleId=@ExamScheduleId AND marks.StudentSlno=rows.StudentSlno);
    COMMIT TRANSACTION;
    SELECT COUNT(*) FROM @Rows;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Exams_Publish @ExamId INT, @ActorSerial INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF @ActorSerial <= 0 THROW 51286, 'The signed-in user is not valid.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblExams WHERE ExamId=@ExamId AND deludt IS NULL AND IsPublished=0) THROW 51289, 'The exam is unavailable or already published.', 1;
    IF NOT EXISTS (SELECT 1 FROM dbo.tblExamSchedules WHERE ExamId=@ExamId AND deludt IS NULL) THROW 51289, 'Add at least one exam schedule before publishing.', 1;
    IF EXISTS (SELECT 1 FROM dbo.tblExamSchedules es INNER JOIN dbo.tblStudents s ON s.CurrentClassId=es.ClassId AND s.[Status]=1 AND s.deludt IS NULL LEFT JOIN dbo.tblStudentExamMarks m ON m.ExamScheduleId=es.ExamScheduleId AND m.StudentSlno=s.slno WHERE es.ExamId=@ExamId AND es.deludt IS NULL AND m.ExamMarkId IS NULL) THROW 51289, 'Enter marks for every active student before publishing.', 1;
    UPDATE dbo.tblExams SET IsPublished=1, lmodifyby=@ActorSerial, lmodifydt=DATEADD(MINUTE,330,GETUTCDATE()) WHERE ExamId=@ExamId;
    SELECT 1;
END;
GO
