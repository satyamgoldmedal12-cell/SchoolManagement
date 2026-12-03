using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Models;

namespace SchoolManagement.Services;

public sealed class ClassesService(IClassesRepository repository) : IClassesService
{
    public Task<IReadOnlyList<Classes>> GetClassesAsync(CancellationToken cancellationToken = default) =>
        repository.ListClassesAsync(cancellationToken);

    public Task<Classes?> GetClassByIdAsync(int id, CancellationToken cancellationToken = default) =>
        repository.FindClassByIdAsync(id, cancellationToken);

    public Task<OperationResult> CreateClassAsync(Classes model, int actorSerial, CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0) return Task.FromResult(OperationResult.Failure("The signed-in user is not valid. Sign in again."));
        if (string.IsNullOrWhiteSpace(model.ClassName)) return Task.FromResult(OperationResult.Failure("Class name is required."));

        return repository.CreateClassesAsync(model.ClassName.Trim(), actorSerial, cancellationToken);
    }

    public Task<OperationResult> UpdateClassAsync(Classes model, int actorSerial, CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0) return Task.FromResult(OperationResult.Failure("The signed-in user is not valid. Sign in again."));
        if (model.Slno <= 0) return Task.FromResult(OperationResult.Failure("Invalid class identifier."));
        if (string.IsNullOrWhiteSpace(model.ClassName)) return Task.FromResult(OperationResult.Failure("Class name is required."));

        return repository.UpdateClassesAsync(model.Slno, model.ClassName.Trim(), actorSerial, cancellationToken);
    }
}

