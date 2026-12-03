
using System.Data;
using Dapper;
using Microsoft.Data.SqlClient;
using SchoolManagement.Data;
using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Models;

namespace SchoolManagement.Repositories;

public sealed class ClassesRepository(SqlConnectionFactory connections) : IClassesRepository
{

    public async Task<IReadOnlyList<Classes>> ListClassesAsync(CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_classes_List", commandType: CommandType.StoredProcedure,
            cancellationToken: cancellationToken);

        await using var connection = connections.CreateConnection();
        return (await connection.QueryAsync<Classes>(command)).AsList();
    }

    public async Task<Classes?> FindClassByIdAsync(int id, CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_classes_GetById", new { slno = id },
            commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);

        await using var connection = connections.CreateConnection();
        return await connection.QuerySingleOrDefaultAsync<Classes>(command);
    }

    public Task<OperationResult> CreateClassesAsync(string name, int creatorSerial, CancellationToken cancellationToken = default) =>
        SaveAsync("dbo.usp_Classess_create", new { classesName = name, uid = creatorSerial },
            "This class already exists.", "The class could not be saved. Please try again.", cancellationToken);

    public Task<OperationResult> UpdateClassesAsync(int slno, string name, int modifierSerial, CancellationToken cancellationToken = default) =>
        SaveAsync("dbo.usp_Classes_Update", new { slno, classesName = name, uid = modifierSerial },
            "A class with this name already exists.", "The class could not be updated. Please try again.", cancellationToken);

    private async Task<OperationResult> SaveAsync(string procedure, object parameters, string duplicateMessage,
        string fallbackMessage, CancellationToken cancellationToken)
    {
        var command = new CommandDefinition(procedure, parameters, commandType: CommandType.StoredProcedure,
            cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();

        try
        {
            int result = await connection.QuerySingleAsync<int>(command);
            return result switch
            {
                1 => OperationResult.Success(),
                2 => OperationResult.Failure(duplicateMessage),
                _ => OperationResult.Failure(fallbackMessage)
            };
        }
        catch (SqlException exception) when (exception.Number is 2601 or 2627)
        {
            return OperationResult.Failure(duplicateMessage);
        }
        catch (SqlException)
        {
            return OperationResult.Failure(fallbackMessage);
        }
    }
}

