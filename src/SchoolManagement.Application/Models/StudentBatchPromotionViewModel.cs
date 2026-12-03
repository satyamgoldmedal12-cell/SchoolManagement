using System.ComponentModel.DataAnnotations;

namespace SchoolManagement.Models;

public sealed class StudentBatchPromotionViewModel : IValidatableObject
{
    [Required]
    public string MovementType { get; set; } = "Promotion";

    [Range(1, int.MaxValue, ErrorMessage = "Choose the current class.")]
    [Display(Name = "Current class")]
    public int FromClassId { get; set; }

    [Display(Name = "Next class")]
    public int? ToClassId { get; set; }

    [Required, DataType(DataType.Date)]
    [Display(Name = "Effective date")]
    public DateTime EffectiveDate { get; set; } = IndianTime.Today;

    [MinLength(1, ErrorMessage = "Select at least one student.")]
    public List<int> SelectedStudentSlnos { get; set; } = [];

    public IReadOnlyList<Classes> Classes { get; set; } = [];
    public IReadOnlyList<StudentSummaryDto> Students { get; set; } = [];

    public bool IsTransfer => string.Equals(MovementType, "Transfer", StringComparison.OrdinalIgnoreCase);

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (MovementType is not ("Promotion" or "Transfer"))
        {
            yield return new ValidationResult("Choose Promotion or Transfer.", [nameof(MovementType)]);
        }

        if (!IsTransfer && (!ToClassId.HasValue || ToClassId.Value <= 0))
        {
            yield return new ValidationResult("Choose the next class.", [nameof(ToClassId)]);
        }

        if (!IsTransfer && ToClassId == FromClassId)
        {
            yield return new ValidationResult("Current class and next class must be different.", [nameof(ToClassId)]);
        }

        if (EffectiveDate.Date > IndianTime.Today)
        {
            yield return new ValidationResult("Effective date cannot be in the future.", [nameof(EffectiveDate)]);
        }

        if (SelectedStudentSlnos.Any(id => id <= 0) || SelectedStudentSlnos.Distinct().Count() != SelectedStudentSlnos.Count)
        {
            yield return new ValidationResult("The selected student list is invalid. Refresh and try again.", [nameof(SelectedStudentSlnos)]);
        }
    }
}
