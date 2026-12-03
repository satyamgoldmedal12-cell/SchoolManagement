using System.ComponentModel.DataAnnotations;

namespace SchoolManagement.Models;

public sealed class FeeStructure
{
    public int FeeStructureId { get; set; }
    public string AcademicYearName { get; set; } = string.Empty;
    public int AcademicYearId { get; set; }
    public string ClassName { get; set; } = string.Empty;
    public int ClassId { get; set; }
    public string FeeName { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public DateTime? DueDate { get; set; }
    public bool IsActive { get; set; }
}

public sealed class FeeStructureCreateModel
{
    [Range(1, int.MaxValue, ErrorMessage = "Choose an academic year.")]
    public int AcademicYearId { get; set; }
    [Range(1, int.MaxValue, ErrorMessage = "Choose a class.")]
    public int ClassId { get; set; }
    [Required, StringLength(100)]
    [Display(Name = "Fee name")]
    public string FeeName { get; set; } = string.Empty;
    [Range(typeof(decimal), "0.01", "9999999")]
    public decimal Amount { get; set; }
    [DataType(DataType.Date)]
    [Display(Name = "Due date")]
    public DateTime? DueDate { get; set; }
}

public sealed class FeeStructurePageViewModel
{
    public FeeStructureCreateModel NewFee { get; set; } = new();
    public IReadOnlyList<AcademicYear> AcademicYears { get; set; } = [];
    public IReadOnlyList<Classes> Classes { get; set; } = [];
    public IReadOnlyList<FeeStructure> Structures { get; set; } = [];
}

public sealed class StudentFeeDueItem
{
    public int FeeStructureId { get; set; }
    public string FeeName { get; set; } = string.Empty;
    public decimal Amount { get; set; }
    public decimal PaidAmount { get; set; }
    public decimal DueAmount { get; set; }
    public decimal PayingAmount { get; set; }
}

public sealed class FeeCollectionStudent
{
    public string StudentName { get; set; } = string.Empty;
    public string AdmissionNo { get; set; } = string.Empty;
}

public sealed class FeeCollectionViewModel
{
    [Range(1, int.MaxValue, ErrorMessage = "Choose an academic year.")]
    public int AcademicYearId { get; set; }
    [Range(1, int.MaxValue, ErrorMessage = "Choose a student.")]
    public int StudentSlno { get; set; }
    public string? StudentName { get; set; }
    public string? AdmissionNo { get; set; }
    [Required, DataType(DataType.Date)]
    public DateTime PaymentDate { get; set; } = IndianTime.Today;
    [Required, StringLength(20)]
    public string PaymentMode { get; set; } = "Cash";
    [StringLength(100)]
    public string? ReferenceNo { get; set; }
    [StringLength(300)]
    public string? Remarks { get; set; }
    public List<StudentFeeDueItem> Items { get; set; } = [];
    public IReadOnlyList<AcademicYear> AcademicYears { get; set; } = [];
    public IReadOnlyList<StudentSummaryDto> Students { get; set; } = [];
    public decimal TotalPaying => Items.Sum(item => item.PayingAmount);
}

public sealed class FeeDueSummary
{
    public int StudentSlno { get; set; }
    public string AdmissionNo { get; set; } = string.Empty;
    public string StudentName { get; set; } = string.Empty;
    public string ClassName { get; set; } = string.Empty;
    public decimal TotalFee { get; set; }
    public decimal PaidAmount { get; set; }
    public decimal DueAmount { get; set; }
}

public sealed class FeeReceipt
{
    public int PaymentId { get; set; }
    public string ReceiptNo { get; set; } = string.Empty;
    public DateTime PaymentDate { get; set; }
    public string PaymentMode { get; set; } = string.Empty;
    public string? ReferenceNo { get; set; }
    public string? Remarks { get; set; }
    public string AcademicYearName { get; set; } = string.Empty;
    public string AdmissionNo { get; set; } = string.Empty;
    public string StudentName { get; set; } = string.Empty;
    public string ClassName { get; set; } = string.Empty;
    public decimal TotalAmount { get; set; }
}

public sealed class FeeReceiptItem
{
    public string FeeName { get; set; } = string.Empty;
    public decimal Amount { get; set; }
}

public sealed class FeeReceiptDetailViewModel
{
    public FeeReceipt Receipt { get; set; } = new();
    public IReadOnlyList<FeeReceiptItem> Items { get; set; } = [];
}
