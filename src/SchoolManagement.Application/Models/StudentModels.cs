using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Http;

namespace SchoolManagement.Models;

public enum StudentStatus : byte
{
    Active = 1,
    Inactive = 2,
    Suspended = 3,
    Transferred = 4,
    Alumni = 5
}

public enum StudentMovementType : byte
{
    Promotion = 1,
    Transfer = 2
}

public sealed class StudentDirectoryFilter
{
    [StringLength(100)]
    public string? Search { get; set; }

    [Display(Name = "Class")]
    public int? ClassId { get; set; }

    [Display(Name = "Section")]
    public int? SectionId { get; set; }

    [Display(Name = "Gender")]
    [RegularExpression("[MFO]")]
    public string? Gender { get; set; }

    [Display(Name = "Status")]
    public StudentStatus? Status { get; set; } = StudentStatus.Active;

    [Range(1, int.MaxValue)]
    public int PageNumber { get; set; } = 1;

    [Range(1, 500)]
    public int PageSize { get; set; } = 200;
}

public sealed class StudentDirectoryRow
{
    public int Slno { get; set; }
    public string AdmissionNo { get; set; } = string.Empty;
    public DateTime AdmissionDate { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string Gender { get; set; } = string.Empty;
    public DateTime DateOfBirth { get; set; }
    public string MobileNumber { get; set; } = string.Empty;
    public string? Email { get; set; }
    public int CurrentClassId { get; set; }
    public int? CurrentSectionId { get; set; }
    public string? ClassName { get; set; }
    public string? SectionName { get; set; }
    public int? RollNo { get; set; }
    public string? PhotoPath { get; set; }
    public StudentStatus Status { get; set; }
    public string? PrimaryGuardianName { get; set; }
    public string? PrimaryGuardianMobile { get; set; }
    public int TotalCount { get; set; }
    public string StatusName => Status.ToString();
    public string ClassSection => string.Join(" · ", new[] { ClassName, SectionName }.Where(value => !string.IsNullOrWhiteSpace(value)));
}

public sealed record StudentDirectoryViewModel(
    StudentDirectoryFilter Filter,
    IReadOnlyList<StudentDirectoryRow> Students,
    IReadOnlyList<LookupItem> Classes,
    IReadOnlyList<LookupItem> Sections,
    bool CanAdd);

public sealed class StudentAdmissionViewModel
{
    [Required, StringLength(50)]
    [Display(Name = "Admission number")]
    public string AdmissionNo { get; set; } = string.Empty;

    [Required, DataType(DataType.Date)]
    [Display(Name = "Admission date")]
    public DateTime? AdmissionDate { get; set; } = DateTime.Today;

    [Required, StringLength(100)]
    [Display(Name = "First name")]
    public string FirstName { get; set; } = string.Empty;

    [StringLength(100)]
    [Display(Name = "Middle name")]
    public string? MiddleName { get; set; }

    [Required, StringLength(100)]
    [Display(Name = "Last name")]
    public string LastName { get; set; } = string.Empty;

    [Required, DataType(DataType.Date)]
    [Display(Name = "Date of birth")]
    public DateTime? DateOfBirth { get; set; }

    [Required, RegularExpression("[MFO]", ErrorMessage = "Choose a gender.")]
    public string Gender { get; set; } = string.Empty;

    [StringLength(5)]
    [Display(Name = "Blood group")]
    public string? BloodGroup { get; set; }

    [StringLength(30)]
    [Display(Name = "Government ID type")]
    public string? GovernmentIdType { get; set; }

    [StringLength(50)]
    [Display(Name = "Aadhaar or government ID")]
    public string? GovernmentIdNumber { get; set; }

    [EmailAddress, StringLength(256)]
    public string? Email { get; set; }

    [Required, StringLength(20)]
    [Display(Name = "Student mobile")]
    public string MobileNumber { get; set; } = string.Empty;

    [StringLength(20)]
    [Display(Name = "Emergency contact")]
    public string? EmergencyContact { get; set; }

    [Required, StringLength(250)]
    [Display(Name = "Address line 1")]
    public string AddressLine1 { get; set; } = string.Empty;

    [StringLength(250)]
    [Display(Name = "Address line 2")]
    public string? AddressLine2 { get; set; }

    [StringLength(100)]
    public string? City { get; set; }

    [StringLength(100)]
    public string? State { get; set; }

    [StringLength(20)]
    [Display(Name = "Postal code")]
    public string? PostalCode { get; set; }

    [Range(1, int.MaxValue, ErrorMessage = "Choose a class.")]
    [Display(Name = "Class")]
    public int CurrentClassId { get; set; }

