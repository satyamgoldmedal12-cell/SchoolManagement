using System.Data;
using System.Text.Json;
using Dapper;
using Microsoft.Data.SqlClient;
using SchoolManagement.Data;
using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Models;

namespace SchoolManagement.Repositories;

public sealed class DailyOperationsRepository(SqlConnectionFactory connections) : IDailyOperationsRepository
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public async Task<IReadOnlyList<AttendanceStudentRow>> LoadAttendanceAsync(int academicYearId, int classId,
        int? sectionId, DateTime date, CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_Attendance_Load", new
        {
            AcademicYearId = academicYearId,
            ClassId = classId,
            SectionId = sectionId,
            AttendanceDate = date.Date
        }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return (await connection.QueryAsync<AttendanceStudentRow>(command)).AsList();
    }

    public async Task<OperationResult> SaveAttendanceAsync(DailyAttendanceViewModel model, int actorSerial,
        CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_Attendance_Save", new
        {
            model.AcademicYearId,
            model.ClassId,
            model.SectionId,
            AttendanceDate = model.AttendanceDate.Date,
            AttendanceRows = JsonSerializer.Serialize(model.Students, JsonOptions),
            ActorSerial = actorSerial
        }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);

        await using var connection = connections.CreateConnection();
        return await ExecuteSaveAsync(connection, command, "Attendance could not be saved. Execute the Daily Operations database script and try again.");
    }

    public async Task<IReadOnlyList<HomeworkItem>> ListHomeworkAsync(CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_Homework_List", commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return (await connection.QueryAsync<HomeworkItem>(command)).AsList();
    }

    public async Task<OperationResult> CreateHomeworkAsync(HomeworkCreateModel model, int actorSerial,
        CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_Homework_Create", new
        {
            model.AcademicYearId, model.ClassId, model.SectionId, model.SubjectId,
            model.Title, model.Description, model.AssignedDate, model.DueDate, ActorSerial = actorSerial
        }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return await ExecuteSaveAsync(connection, command, "Homework could not be saved. Execute the Daily Operations database script and try again.");
    }

    public async Task<IReadOnlyList<TimetableItem>> ListTimetableAsync(CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_Timetable_List", commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return (await connection.QueryAsync<TimetableItem>(command)).AsList();
    }

    public async Task<OperationResult> CreateTimetableAsync(TimetableCreateModel model, int actorSerial,
        CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_Timetable_Create", new
        {
            model.AcademicYearId, model.ClassId, model.SectionId, model.SubjectId,
            model.DayOfWeek, model.PeriodNo, model.StartTime, model.EndTime, model.RoomName, ActorSerial = actorSerial
        }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return await ExecuteSaveAsync(connection, command, "Timetable entry could not be saved. Execute the Daily Operations database script and try again.");
    }

    public async Task<IReadOnlyList<ExamItem>> ListExamsAsync(CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_Exams_List", commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return (await connection.QueryAsync<ExamItem>(command)).AsList();
    }

    public async Task<OperationResult> CreateExamAsync(ExamCreateModel model, int actorSerial, CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_Exams_Create", new { model.AcademicYearId, model.ExamName, model.StartDate, model.EndDate, ActorSerial = actorSerial }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return await ExecuteSaveAsync(connection, command, "Exam could not be created. Execute the Daily Operations database script and try again.");
    }

    public async Task<OperationResult> PublishExamAsync(int examId, int actorSerial, CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_Exams_Publish", new { ExamId = examId, ActorSerial = actorSerial }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return await ExecuteSaveAsync(connection, command, "Exam result could not be published.");
    }

    public async Task<IReadOnlyList<ExamScheduleItem>> ListExamSchedulesAsync(CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_ExamSchedules_List", commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return (await connection.QueryAsync<ExamScheduleItem>(command)).AsList();
    }

    public async Task<OperationResult> CreateExamScheduleAsync(ExamScheduleCreateModel model, int actorSerial, CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_ExamSchedules_Create", new { model.ExamId, model.ClassId, model.SubjectId, model.ExamDate, model.MaxMarks, model.PassMarks, model.StartTime, model.EndTime, ActorSerial = actorSerial }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return await ExecuteSaveAsync(connection, command, "Exam schedule could not be saved.");
    }

    public async Task<(ExamScheduleItem? Schedule, IReadOnlyList<ExamMarkRow> Students)> LoadExamMarksAsync(int examScheduleId, CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_ExamMarks_Load", new { ExamScheduleId = examScheduleId }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        using var results = await connection.QueryMultipleAsync(command);
        var schedule = await results.ReadSingleOrDefaultAsync<ExamScheduleItem>();
        var students = (await results.ReadAsync<ExamMarkRow>()).AsList();
        return (schedule, students);
    }

    public async Task<OperationResult> SaveExamMarksAsync(ExamMarksPageViewModel model, int actorSerial, CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_ExamMarks_Save", new { model.ExamScheduleId, MarkRows = JsonSerializer.Serialize(model.Students, JsonOptions), ActorSerial = actorSerial }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return await ExecuteSaveAsync(connection, command, "Marks could not be saved.");
    }

    private static async Task<OperationResult> ExecuteSaveAsync(SqlConnection connection, CommandDefinition command, string fallback)
    {
        try
        {
            int result = await connection.QuerySingleAsync<int>(command);
            return result > 0 ? OperationResult.Success(result.ToString()) : OperationResult.Failure("No records were saved.");
        }
        catch (SqlException exception) when (exception.Number is >= 51270 and <= 51289)
        {
            return OperationResult.Failure(exception.Message);
        }
        catch (SqlException)
        {
            return OperationResult.Failure(fallback);
        }
    }
}
