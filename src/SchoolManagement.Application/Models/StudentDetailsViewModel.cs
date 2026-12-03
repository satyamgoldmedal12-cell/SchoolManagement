namespace SchoolManagement.Models;

public class StudentDetailsViewModel
{
    public Student Student { get; set; } = null!;
    public IReadOnlyList<StudentGuardian> Guardians { get; set; } = [];
}
