using System.ComponentModel.DataAnnotations;

namespace SchoolManagement.Models;

public sealed class AttendanceStudentRow
{
    public int StudentSlno { get; set; }
    public string AdmissionNo { get; set; } = string.Empty;
    public string StudentName { get; set; } = string.Empty;
    public string? SectionName { get; set; }
    public int? RollNo { get; set; }
    public byte Status { get; set; } = 1;
    public string? Remarks { get; set; }
}

public sealed class DailyAttendanceViewModel
{
    [Range(1, int.MaxValue, ErrorMessage = "Choose an academic year.")]
    public int AcademicYearId { get; set; }

    [Range(1, int.MaxValue, ErrorMessage = "Choose a class.")]
    public int ClassId { get; set; }

    public int? SectionId { get; set; }

    [Required, DataType(DataType.Date)]
    [Display(Name = "Attendance date")]
    public DateTime AttendanceDate { get; set; } = IndianTime.Today;

    [MinLength(1, ErrorMessage = "No students are available to save attendance.")]
    public List<AttendanceStudentRow> Students { get; set; } = [];
    public IReadOnlyList<AcademicYear> AcademicYears { get; set; } = [];
    public IReadOnlyList<Classes> Classes { get; set; } = [];
    public IReadOnlyList<ClassSection> Sections { get; set; } = [];
}

public sealed class HomeworkItem
{
    public int HomeworkId { get; set; }
    public string AcademicYearName { get; set; } = string.Empty;
    public string ClassName { get; set; } = string.Empty;
    public string? SectionName { get; set; }
    public string SubjectName { get; set; } = string.Empty;
    public string Title { get; set; } = string.Empty;
    public string? Description { get; set; }
    public DateTime AssignedDate { get; set; }
    public DateTime DueDate { get; set; }
}

public sealed class HomeworkCreateModel : IValidatableObject
{
    [Range(1, int.MaxValue, ErrorMessage = "Choose an academic year.")]
    public int AcademicYearId { get; set; }
    [Range(1, int.MaxValue, ErrorMessage = "Choose a class.")]
    public int ClassId { get; set; }
    public int? SectionId { get; set; }
    [Range(1, int.MaxValue, ErrorMessage = "Choose a subject.")]
    public int SubjectId { get; set; }
    [Required, StringLength(150)]
    public string Title { get; set; } = string.Empty;
    [StringLength(2000)]
    public string? Description { get; set; }
    [Required, DataType(DataType.Date)]
    public DateTime AssignedDate { get; set; } = IndianTime.Today;
    [Required, DataType(DataType.Date)]
    public DateTime DueDate { get; set; } = IndianTime.Today.AddDays(1);

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (DueDate.Date < AssignedDate.Date)
            yield return new ValidationResult("Due date cannot be before assigned date.", [nameof(DueDate)]);
    }
}

public sealed class HomeworkPageViewModel
{
    public HomeworkCreateModel NewHomework { get; set; } = new();
    public IReadOnlyList<HomeworkItem> Homework { get; set; } = [];
    public IReadOnlyList<AcademicYear> AcademicYears { get; set; } = [];
    public IReadOnlyList<Classes> Classes { get; set; } = [];
    public IReadOnlyList<ClassSection> Sections { get; set; } = [];
    public IReadOnlyList<Subjectmodel> Subjects { get; set; } = [];
}

public sealed class TimetableItem
{
    public int TimetableId { get; set; }
    public string AcademicYearName { get; set; } = string.Empty;
    public string ClassName { get; set; } = string.Empty;
    public string? SectionName { get; set; }
    public string SubjectName { get; set; } = string.Empty;
    public byte DayOfWeek { get; set; }
    public string DayName => DayOfWeek switch { 1 => "Monday", 2 => "Tuesday", 3 => "Wednesday", 4 => "Thursday", 5 => "Friday", 6 => "Saturday", 7 => "Sunday", _ => "" };
    public byte PeriodNo { get; set; }
    public TimeSpan? StartTime { get; set; }
    public TimeSpan? EndTime { get; set; }
    public string? RoomName { get; set; }
}

public sealed class TimetableCreateModel : IValidatableObject
{
    [Range(1, int.MaxValue, ErrorMessage = "Choose an academic year.")]
    public int AcademicYearId { get; set; }
    [Range(1, int.MaxValue, ErrorMessage = "Choose a class.")]
    public int ClassId { get; set; }
    public int? SectionId { get; set; }
    [Range(1, int.MaxValue, ErrorMessage = "Choose a subject.")]
    public int SubjectId { get; set; }
    [Range(1, 7, ErrorMessage = "Choose a valid day.")]
    [Display(Name = "Day")]
    public byte DayOfWeek { get; set; } = 1;
    [Range(1, 12, ErrorMessage = "Period number must be between 1 and 12.")]
    [Display(Name = "Period")]
    public byte PeriodNo { get; set; }
    [DataType(DataType.Time)]
    public TimeSpan? StartTime { get; set; }
    [DataType(DataType.Time)]
    public TimeSpan? EndTime { get; set; }
    [StringLength(50)]
    [Display(Name = "Room")]
    public string? RoomName { get; set; }

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (StartTime.HasValue && EndTime.HasValue && EndTime <= StartTime)
            yield return new ValidationResult("End time must be after start time.", [nameof(EndTime)]);
    }
}

