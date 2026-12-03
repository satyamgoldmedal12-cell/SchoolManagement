namespace SchoolManagement.Models;

public class StudentSummaryDto
{
    public int Slno { get; set; }
    public string AdmissionNo { get; set; } = string.Empty;
    public DateTime AdmissionDate { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string FirstName { get; set; } = string.Empty;
    public string LastName { get; set; } = string.Empty;
    public string Gender { get; set; } = string.Empty;
    public DateTime DateOfBirth { get; set; }
    public string MobileNumber { get; set; } = string.Empty;
    public string? Email { get; set; }
    public string ClassName { get; set; } = string.Empty;
    public int? CurrentSectionId { get; set; }
    public int? RollNo { get; set; }
    public string? PhotoPath { get; set; }
    public byte Status { get; set; }
    public DateTime Createdt { get; set; }
    public long LogNo { get; set; }
    public string? PrimaryGuardianName { get; set; }
    public string? PrimaryGuardianMobile { get; set; }
    public int TotalCount { get; set; }
}
