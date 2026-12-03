using System.ComponentModel.DataAnnotations;

namespace SchoolManagement.Models;

public class Classes
{
    public int Slno { get; set; }

    [Required(ErrorMessage = "Class name is required.")]
    [StringLength(100, ErrorMessage = "Class name cannot exceed 100 characters.")]
    [Display(Name = "Class name")]
    public string ClassName { get; set; } = string.Empty;

}
