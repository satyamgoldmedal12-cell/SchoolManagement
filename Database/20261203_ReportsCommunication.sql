/* Run after SIS and Daily Operations scripts. */
CREATE OR ALTER PROCEDURE dbo.usp_ReportCard_Load @ExamId INT,@StudentSlno INT AS
BEGIN
 SET NOCOUNT ON;
 SELECT s.FullName StudentName,s.AdmissionNo,e.ExamName FROM dbo.tblStudents s CROSS JOIN dbo.tblExams e WHERE s.slno=@StudentSlno AND s.deludt IS NULL AND e.ExamId=@ExamId AND e.IsPublished=1 AND e.deludt IS NULL;
 SELECT sub.SubjectName,es.MaxMarks,es.PassMarks,m.ObtainedMarks,m.IsAbsent FROM dbo.tblExamSchedules es INNER JOIN dbo.tblSubjects sub ON sub.SubjectId=es.SubjectId INNER JOIN dbo.tblStudentExamMarks m ON m.ExamScheduleId=es.ExamScheduleId AND m.StudentSlno=@StudentSlno WHERE es.ExamId=@ExamId AND es.deludt IS NULL ORDER BY sub.SubjectName;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_StudentParentReports_List AS
BEGIN
 SET NOCOUNT ON;
 SELECT s.slno StudentSlno,s.AdmissionNo,s.FullName StudentName,c.ClassName,s.Email StudentEmail,g.GuardianName ParentName,g.Email ParentEmail FROM dbo.tblStudents s INNER JOIN dbo.tblclasses c ON c.slno=s.CurrentClassId OUTER APPLY(SELECT TOP(1) GuardianName,Email FROM dbo.tblStudentGuardians WHERE StudentSlno=s.slno AND deludt IS NULL ORDER BY IsPrimaryContact DESC,slno) g WHERE s.Status=1 AND s.deludt IS NULL ORDER BY c.ClassName,s.FullName;
END;
GO
/* Add these ModulePath entries from your Page Create screen, then assign PageInRole rights:
 Reports (folder #)
 /Reports/ReportCard          Report Card
 /Reports/StudentParentReports Student / Parent Reports
 /Reports/Notifications       Email Notifications
*/