public sealed class TimetablePageViewModel
{
    public TimetableCreateModel NewTimetable { get; set; } = new();
    public IReadOnlyList<TimetableItem> Timetable { get; set; } = [];
    public IReadOnlyList<AcademicYear> AcademicYears { get; set; } = [];
    public IReadOnlyList<Classes> Classes { get; set; } = [];
    public IReadOnlyList<ClassSection> Sections { get; set; } = [];
    public IReadOnlyList<Subjectmodel> Subjects { get; set; } = [];
}

public sealed class ExamItem
{
    public int ExamId { get; set; }
    public string AcademicYearName { get; set; } = string.Empty;
    public string ExamName { get; set; } = string.Empty;
    public DateTime StartDate { get; set; }
    public DateTime EndDate { get; set; }
    public bool IsPublished { get; set; }
}

public sealed class ExamCreateModel : IValidatableObject
{
    [Range(1, int.MaxValue, ErrorMessage = "Choose an academic year.")]
    public int AcademicYearId { get; set; }
    [Required, StringLength(100)]
    [Display(Name = "Exam name")]
    public string ExamName { get; set; } = string.Empty;
    [Required, DataType(DataType.Date)]
    [Display(Name = "Start date")]
    public DateTime StartDate { get; set; } = IndianTime.Today;
    [Required, DataType(DataType.Date)]
    [Display(Name = "End date")]
    public DateTime EndDate { get; set; } = IndianTime.Today;

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (EndDate.Date < StartDate.Date)
            yield return new ValidationResult("End date cannot be before start date.", [nameof(EndDate)]);
    }
}

public sealed class ExamPageViewModel
{
    public ExamCreateModel NewExam { get; set; } = new();
    public IReadOnlyList<AcademicYear> AcademicYears { get; set; } = [];
    public IReadOnlyList<ExamItem> Exams { get; set; } = [];
}

public sealed class ExamScheduleItem
{
    public int ExamScheduleId { get; set; }
    public int ExamId { get; set; }
    public string ExamName { get; set; } = string.Empty;
    public string AcademicYearName { get; set; } = string.Empty;
    public string ClassName { get; set; } = string.Empty;
    public string SubjectName { get; set; } = string.Empty;
    public DateTime ExamDate { get; set; }
    public decimal MaxMarks { get; set; }
    public decimal PassMarks { get; set; }
    public TimeSpan? StartTime { get; set; }
    public TimeSpan? EndTime { get; set; }
}

public sealed class ExamScheduleCreateModel : IValidatableObject
{
    [Range(1, int.MaxValue, ErrorMessage = "Choose an exam.")]
    public int ExamId { get; set; }
    [Range(1, int.MaxValue, ErrorMessage = "Choose a class.")]
    public int ClassId { get; set; }
    [Range(1, int.MaxValue, ErrorMessage = "Choose a subject.")]
    public int SubjectId { get; set; }
    [Required, DataType(DataType.Date)]
    public DateTime ExamDate { get; set; } = IndianTime.Today;
    [Range(typeof(decimal), "1", "9999")]
    [Display(Name = "Maximum marks")]
    public decimal MaxMarks { get; set; } = 100;
    [Range(typeof(decimal), "0", "9999")]
    [Display(Name = "Pass marks")]
    public decimal PassMarks { get; set; } = 35;
    [DataType(DataType.Time)]
    public TimeSpan? StartTime { get; set; }
    [DataType(DataType.Time)]
    public TimeSpan? EndTime { get; set; }

    public IEnumerable<ValidationResult> Validate(ValidationContext validationContext)
    {
        if (PassMarks > MaxMarks) yield return new ValidationResult("Pass marks cannot exceed maximum marks.", [nameof(PassMarks)]);
        if (StartTime.HasValue && EndTime.HasValue && EndTime <= StartTime) yield return new ValidationResult("End time must be after start time.", [nameof(EndTime)]);
    }
}

public sealed class ExamSchedulePageViewModel
{
    public ExamScheduleCreateModel NewSchedule { get; set; } = new();
    public IReadOnlyList<ExamItem> Exams { get; set; } = [];
    public IReadOnlyList<Classes> Classes { get; set; } = [];
    public IReadOnlyList<Subjectmodel> Subjects { get; set; } = [];
    public IReadOnlyList<ExamScheduleItem> Schedules { get; set; } = [];
}

public sealed class ExamMarkRow
{
    public int StudentSlno { get; set; }
    public string AdmissionNo { get; set; } = string.Empty;
    public string StudentName { get; set; } = string.Empty;
    public int? RollNo { get; set; }
    public decimal? ObtainedMarks { get; set; }
    public bool IsAbsent { get; set; }
    public string? Remarks { get; set; }
}

public sealed class ExamMarksPageViewModel
{
    [Range(1, int.MaxValue, ErrorMessage = "Choose an exam schedule.")]
    public int ExamScheduleId { get; set; }
    public decimal MaxMarks { get; set; }
    public decimal PassMarks { get; set; }
    public string? ScheduleLabel { get; set; }
    public List<ExamMarkRow> Students { get; set; } = [];
    public IReadOnlyList<ExamScheduleItem> Schedules { get; set; } = [];
}
