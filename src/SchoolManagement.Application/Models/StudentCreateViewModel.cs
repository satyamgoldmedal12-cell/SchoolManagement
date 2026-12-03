using System.ComponentModel.DataAnnotations;

namespace SchoolManagement.Models;

public class StudentCreateViewModel : IValidatableObject
{
    [Required(ErrorMessage = "Admission number is required.")]
    [StringLength(50)]
    [RegularExpression("^[A-Za-z0-9][A-Za-z0-9/-]{1,49}$", ErrorMessage = "Admission number may use letters, numbers, hyphens, and slashes only.")]
    [Display(Name = "Admission No")]
    public string AdmissionNo { get; set; } = string.Empty;

    [Required]
    [DataType(DataType.Date)]
    [Display(Name = "Admission Date")]
    public DateTime AdmissionDate { get; set; } = DateTime.Today;

    [Required(ErrorMessage = "First name is required.")]
    [StringLength(100)]
    [Display(Name = "First Name")]
    public string FirstName { get; set; } = string.Empty;

    [StringLength(100)]
    [Display(Name = "Middle Name")]
    public string? MiddleName { get; set; }

    [Required(ErrorMessage = "Last name is required.")]
    [StringLength(100)]
    [Display(Name = "Last Name")]
    public string LastName { get; set; } = string.Empty;

    [Required]
    [RegularExpression("^[MFO]$", ErrorMessage = "Choose Male, Female, or Other.")]
    [DataType(DataType.Date)]
    [Display(Name = "Date of Birth")]
    public DateTime DateOfBirth { get; set; } = DateTime.Today.AddYears(-6);

    [Required]
    public string Gender { get; set; } = "M";

    [Display(Name = "Blood Group")]
    public string? BloodGroup { get; set; }

    [EmailAddress]
    public string? Email { get; set; }

    [Required(ErrorMessage = "Mobile number is required.")]
    [RegularExpression("^(?:\\+91[- ]?)?[6-9][0-9]{9}$", ErrorMessage = "Enter a valid 10-digit Indian mobile number.")]
    [Display(Name = "Mobile Number")]
    public string MobileNumber { get; set; } = string.Empty;

    [RegularExpression("^(?:\\+91[- ]?)?[6-9][0-9]{9}$", ErrorMessage = "Enter a valid 10-digit emergency contact number.")]
    [Display(Name = "Emergency Contact")]
    public string? EmergencyContact { get; set; }

    [Required(ErrorMessage = "Address is required.")]
    [StringLength(250)]
    [Display(Name = "Address Line 1")]
    public string AddressLine1 { get; set; } = string.Empty;

    [StringLength(250)]
    [Display(Name = "Address Line 2")]
    public string? AddressLine2 { get; set; }

    [StringLength(100)]
    public string? City { get; set; }

    [StringLength(100)]
    public string? State { get; set; }

    [Display(Name = "Postal Code")]
    [RegularExpression("^$|^[1-9][0-9]{5}$", ErrorMessage = "Postal code must be a valid 6-digit PIN code.")]
    public string? PostalCode { get; set; }

    [Range(1, int.MaxValue, ErrorMessage = "Choose a valid class.")]
    [Display(Name = "Class")]
    public int CurrentClassId { get; set; }

    [Display(Name = "Section")]
    public int? CurrentSectionId { get; set; }

    [Display(Name = "Roll No")]
    public int? RollNo { get; set; }

    // Primary Guardian / Parent Details
    [Required(ErrorMessage = "Guardian name is required.")]
    [StringLength(150)]
    [Display(Name = "Guardian Name")]
    public string GuardianName { get; set; } = string.Empty;

    [Required]
    [RegularExpression("^(Father|Mother|Guardian|Other)$", ErrorMessage = "Choose a valid relationship.")]
    [Display(Name = "Relationship")]
    public string RelationshipType { get; set; } = "Father";

    [Display(Name = "Occupation")]
    public string? GuardianOccupation { get; set; }

    [Required(ErrorMessage = "Guardian mobile is required.")]
    [RegularExpression("^(?:\\+91[- ]?)?[6-9][0-9]{9}$", ErrorMessage = "Enter a valid 10-digit guardian mobile number.")]
    [Display(Name = "Guardian Mobile")]
    public string GuardianMobile { get; set; } = string.Empty;

    [EmailAddress]
    [Display(Name = "Guardian Email")]
    public string? GuardianEmail { get; set; }

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        var today = DateTime.Today;

        if (AdmissionDate.Date > today)
        {
            yield return new ValidationResult("Admission date cannot be in the future.", [nameof(AdmissionDate)]);
        }

        if (DateOfBirth.Date >= today)
        {
            yield return new ValidationResult("Date of birth must be before today.", [nameof(DateOfBirth)]);
        }

        if (DateOfBirth.Date > AdmissionDate.Date)
        {
            yield return new ValidationResult("Date of birth cannot be after the admission date.", [nameof(DateOfBirth), nameof(AdmissionDate)]);
        }

        if (RollNo is <= 0)
        {
            yield return new ValidationResult("Roll number must be greater than zero when entered.", [nameof(RollNo)]);
        }
    }
}
