using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.ServiceInterfaces;

public interface IAcademicSetupService
{
    Task<IReadOnlyList<AcademicYear>> GetAcademicYearsAsync(CancellationToken cancellationToken = default);
    Task<IReadOnlyList<ClassSection>> GetSectionsAsync(CancellationToken cancellationToken = default);
    Task<IReadOnlyList<ClassSubjectAssignment>> GetClassSubjectsAsync(int? academicYearId, int? classId, CancellationToken cancellationToken = default);
    Task<OperationResult> CreateAcademicYearAsync(AcademicYearCreateModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<OperationResult> CreateSectionAsync(ClassSectionCreateModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<OperationResult> SaveClassSubjectsAsync(ClassSubjectSetupViewModel model, int actorSerial, CancellationToken cancellationToken = default);
}
