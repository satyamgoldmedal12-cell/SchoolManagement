using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.ServiceInterfaces;

public interface IAdminSetupService
{
    Task<AdminSetupDashboard> GetDashboardAsync(CancellationToken cancellationToken = default);
}
