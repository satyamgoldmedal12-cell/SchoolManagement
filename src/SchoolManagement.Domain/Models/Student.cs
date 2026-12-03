namespace SchoolManagement.Models;

public class Student
{
    public int Slno { get; set; }
    public string AdmissionNo { get; set; } = string.Empty;
    public DateTime AdmissionDate { get; set; } = DateTime.Today;
    public string FirstName { get; set; } = string.Empty;
    public string? MiddleName { get; set; }
    public string LastName { get; set; } = string.Empty;
    public string FullName { get; set; } = string.Empty;
    public DateTime DateOfBirth { get; set; }
    public string Gender { get; set; } = "M";
    public string? BloodGroup { get; set; }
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
    public int? RollNo { get; set; }
    public string? PhotoPath { get; set; }
    public byte Status { get; set; } = 1;

    // Compulsory Audit Properties
    public int? CreateId { get; set; }
    public int? CreateBy { get; set; }
    public DateTime Createdt { get; set; } = IndianTime.Now;
    public int? LmodifyBy { get; set; }
    public DateTime? Lmodifydt { get; set; }
    public int? DelUid { get; set; }
    public DateTime? DelUdt { get; set; }
    public long LogNo { get; set; } = 1;
    public string? RowVersion { get; set; }
}
