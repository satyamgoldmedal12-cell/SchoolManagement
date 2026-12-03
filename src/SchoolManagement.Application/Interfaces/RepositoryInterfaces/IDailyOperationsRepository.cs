using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.RepositoryInterfaces;

public interface IDailyOperationsRepository
{
    Task<IReadOnlyList<AttendanceStudentRow>> LoadAttendanceAsync(int academicYearId, int classId, int? sectionId, DateTime date, CancellationToken cancellationToken = default);
    Task<OperationResult> SaveAttendanceAsync(DailyAttendanceViewModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<HomeworkItem>> ListHomeworkAsync(CancellationToken cancellationToken = default);
    Task<OperationResult> CreateHomeworkAsync(HomeworkCreateModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<TimetableItem>> ListTimetableAsync(CancellationToken cancellationToken = default);
    Task<OperationResult> CreateTimetableAsync(TimetableCreateModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<ExamItem>> ListExamsAsync(CancellationToken cancellationToken = default);
    Task<OperationResult> CreateExamAsync(ExamCreateModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<OperationResult> PublishExamAsync(int examId, int actorSerial, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<ExamScheduleItem>> ListExamSchedulesAsync(CancellationToken cancellationToken = default);
    Task<OperationResult> CreateExamScheduleAsync(ExamScheduleCreateModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<(ExamScheduleItem? Schedule, IReadOnlyList<ExamMarkRow> Students)> LoadExamMarksAsync(int examScheduleId, CancellationToken cancellationToken = default);
    Task<OperationResult> SaveExamMarksAsync(ExamMarksPageViewModel model, int actorSerial, CancellationToken cancellationToken = default);
}