    [Display(Name = "Section")]
    public int? CurrentSectionId { get; set; }

    [Range(1, int.MaxValue)]
    [Display(Name = "Roll number")]
    public int? RollNo { get; set; }

    public StudentStatus Status { get; set; } = StudentStatus.Active;

    [Display(Name = "Student photo")]
    public IFormFile? StudentPhoto { get; set; }

    [Display(Name = "Birth certificate")]
    public IFormFile? BirthCertificate { get; set; }

    [Display(Name = "Transfer certificate")]
    public IFormFile? TransferCertificate { get; set; }

    [Display(Name = "Other documents")]
    public List<IFormFile> OtherDocuments { get; set; } = [];

    public GuardianInput Father { get; set; } = GuardianInput.For("Father");
    public GuardianInput Mother { get; set; } = GuardianInput.For("Mother");

    [Display(Name = "Local guardian")]
    public GuardianInput LocalGuardian { get; set; } = GuardianInput.For("Guardian");

    public List<AcademicRecordInput> PreviousAcademicRecords { get; set; } = [new()];
}

public sealed class GuardianInput
{
    public string RelationshipType { get; set; } = string.Empty;

    [StringLength(150)]
    [Display(Name = "Name")]
    public string? GuardianName { get; set; }

    [StringLength(100)]
    public string? Occupation { get; set; }

    [StringLength(20)]
    [Display(Name = "Mobile number")]
    public string? MobileNumber { get; set; }

    [EmailAddress, StringLength(256)]
    public string? Email { get; set; }

    [Range(0, 999999999999)]
    [Display(Name = "Annual income")]
    public decimal? AnnualIncome { get; set; }

    [Display(Name = "Primary contact")]
    public bool IsPrimaryContact { get; set; }

    public static GuardianInput For(string relationshipType) => new() { RelationshipType = relationshipType };

    public bool HasAnyValue() => !string.IsNullOrWhiteSpace(GuardianName)
        || !string.IsNullOrWhiteSpace(MobileNumber)
        || !string.IsNullOrWhiteSpace(Email);
}

public sealed class AcademicRecordInput
{
    [StringLength(150)]
    [Display(Name = "School or institution")]
    public string? InstitutionName { get; set; }

    [StringLength(100)]
    [Display(Name = "Board")]
    public string? BoardName { get; set; }

    [StringLength(50)]
    [Display(Name = "Class completed")]
    public string? ClassCompleted { get; set; }

    [Range(1900, 2100)]
    [Display(Name = "Passing year")]
    public int? PassingYear { get; set; }

    [Range(0, 100)]
    [Display(Name = "Percentage")]
    public decimal? Percentage { get; set; }

