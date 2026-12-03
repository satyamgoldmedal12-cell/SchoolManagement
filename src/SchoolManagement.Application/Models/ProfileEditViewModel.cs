using System.ComponentModel.DataAnnotations;
using Microsoft.AspNetCore.Mvc.ModelBinding;

namespace SchoolManagement.Models;

public sealed class ProfileEditViewModel
{
    [Required]
    [StringLength(150)]
    [Display(Name = "Full name")]
    public string FullName { get; set; } = string.Empty;

    [Phone]
    [StringLength(30)]
    [Display(Name = "Phone number")]
    public string? PhoneNumber { get; set; }

    [Required]
    [StringLength(12, MinimumLength = 12)]
    public string Version { get; set; } = string.Empty;

    [BindNever]
    public string? Email { get; set; }
}
