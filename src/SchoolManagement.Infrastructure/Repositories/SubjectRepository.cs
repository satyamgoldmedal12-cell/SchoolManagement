using System.Data;
using Dapper;
using Microsoft.Data.SqlClient;
using SchoolManagement.Data;
using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Models;

namespace SchoolManagement.Repositories;

public sealed class SubjectRepository(SqlConnectionFactory connections) : ISubjectRepository
{
    public async Task<IReadOnlyList<Subjectmodel>> ListSubjectsAsync(CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_Subjects_List", commandType: CommandType.StoredProcedure,
            cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return (await connection.QueryAsync<Subjectmodel>(command)).AsList();
    }

    public async Task<OperationResult> CreateSubjectAsync(string name, int actorSerial, CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_Subjects_Create", new { name, actorSlno = actorSerial },
            commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();

        try
        {
            int result = await connection.QuerySingleAsync<int>(command);
            return result > 0
                ? OperationResult.Success()
                : OperationResult.Failure("The signed-in user could not be found.");
        }
        catch (SqlException exception) when (exception.Number is 2601 or 2627)
        {
            return OperationResult.Failure("This subject already exists.");
        }
        catch (SqlException)
        {
            return OperationResult.Failure("The subject could not be saved. Please try again.");
        }
    }
}
