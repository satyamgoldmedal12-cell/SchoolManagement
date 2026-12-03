using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.RepositoryInterfaces;

public interface IAdminSetupRepository
{
    Task<AdminSetupDashboard> GetDashboardAsync(CancellationToken cancellationToken = default);
}
