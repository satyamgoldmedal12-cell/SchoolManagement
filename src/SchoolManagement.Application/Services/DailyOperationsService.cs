using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Models;

namespace SchoolManagement.Services;

public sealed class DailyOperationsService(IDailyOperationsRepository repository) : IDailyOperationsService
{
    public Task<IReadOnlyList<AttendanceStudentRow>> LoadAttendanceAsync(int academicYearId, int classId, int? sectionId,
        DateTime date, CancellationToken cancellationToken = default) =>
        repository.LoadAttendanceAsync(academicYearId, classId, sectionId, date, cancellationToken);

    public Task<IReadOnlyList<HomeworkItem>> GetHomeworkAsync(CancellationToken cancellationToken = default) =>
        repository.ListHomeworkAsync(cancellationToken);

    public Task<IReadOnlyList<TimetableItem>> GetTimetableAsync(CancellationToken cancellationToken = default) =>
        repository.ListTimetableAsync(cancellationToken);

    public Task<IReadOnlyList<ExamItem>> GetExamsAsync(CancellationToken cancellationToken = default) =>
        repository.ListExamsAsync(cancellationToken);

    public Task<IReadOnlyList<ExamScheduleItem>> GetExamSchedulesAsync(CancellationToken cancellationToken = default) =>
        repository.ListExamSchedulesAsync(cancellationToken);

    public Task<(ExamScheduleItem? Schedule, IReadOnlyList<ExamMarkRow> Students)> LoadExamMarksAsync(int examScheduleId,
        CancellationToken cancellationToken = default) => repository.LoadExamMarksAsync(examScheduleId, cancellationToken);

    public Task<OperationResult> SaveAttendanceAsync(DailyAttendanceViewModel model, int actorSerial,
        CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0) return Task.FromResult(OperationResult.Failure("The signed-in user is not valid. Sign in again."));
        if (model.AttendanceDate.Date > IndianTime.Today) return Task.FromResult(OperationResult.Failure("Attendance cannot be marked for a future date."));
        if (model.Students.Count == 0) return Task.FromResult(OperationResult.Failure("No students are available to save attendance."));
        if (model.Students.Any(item => item.StudentSlno <= 0 || item.Status is < 1 or > 4))
            return Task.FromResult(OperationResult.Failure("One or more attendance entries are invalid. Refresh and try again."));
        return repository.SaveAttendanceAsync(model, actorSerial, cancellationToken);
    }

    public Task<OperationResult> CreateHomeworkAsync(HomeworkCreateModel model, int actorSerial,
        CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0) return Task.FromResult(OperationResult.Failure("The signed-in user is not valid. Sign in again."));
        if (string.IsNullOrWhiteSpace(model.Title)) return Task.FromResult(OperationResult.Failure("Homework title is required."));
        model.Title = model.Title.Trim();
        model.Description = string.IsNullOrWhiteSpace(model.Description) ? null : model.Description.Trim();
        return repository.CreateHomeworkAsync(model, actorSerial, cancellationToken);
    }

    public Task<OperationResult> CreateTimetableAsync(TimetableCreateModel model, int actorSerial,
        CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0) return Task.FromResult(OperationResult.Failure("The signed-in user is not valid. Sign in again."));
        model.RoomName = string.IsNullOrWhiteSpace(model.RoomName) ? null : model.RoomName.Trim();
        return repository.CreateTimetableAsync(model, actorSerial, cancellationToken);
    }

    public Task<OperationResult> CreateExamAsync(ExamCreateModel model, int actorSerial, CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0) return Task.FromResult(OperationResult.Failure("The signed-in user is not valid. Sign in again."));
        if (string.IsNullOrWhiteSpace(model.ExamName)) return Task.FromResult(OperationResult.Failure("Exam name is required."));
        model.ExamName = model.ExamName.Trim();
        return repository.CreateExamAsync(model, actorSerial, cancellationToken);
    }

    public Task<OperationResult> PublishExamAsync(int examId, int actorSerial, CancellationToken cancellationToken = default)
    {
        if (examId <= 0 || actorSerial <= 0) return Task.FromResult(OperationResult.Failure("Exam or signed-in user is invalid."));
        return repository.PublishExamAsync(examId, actorSerial, cancellationToken);
    }

    public Task<OperationResult> CreateExamScheduleAsync(ExamScheduleCreateModel model, int actorSerial, CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0) return Task.FromResult(OperationResult.Failure("The signed-in user is not valid. Sign in again."));
        return repository.CreateExamScheduleAsync(model, actorSerial, cancellationToken);
    }

    public Task<OperationResult> SaveExamMarksAsync(ExamMarksPageViewModel model, int actorSerial, CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0) return Task.FromResult(OperationResult.Failure("The signed-in user is not valid. Sign in again."));
        if (model.Students.Count == 0) return Task.FromResult(OperationResult.Failure("No students are available for marks entry."));
        if (model.Students.Any(item => item.StudentSlno <= 0 || (!item.IsAbsent && !item.ObtainedMarks.HasValue) || item.ObtainedMarks < 0))
            return Task.FromResult(OperationResult.Failure("Enter a valid mark or mark the student absent."));
        return repository.SaveExamMarksAsync(model, actorSerial, cancellationToken);
    }
}
