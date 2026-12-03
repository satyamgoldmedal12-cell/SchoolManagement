using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.RepositoryInterfaces;

public interface IAcademicSetupRepository
{
    Task<IReadOnlyList<AcademicYear>> ListAcademicYearsAsync(CancellationToken cancellationToken = default);
    Task<IReadOnlyList<ClassSection>> ListSectionsAsync(CancellationToken cancellationToken = default);
    Task<IReadOnlyList<ClassSubjectAssignment>> ListClassSubjectsAsync(int? academicYearId, int? classId, CancellationToken cancellationToken = default);
    Task<OperationResult> CreateAcademicYearAsync(AcademicYearCreateModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<OperationResult> CreateSectionAsync(ClassSectionCreateModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<OperationResult> SaveClassSubjectsAsync(int academicYearId, int classId, IReadOnlyCollection<int> subjectIds, int actorSerial, CancellationToken cancellationToken = default);
}
