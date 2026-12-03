using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.ServiceInterfaces;

public interface ISubjectService
{
    Task<IReadOnlyList<Subjectmodel>> GetSubjectsAsync(CancellationToken cancellationToken = default);
    Task<OperationResult> CreateSubjectAsync(Subjectmodel model, int actorSerial, CancellationToken cancellationToken = default);
}
