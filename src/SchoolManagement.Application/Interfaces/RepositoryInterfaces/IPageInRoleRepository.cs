using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.RepositoryInterfaces;

public interface IPageInRoleRepository
{
    Task<IReadOnlyList<PageRightsTarget>> ListTargetsAsync(
        PageRightsType type, CancellationToken cancellationToken);

    Task<IReadOnlyList<PageRightsRow>> ListPagesAsync(
        PageRightsType type, int targetId, CancellationToken cancellationToken);

    Task<IReadOnlyList<PageAccessEntry>> ListForUserAsync(
        int userSerial, CancellationToken cancellationToken);

    Task<string> SaveAsync(
        PageRightsUpdate update, string actorId, Guid? sessionId, CancellationToken cancellationToken);
}
