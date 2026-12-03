using System.Data;
using Dapper;
using Microsoft.Data.SqlClient;
using SchoolManagement.Data;
using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Models;

namespace SchoolManagement.Repositories;

public sealed class AcademicSetupRepository(SqlConnectionFactory connections) : IAcademicSetupRepository
{
    public async Task<IReadOnlyList<AcademicYear>> ListAcademicYearsAsync(CancellationToken cancellationToken = default)
    {
        await using var connection = connections.CreateConnection();
        var command = new CommandDefinition("dbo.usp_AcademicYears_List", commandType: CommandType.StoredProcedure,
            cancellationToken: cancellationToken);
        return (await connection.QueryAsync<AcademicYear>(command)).AsList();
    }

    public async Task<IReadOnlyList<ClassSection>> ListSectionsAsync(CancellationToken cancellationToken = default)
    {
        await using var connection = connections.CreateConnection();
        var command = new CommandDefinition("dbo.usp_ClassSections_List", commandType: CommandType.StoredProcedure,
            cancellationToken: cancellationToken);
        return (await connection.QueryAsync<ClassSection>(command)).AsList();
    }

    public async Task<IReadOnlyList<ClassSubjectAssignment>> ListClassSubjectsAsync(
        int? academicYearId, int? classId, CancellationToken cancellationToken = default)
    {
        await using var connection = connections.CreateConnection();
        var command = new CommandDefinition("dbo.usp_ClassSubjects_List", new { AcademicYearId = academicYearId, ClassId = classId },
            commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        return (await connection.QueryAsync<ClassSubjectAssignment>(command)).AsList();
    }

    public Task<OperationResult> CreateAcademicYearAsync(AcademicYearCreateModel model, int actorSerial,
        CancellationToken cancellationToken = default)
    {
        return ExecuteCreateAsync("dbo.usp_AcademicYears_Create", new
        {
            model.AcademicYearName,
            model.StartDate,
            model.EndDate,
            model.IsActive,
            ActorSerial = actorSerial
        }, "This academic year already exists.", cancellationToken);
    }

    public Task<OperationResult> CreateSectionAsync(ClassSectionCreateModel model, int actorSerial,
        CancellationToken cancellationToken = default)
    {
        return ExecuteCreateAsync("dbo.usp_ClassSections_Create", new
        {
            model.ClassId,
            model.SectionName,
            ActorSerial = actorSerial
        }, "This section already exists for the selected class.", cancellationToken);
    }

    public async Task<OperationResult> SaveClassSubjectsAsync(int academicYearId, int classId,
        IReadOnlyCollection<int> subjectIds, int actorSerial, CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_ClassSubjects_Save", new
        {
            AcademicYearId = academicYearId,
            ClassId = classId,
            SubjectIds = string.Join(',', subjectIds),
            ActorSerial = actorSerial
        }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);

        await using var connection = connections.CreateConnection();
        try
        {
            int count = await connection.QuerySingleAsync<int>(command);
            return OperationResult.Success(count.ToString());
        }
        catch (SqlException exception) when (exception.Number is >= 51240 and <= 51249)
        {
            return OperationResult.Failure(exception.Message);
        }
        catch (SqlException)
        {
            return OperationResult.Failure("Class subjects could not be saved. Execute the Academic Setup database script and try again.");
        }
    }

    private async Task<OperationResult> ExecuteCreateAsync(string procedure, object parameters, string duplicateMessage,
        CancellationToken cancellationToken)
    {
        var command = new CommandDefinition(procedure, parameters, commandType: CommandType.StoredProcedure,
            cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        try
        {
            int id = await connection.QuerySingleAsync<int>(command);
            return id > 0 ? OperationResult.Success(id.ToString()) : OperationResult.Failure("The record could not be saved.");
        }
        catch (SqlException exception) when (exception.Number is 2601 or 2627)
        {
            return OperationResult.Failure(duplicateMessage);
        }
        catch (SqlException exception) when (exception.Number is >= 51240 and <= 51249)
        {
            return OperationResult.Failure(exception.Message);
        }
        catch (SqlException)
        {
            return OperationResult.Failure("The record could not be saved. Execute the Academic Setup database script and try again.");
        }
    }
}