    public bool HasAnyValue() => !string.IsNullOrWhiteSpace(InstitutionName)
        || !string.IsNullOrWhiteSpace(BoardName)
        || !string.IsNullOrWhiteSpace(ClassCompleted)
        || PassingYear.HasValue
        || Percentage.HasValue;
}

public sealed class StudentDetails
{
    public int Slno { get; set; }
    public string AdmissionNo { get; set; } = string.Empty;
    public DateTime AdmissionDate { get; set; }
    public string FirstName { get; set; } = string.Empty;
    public string? MiddleName { get; set; }
    public string LastName { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public DateTime DateOfBirth { get; set; }
    public string Gender { get; set; } = string.Empty;
    public string? BloodGroup { get; set; }
    public string? GovernmentIdType { get; set; }
    public string? GovernmentIdNumber { get; set; }
    public string? Email { get; set; }
    public string MobileNumber { get; set; } = string.Empty;
    public string? EmergencyContact { get; set; }
    public string AddressLine1 { get; set; } = string.Empty;
    public string? AddressLine2 { get; set; }
    public string? City { get; set; }
    public string? State { get; set; }
    public string? PostalCode { get; set; }
    public int CurrentClassId { get; set; }
    public int? CurrentSectionId { get; set; }
    public string? ClassName { get; set; }
    public string? SectionName { get; set; }
    public int? RollNo { get; set; }
    public string? PhotoPath { get; set; }
    public StudentStatus Status { get; set; }
    public DateTime Createdt { get; set; }
    public string? RowVersion { get; set; }

    public string MaskedGovernmentId => string.IsNullOrWhiteSpace(GovernmentIdNumber)
        ? "Not recorded"
        : GovernmentIdNumber.Length <= 4 ? GovernmentIdNumber : new string('•', GovernmentIdNumber.Length - 4) + GovernmentIdNumber[^4..];
}


public sealed class StudentAcademicRecord
{
    public int Slno { get; set; }
    public int StudentSlno { get; set; }
    public string InstitutionName { get; set; } = string.Empty;
    public string? BoardName { get; set; }
    public string? ClassCompleted { get; set; }
    public int? PassingYear { get; set; }
    public decimal? Percentage { get; set; }
}

public sealed class StudentDocument
{
    public int Slno { get; set; }
    public int StudentSlno { get; set; }
    public string DocumentType { get; set; } = string.Empty;
    public string OriginalFileName { get; set; } = string.Empty;
    public string StoredPath { get; set; } = string.Empty;
    public string ContentType { get; set; } = "application/octet-stream";
    public long FileSizeBytes { get; set; }
    public DateTime UploadedAtUtc { get; set; }
}

public sealed class StudentAttendanceRecord
{
    public DateTime AttendanceDate { get; set; }
    public string AttendanceStatus { get; set; } = string.Empty;
    public string? Notes { get; set; }
}

public sealed class StudentFeeDue
{
    public string FeeHead { get; set; } = string.Empty;
    public DateTime DueDate { get; set; }
    public decimal Amount { get; set; }
    public decimal PaidAmount { get; set; }
    public decimal Balance => Amount - PaidAmount;
    public string Status { get; set; } = string.Empty;
}

public sealed class StudentDisciplinaryNote
{
    public DateTime IncidentDate { get; set; }
    public string Note { get; set; } = string.Empty;
    public string? ActionTaken { get; set; }
}

public sealed class StudentMovement
{
    public StudentMovementType MovementType { get; set; }
    public DateTime EffectiveDate { get; set; }
    public string? FromClassName { get; set; }
    public string? ToClassName { get; set; }
    public string? TransferCertificateNo { get; set; }
    public string? DestinationSchool { get; set; }
    public string? Remarks { get; set; }
}

public sealed record StudentProfileViewModel(
    StudentDetails Student,
    IReadOnlyList<StudentGuardian> Guardians,
    IReadOnlyList<StudentAcademicRecord> AcademicRecords,
    IReadOnlyList<StudentDocument> Documents,
    IReadOnlyList<StudentAttendanceRecord> Attendance,
    IReadOnlyList<StudentFeeDue> FeeDues,
    IReadOnlyList<StudentDisciplinaryNote> DisciplineNotes,
    IReadOnlyList<StudentMovement> Movements);

public sealed class StudentPromotionViewModel
{
    [Required]
    public StudentMovementType MovementType { get; set; } = StudentMovementType.Promotion;

    [Range(1, int.MaxValue, ErrorMessage = "Choose the current class.")]
    [Display(Name = "Current class")]
    public int FromClassId { get; set; }

    [Display(Name = "Current section")]
    public int? FromSectionId { get; set; }

    [Range(1, int.MaxValue, ErrorMessage = "Choose the next class.")]
    [Display(Name = "Next class")]
    public int? ToClassId { get; set; }

    [Display(Name = "Next section")]
    public int? ToSectionId { get; set; }

    [Required, DataType(DataType.Date)]
    [Display(Name = "Effective date")]
    public DateTime? EffectiveDate { get; set; } = DateTime.Today;

    [StringLength(50)]
    [Display(Name = "Transfer certificate number")]
    public string? TransferCertificateNo { get; set; }

    [StringLength(150)]
    [Display(Name = "Destination school")]
    public string? DestinationSchool { get; set; }

    [StringLength(500)]
    public string? Remarks { get; set; }

    public List<int> SelectedStudentSlnos { get; set; } = [];
    public IReadOnlyList<StudentDirectoryRow> Students { get; set; } = [];
    public IReadOnlyList<LookupItem> Classes { get; set; } = [];
    public IReadOnlyList<LookupItem> FromSections { get; set; } = [];
    public IReadOnlyList<LookupItem> ToSections { get; set; } = [];
}

public sealed class StudentIdCardRow
{
    public int Slno { get; set; }
    public string AdmissionNo { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public string? ClassName { get; set; }
    public string? SectionName { get; set; }
    public int? RollNo { get; set; }
    public string? PhotoPath { get; set; }
    public string? EmergencyContact { get; set; }
    public string? BloodGroup { get; set; }
    public string ClassSection => string.Join(" · ", new[] { ClassName, SectionName }.Where(value => !string.IsNullOrWhiteSpace(value)));
}

public sealed record StoredStudentFile(
    string StoredPath,
    string OriginalFileName,
    string ContentType,
    long FileSizeBytes);
