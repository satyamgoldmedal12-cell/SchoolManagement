using Microsoft.Data.SqlClient;
using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Models;

namespace SchoolManagement.Services;

public sealed class AdminSetupService(IAdminSetupRepository repository, ILogger<AdminSetupService> logger) : IAdminSetupService
{
    public async Task<AdminSetupDashboard> GetDashboardAsync(CancellationToken cancellationToken = default)
    {
        try
        {
            return await repository.GetDashboardAsync(cancellationToken);
        }
        catch (SqlException exception)
        {
            logger.LogWarning(exception, "Admin Setup dashboard query failed.");
            return new AdminSetupDashboard();
        }
    }
}
