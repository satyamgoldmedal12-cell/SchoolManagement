using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.ServiceInterfaces;

public interface IFinanceService
{
    Task<IReadOnlyList<FeeStructure>> GetFeeStructuresAsync(CancellationToken cancellationToken = default);
    Task<OperationResult> CreateFeeStructureAsync(FeeStructureCreateModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<(string? StudentName, string? AdmissionNo, IReadOnlyList<StudentFeeDueItem> Items)> GetStudentDuesAsync(int academicYearId, int studentSlno, CancellationToken cancellationToken = default);
    Task<OperationResult> CollectFeeAsync(FeeCollectionViewModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<FeeDueSummary>> GetDueReportAsync(int? academicYearId, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<FeeReceipt>> GetReceiptsAsync(CancellationToken cancellationToken = default);
    Task<FeeReceiptDetailViewModel?> GetReceiptAsync(int paymentId, CancellationToken cancellationToken = default);
}
