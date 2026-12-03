using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.ServiceInterfaces;

public interface IDailyOperationsService
{
    Task<IReadOnlyList<AttendanceStudentRow>> LoadAttendanceAsync(int academicYearId, int classId, int? sectionId, DateTime date, CancellationToken cancellationToken = default);
    Task<OperationResult> SaveAttendanceAsync(DailyAttendanceViewModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<HomeworkItem>> GetHomeworkAsync(CancellationToken cancellationToken = default);
    Task<OperationResult> CreateHomeworkAsync(HomeworkCreateModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<TimetableItem>> GetTimetableAsync(CancellationToken cancellationToken = default);
    Task<OperationResult> CreateTimetableAsync(TimetableCreateModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<ExamItem>> GetExamsAsync(CancellationToken cancellationToken = default);
    Task<OperationResult> CreateExamAsync(ExamCreateModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<OperationResult> PublishExamAsync(int examId, int actorSerial, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<ExamScheduleItem>> GetExamSchedulesAsync(CancellationToken cancellationToken = default);
    Task<OperationResult> CreateExamScheduleAsync(ExamScheduleCreateModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<(ExamScheduleItem? Schedule, IReadOnlyList<ExamMarkRow> Students)> LoadExamMarksAsync(int examScheduleId, CancellationToken cancellationToken = default);
    Task<OperationResult> SaveExamMarksAsync(ExamMarksPageViewModel model, int actorSerial, CancellationToken cancellationToken = default);
}
