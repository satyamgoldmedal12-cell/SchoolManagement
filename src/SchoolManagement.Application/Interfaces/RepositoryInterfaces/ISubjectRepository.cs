using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.RepositoryInterfaces;

public interface ISubjectRepository
{
    Task<IReadOnlyList<Subjectmodel>> ListSubjectsAsync(CancellationToken cancellationToken = default);
    Task<OperationResult> CreateSubjectAsync(string name, int actorSerial, CancellationToken cancellationToken = default);
}
