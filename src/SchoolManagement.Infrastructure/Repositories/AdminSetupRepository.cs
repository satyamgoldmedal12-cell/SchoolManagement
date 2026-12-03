using System.Data;
using Dapper;
using SchoolManagement.Data;
using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Models;

namespace SchoolManagement.Repositories;

public sealed class AdminSetupRepository(SqlConnectionFactory connections) : IAdminSetupRepository
{
    public async Task<AdminSetupDashboard> GetDashboardAsync(CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_AdminSetup_Dashboard", commandType: CommandType.StoredProcedure,
            cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return await connection.QuerySingleAsync<AdminSetupDashboard>(command);
    }
}
