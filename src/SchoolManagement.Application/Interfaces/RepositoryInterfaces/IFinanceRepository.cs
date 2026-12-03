using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.RepositoryInterfaces;

public interface IFinanceRepository
{
    Task<IReadOnlyList<FeeStructure>> ListFeeStructuresAsync(CancellationToken cancellationToken = default);
    Task<OperationResult> CreateFeeStructureAsync(FeeStructureCreateModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<(string? StudentName, string? AdmissionNo, IReadOnlyList<StudentFeeDueItem> Items)> LoadStudentDuesAsync(int academicYearId, int studentSlno, CancellationToken cancellationToken = default);
    Task<OperationResult> CollectFeeAsync(FeeCollectionViewModel model, int actorSerial, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<FeeDueSummary>> ListDueReportAsync(int? academicYearId, CancellationToken cancellationToken = default);
    Task<IReadOnlyList<FeeReceipt>> ListReceiptsAsync(CancellationToken cancellationToken = default);
    Task<FeeReceiptDetailViewModel?> GetReceiptAsync(int paymentId, CancellationToken cancellationToken = default);
}
