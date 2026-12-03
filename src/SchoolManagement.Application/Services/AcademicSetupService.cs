using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Models;

namespace SchoolManagement.Services;

public sealed class AcademicSetupService(
    IAcademicSetupRepository repository,
    IClassesService classesService,
    ISubjectService subjectService) : IAcademicSetupService
{
    public Task<IReadOnlyList<AcademicYear>> GetAcademicYearsAsync(CancellationToken cancellationToken = default) =>
        repository.ListAcademicYearsAsync(cancellationToken);

    public Task<IReadOnlyList<ClassSection>> GetSectionsAsync(CancellationToken cancellationToken = default) =>
        repository.ListSectionsAsync(cancellationToken);

    public Task<IReadOnlyList<ClassSubjectAssignment>> GetClassSubjectsAsync(int? academicYearId, int? classId,
        CancellationToken cancellationToken = default) =>
        repository.ListClassSubjectsAsync(academicYearId, classId, cancellationToken);

    public Task<OperationResult> CreateAcademicYearAsync(AcademicYearCreateModel model, int actorSerial,
        CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0) return Task.FromResult(OperationResult.Failure("The signed-in user is not valid. Sign in again."));
        if (string.IsNullOrWhiteSpace(model.AcademicYearName)) return Task.FromResult(OperationResult.Failure("Academic year is required."));

        model.AcademicYearName = model.AcademicYearName.Trim();
        return repository.CreateAcademicYearAsync(model, actorSerial, cancellationToken);
    }

    public async Task<OperationResult> CreateSectionAsync(ClassSectionCreateModel model, int actorSerial,
        CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0) return OperationResult.Failure("The signed-in user is not valid. Sign in again.");
        if (string.IsNullOrWhiteSpace(model.SectionName)) return OperationResult.Failure("Section name is required.");
        if (!(await classesService.GetClassesAsync(cancellationToken)).Any(item => item.Slno == model.ClassId))
            return OperationResult.Failure("The selected class is unavailable. Refresh and try again.");

        model.SectionName = model.SectionName.Trim();
        return await repository.CreateSectionAsync(model, actorSerial, cancellationToken);
    }

    public async Task<OperationResult> SaveClassSubjectsAsync(ClassSubjectSetupViewModel model, int actorSerial,
        CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0) return OperationResult.Failure("The signed-in user is not valid. Sign in again.");

        var selectedIds = model.SelectedSubjectIds.Distinct().Where(id => id > 0).ToArray();
        if (selectedIds.Length == 0) return OperationResult.Failure("Select at least one subject.");

        var years = await repository.ListAcademicYearsAsync(cancellationToken);
        if (!years.Any(item => item.AcademicYearId == model.AcademicYearId))
            return OperationResult.Failure("The selected academic year is unavailable.");

        if (!(await classesService.GetClassesAsync(cancellationToken)).Any(item => item.Slno == model.ClassId))
            return OperationResult.Failure("The selected class is unavailable.");

        var validSubjectIds = (await subjectService.GetSubjectsAsync(cancellationToken)).Select(item => item.SubjectId).ToHashSet();
        if (selectedIds.Any(id => !validSubjectIds.Contains(id)))
            return OperationResult.Failure("One or more subjects are unavailable. Refresh and try again.");

        return await repository.SaveClassSubjectsAsync(model.AcademicYearId, model.ClassId, selectedIds, actorSerial, cancellationToken);
    }
}
