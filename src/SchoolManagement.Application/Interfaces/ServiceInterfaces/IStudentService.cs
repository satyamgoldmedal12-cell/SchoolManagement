using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.ServiceInterfaces;

public interface IStudentService
{
    Task<IReadOnlyList<StudentSummaryDto>> GetStudentsAsync(
        string? search = null,
        int? classId = null,
        int? sectionId = null,
        byte? status = null,
        int pageNumber = 1,
        int pageSize = 20,
        CancellationToken cancellationToken = default);

    Task<StudentDetailsViewModel?> GetStudentDetailsAsync(int slno, CancellationToken cancellationToken = default);

    Task<OperationResult> RegisterStudentAsync(StudentCreateViewModel model, int actorSerial, CancellationToken cancellationToken = default);

    Task<OperationResult> UpdateStudentAsync(StudentEditViewModel model, int actorSerial, CancellationToken cancellationToken = default);

    Task<OperationResult> RemoveStudentAsync(int slno, int actorSerial, CancellationToken cancellationToken = default);

    Task<OperationResult> MoveStudentsAsync(
        StudentBatchPromotionViewModel model,
        int actorSerial,
        CancellationToken cancellationToken = default);
}
