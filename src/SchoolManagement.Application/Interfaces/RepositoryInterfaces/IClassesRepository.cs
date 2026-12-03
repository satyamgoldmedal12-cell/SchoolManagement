
using SchoolManagement.Models;
namespace SchoolManagement.Interfaces.RepositoryInterfaces;

public interface IClassesRepository
{
    Task<IReadOnlyList<Classes>> ListClassesAsync(CancellationToken cancellationToken = default);
    Task<Classes?> FindClassByIdAsync(int id, CancellationToken cancellationToken = default);
    Task<OperationResult> CreateClassesAsync(string name, int creatorSerial, CancellationToken cancellationToken = default);
    Task<OperationResult> UpdateClassesAsync(int slno, string name, int modifierSerial, CancellationToken cancellationToken = default);
}

