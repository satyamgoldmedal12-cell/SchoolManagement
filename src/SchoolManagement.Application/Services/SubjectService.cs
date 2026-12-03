using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Models;

namespace SchoolManagement.Services;

public sealed class SubjectService(ISubjectRepository repository) : ISubjectService
{
    public Task<IReadOnlyList<Subjectmodel>> GetSubjectsAsync(CancellationToken cancellationToken = default) =>
        repository.ListSubjectsAsync(cancellationToken);

    public Task<OperationResult> CreateSubjectAsync(Subjectmodel model, int actorSerial, CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0) return Task.FromResult(OperationResult.Failure("The signed-in user is not valid. Sign in again."));
        if (string.IsNullOrWhiteSpace(model.SubjectName)) return Task.FromResult(OperationResult.Failure("Subject name is required."));

        var name = model.SubjectName.Trim();
        if (name.Length > Subjectmodel.MaxNameLength)
        {
            return Task.FromResult(OperationResult.Failure("Subject name must be at most 100 characters."));
        }

        return repository.CreateSubjectAsync(name, actorSerial, cancellationToken);
    }
}
