namespace SchoolManagement.Models;

public sealed class AdminSetupDashboard
{
    public int ActiveUsers { get; set; }
    public int Roles { get; set; }
    public int Designations { get; set; }
    public int Classes { get; set; }
    public int Subjects { get; set; }
    public int ActiveStudents { get; set; }
    public int Sections { get; set; }
    public string? ActiveAcademicYear { get; set; }
}
