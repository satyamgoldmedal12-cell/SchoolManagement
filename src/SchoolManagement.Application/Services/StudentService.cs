using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Models;

namespace SchoolManagement.Services;

public class StudentService : IStudentService
{
    private readonly IStudentRepository _studentRepository;
    private readonly IClassesService _classesService;

    public StudentService(IStudentRepository studentRepository, IClassesService classesService)
    {
        _studentRepository = studentRepository;
        _classesService = classesService;
    }

    public Task<IReadOnlyList<StudentSummaryDto>> GetStudentsAsync(
        string? search = null,
        int? classId = null,
        int? sectionId = null,
        byte? status = null,
        int pageNumber = 1,
        int pageSize = 20,
        CancellationToken cancellationToken = default)
    {
        search = string.IsNullOrWhiteSpace(search) ? null : search.Trim();
        pageNumber = Math.Max(1, pageNumber);
        pageSize = Math.Clamp(pageSize, 1, 100);
        status = status is >= 1 and <= 5 ? status : null;
        return _studentRepository.ListStudentsAsync(search, classId, sectionId, status, pageNumber, pageSize, cancellationToken);
    }

    public async Task<StudentDetailsViewModel?> GetStudentDetailsAsync(int slno, CancellationToken cancellationToken = default)
    {
        var (student, guardians) = await _studentRepository.GetStudentBySlnoAsync(slno, cancellationToken);
        if (student is null) return null;

        return new StudentDetailsViewModel
        {
            Student = student,
            Guardians = guardians
        };
    }

    public async Task<OperationResult> RegisterStudentAsync(StudentCreateViewModel model, int actorSerial, CancellationToken cancellationToken = default)
    {
        var validation = await ValidateClassAndActorAsync(model.CurrentClassId, actorSerial, cancellationToken);
        if (!validation.Succeeded)
        {
            return validation;
        }

        var student = new Student
        {
            AdmissionNo = model.AdmissionNo.Trim(),
            AdmissionDate = model.AdmissionDate,
            FirstName = model.FirstName.Trim(),
            MiddleName = string.IsNullOrWhiteSpace(model.MiddleName) ? null : model.MiddleName.Trim(),
            LastName = model.LastName.Trim(),
            DateOfBirth = model.DateOfBirth,
            Gender = model.Gender.Trim().ToUpperInvariant(),
            BloodGroup = Clean(model.BloodGroup)?.ToUpperInvariant(),
            Email = Clean(model.Email),
            MobileNumber = NormalizePhone(model.MobileNumber)!,
            EmergencyContact = NormalizePhone(model.EmergencyContact),
            AddressLine1 = model.AddressLine1.Trim(),
            AddressLine2 = string.IsNullOrWhiteSpace(model.AddressLine2) ? null : model.AddressLine2.Trim(),
            City = Clean(model.City),
            State = Clean(model.State),
            PostalCode = Clean(model.PostalCode),
            CurrentClassId = model.CurrentClassId,
            CurrentSectionId = model.CurrentSectionId,
            RollNo = model.RollNo,
            Status = 1
        };

        var primaryGuardian = new StudentGuardian
        {
            GuardianName = model.GuardianName.Trim(),
            RelationshipType = model.RelationshipType.Trim(),
            Occupation = Clean(model.GuardianOccupation),
            MobileNumber = NormalizePhone(model.GuardianMobile)!,
            Email = Clean(model.GuardianEmail),
            IsPrimaryContact = true
        };

        return await _studentRepository.CreateStudentAsync(student, primaryGuardian, actorSerial, cancellationToken);
    }

