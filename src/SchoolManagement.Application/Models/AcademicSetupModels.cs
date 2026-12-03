using System.ComponentModel.DataAnnotations;

namespace SchoolManagement.Models;

public sealed class AcademicYear
{
    public int AcademicYearId { get; set; }
    public string AcademicYearName { get; set; } = string.Empty;
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }
    public bool IsActive { get; set; }
}

public sealed class AcademicYearCreateModel : IValidatableObject
{
    [Required, StringLength(9), RegularExpression(@"^\d{4}-\d{2}$", ErrorMessage = "Use format 2026-27.")]
    [Display(Name = "Academic year")]
    public string AcademicYearName { get; set; } = string.Empty;

    [Required, DataType(DataType.Date)]
    [Display(Name = "Start date")]
    public DateTime StartDate { get; set; } = IndianTime.Today;

    [Required, DataType(DataType.Date)]
    [Display(Name = "End date")]
    public DateTime EndDate { get; set; } = IndianTime.Today.AddYears(1).AddDays(-1);

    [Display(Name = "Make this the active academic year")]
    public bool IsActive { get; set; } = true;

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (EndDate.Date <= StartDate.Date)
        {
            yield return new ValidationResult("End date must be after start date.", [nameof(EndDate)]);
        }
    }
}

public sealed class ClassSection
{
    public int SectionId { get; set; }
    public int ClassId { get; set; }
    public string ClassName { get; set; } = string.Empty;
    public string SectionName { get; set; } = string.Empty;
    public bool IsActive { get; set; }
}

public sealed class ClassSectionCreateModel
{
    [Range(1, int.MaxValue, ErrorMessage = "Choose a class.")]
    [Display(Name = "Class")]
    public int ClassId { get; set; }

    [Required, StringLength(50), RegularExpression(@"^[A-Za-z0-9][A-Za-z0-9 .&()-]*$", ErrorMessage = "Use letters, numbers, spaces, or . & ( ) - only.")]
    [Display(Name = "Section name")]
    public string SectionName { get; set; } = string.Empty;
}

public sealed class ClassSectionPageViewModel
{
    public ClassSectionCreateModel NewSection { get; set; } = new();
    public IReadOnlyList<Classes> Classes { get; set; } = [];
    public IReadOnlyList<ClassSection> Sections { get; set; } = [];
}

public sealed class ClassSubjectAssignment
{
    public int ClassSubjectId { get; set; }
    public int AcademicYearId { get; set; }
    public string AcademicYearName { get; set; } = string.Empty;
    public int ClassId { get; set; }
    public string ClassName { get; set; } = string.Empty;
    public int SubjectId { get; set; }
    public string SubjectName { get; set; } = string.Empty;
}

public sealed class ClassSubjectSetupViewModel
{
    [Range(1, int.MaxValue, ErrorMessage = "Choose an academic year.")]
    [Display(Name = "Academic year")]
    public int AcademicYearId { get; set; }

    [Range(1, int.MaxValue, ErrorMessage = "Choose a class.")]
    [Display(Name = "Class")]
    public int ClassId { get; set; }

    [MinLength(1, ErrorMessage = "Select at least one subject.")]
    public List<int> SelectedSubjectIds { get; set; } = [];

    public IReadOnlyList<AcademicYear> AcademicYears { get; set; } = [];
    public IReadOnlyList<Classes> Classes { get; set; } = [];
    public IReadOnlyList<Subjectmodel> Subjects { get; set; } = [];
    public IReadOnlyList<ClassSubjectAssignment> ExistingMappings { get; set; } = [];
}
