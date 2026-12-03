
using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.ServiceInterfaces;

public interface IClassesService
{
    Task<IReadOnlyList<Classes>> GetClassesAsync(CancellationToken cancellationToken = default);
    Task<Classes?> GetClassByIdAsync(int id, CancellationToken cancellationToken = default);
    Task<OperationResult> CreateClassAsync(Classes model, int actorSerial, CancellationToken cancellationToken = default);
    Task<OperationResult> UpdateClassAsync(Classes classes, int modifierSerial, CancellationToken cancellationToken = default);
}