    public async Task<OperationResult> UpdateStudentAsync(StudentEditViewModel model, int actorSerial, CancellationToken cancellationToken = default)
    {
        var validation = await ValidateClassAndActorAsync(model.CurrentClassId, actorSerial, cancellationToken);
        if (!validation.Succeeded)
        {
            return validation;
        }

        var student = new Student
        {
            Slno = model.Slno,
            AdmissionNo = model.AdmissionNo.Trim(),
            AdmissionDate = model.AdmissionDate,
            FirstName = model.FirstName.Trim(),
            MiddleName = string.IsNullOrWhiteSpace(model.MiddleName) ? null : model.MiddleName.Trim(),
            LastName = model.LastName.Trim(),
            DateOfBirth = model.DateOfBirth,
            Gender = model.Gender.Trim().ToUpperInvariant(),
            BloodGroup = Clean(model.BloodGroup)?.ToUpperInvariant(),
            Email = Clean(model.Email),
            MobileNumber = NormalizePhone(model.MobileNumber)!,
            EmergencyContact = NormalizePhone(model.EmergencyContact),
            AddressLine1 = model.AddressLine1.Trim(),
            AddressLine2 = string.IsNullOrWhiteSpace(model.AddressLine2) ? null : model.AddressLine2.Trim(),
            City = Clean(model.City),
            State = Clean(model.State),
            PostalCode = Clean(model.PostalCode),
            CurrentClassId = model.CurrentClassId,
            CurrentSectionId = model.CurrentSectionId,
            RollNo = model.RollNo,
            Status = model.Status,
            PhotoPath = model.PhotoPath,
            RowVersion = model.RowVersion
        };

        return await _studentRepository.UpdateStudentAsync(student, actorSerial, cancellationToken);
    }

    public Task<OperationResult> RemoveStudentAsync(int slno, int actorSerial, CancellationToken cancellationToken = default)
    {
        return _studentRepository.DeleteStudentAsync(slno, actorSerial, cancellationToken);
    }

    public async Task<OperationResult> MoveStudentsAsync(
        StudentBatchPromotionViewModel model,
        int actorSerial,
        CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0)
        {
            return OperationResult.Failure("The signed-in user is not valid. Sign in again and retry.");
        }

        var studentSlnos = model.SelectedStudentSlnos.Distinct().ToArray();
        if (studentSlnos.Length == 0 || studentSlnos.Any(id => id <= 0))
        {
            return OperationResult.Failure("Select at least one valid student.");
        }

        var classes = await _classesService.GetClassesAsync(cancellationToken);
        if (!classes.Any(item => item.Slno == model.FromClassId))
        {
            return OperationResult.Failure("The current class is no longer available. Refresh and try again.");
        }

        if (!model.IsTransfer && (!model.ToClassId.HasValue || model.ToClassId == model.FromClassId ||
            !classes.Any(item => item.Slno == model.ToClassId.Value)))
        {
            return OperationResult.Failure("Choose a valid next class that differs from the current class.");
        }

        if (model.EffectiveDate.Date > IndianTime.Today)
        {
            return OperationResult.Failure("Effective date cannot be in the future.");
        }

        return await _studentRepository.MoveStudentsAsync(
            studentSlnos,
            model.FromClassId,
            model.IsTransfer ? null : model.ToClassId,
            model.IsTransfer,
            model.EffectiveDate,
            actorSerial,
            cancellationToken);
    }

    private async Task<OperationResult> ValidateClassAndActorAsync(int classId, int actorSerial, CancellationToken cancellationToken)
    {
        if (actorSerial <= 0)
        {
            return OperationResult.Failure("The signed-in user is not valid. Sign in again and retry.");
        }

        if (classId <= 0)
        {
            return OperationResult.Failure("Choose a valid class.");
        }

        var classes = await _classesService.GetClassesAsync(cancellationToken);
        return classes.Any(item => item.Slno == classId)
            ? OperationResult.Success()
            : OperationResult.Failure("The selected class is no longer available. Refresh and choose a class again.");
    }

    private static string? Clean(string? value) => string.IsNullOrWhiteSpace(value) ? null : value.Trim();

    private static string? NormalizePhone(string? value)
    {
        var phone = Clean(value);
        return phone?.Replace(" ", string.Empty).Replace("-", string.Empty);
    }
}
