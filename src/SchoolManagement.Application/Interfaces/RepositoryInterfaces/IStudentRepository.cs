using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.RepositoryInterfaces;

public interface IStudentRepository
{
    Task<IReadOnlyList<StudentSummaryDto>> ListStudentsAsync(
        string? search = null,
        int? classId = null,
        int? sectionId = null,
        byte? status = null,
        int pageNumber = 1,
        int pageSize = 20,
        CancellationToken cancellationToken = default);

    Task<(Student? Student, IReadOnlyList<StudentGuardian> Guardians)> GetStudentBySlnoAsync(
        int slno,
        CancellationToken cancellationToken = default);

    Task<OperationResult> CreateStudentAsync(
        Student student,
        StudentGuardian? primaryGuardian,
        int actorSerial,
        CancellationToken cancellationToken = default);

    Task<OperationResult> UpdateStudentAsync(
        Student student,
        int actorSerial,
        CancellationToken cancellationToken = default);

    Task<OperationResult> DeleteStudentAsync(
        int slno,
        int actorSerial,
        CancellationToken cancellationToken = default);

    Task<OperationResult> MoveStudentsAsync(
        IReadOnlyCollection<int> studentSlnos,
        int fromClassId,
        int? toClassId,
        bool isTransfer,
        DateTime effectiveDate,
        int actorSerial,
        CancellationToken cancellationToken = default);
}
