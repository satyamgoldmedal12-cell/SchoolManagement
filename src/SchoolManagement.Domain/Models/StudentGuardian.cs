namespace SchoolManagement.Models;

public class StudentGuardian
{
    public int Slno { get; set; }
    public int StudentSlno { get; set; }
    public string RelationshipType { get; set; } = "Father";
    public string GuardianName { get; set; } = string.Empty;
    public string? Occupation { get; set; }
    public string MobileNumber { get; set; } = string.Empty;
    public string? Email { get; set; }
    public decimal? AnnualIncome { get; set; }
    public bool IsPrimaryContact { get; set; } = true;

    // Compulsory Audit Properties
    public int? CreateId { get; set; }
    public int? CreateBy { get; set; }
    public DateTime Createdt { get; set; } = IndianTime.Now;
    public int? LmodifyBy { get; set; }
    public DateTime? Lmodifydt { get; set; }
    public int? DelUid { get; set; }
    public DateTime? DelUdt { get; set; }
    public long LogNo { get; set; } = 1;
}
