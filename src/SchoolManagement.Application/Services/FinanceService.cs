using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Models;

namespace SchoolManagement.Services;

public sealed class FinanceService(IFinanceRepository repository) : IFinanceService
{
    public Task<IReadOnlyList<FeeStructure>> GetFeeStructuresAsync(CancellationToken cancellationToken = default) => repository.ListFeeStructuresAsync(cancellationToken);
    public Task<IReadOnlyList<FeeDueSummary>> GetDueReportAsync(int? academicYearId, CancellationToken cancellationToken = default) => repository.ListDueReportAsync(academicYearId, cancellationToken);
    public Task<IReadOnlyList<FeeReceipt>> GetReceiptsAsync(CancellationToken cancellationToken = default) => repository.ListReceiptsAsync(cancellationToken);
    public Task<FeeReceiptDetailViewModel?> GetReceiptAsync(int paymentId, CancellationToken cancellationToken = default) => repository.GetReceiptAsync(paymentId, cancellationToken);
    public Task<(string? StudentName, string? AdmissionNo, IReadOnlyList<StudentFeeDueItem> Items)> GetStudentDuesAsync(int academicYearId, int studentSlno, CancellationToken cancellationToken = default) => repository.LoadStudentDuesAsync(academicYearId, studentSlno, cancellationToken);

    public Task<OperationResult> CreateFeeStructureAsync(FeeStructureCreateModel model, int actorSerial, CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0) return Task.FromResult(OperationResult.Failure("The signed-in user is not valid. Sign in again."));
        if (string.IsNullOrWhiteSpace(model.FeeName)) return Task.FromResult(OperationResult.Failure("Fee name is required."));
        model.FeeName = model.FeeName.Trim();
        return repository.CreateFeeStructureAsync(model, actorSerial, cancellationToken);
    }

    public Task<OperationResult> CollectFeeAsync(FeeCollectionViewModel model, int actorSerial, CancellationToken cancellationToken = default)
    {
        if (actorSerial <= 0) return Task.FromResult(OperationResult.Failure("The signed-in user is not valid. Sign in again."));
        if (model.PaymentDate.Date > IndianTime.Today) return Task.FromResult(OperationResult.Failure("Payment date cannot be in the future."));
        if (model.Items.All(item => item.PayingAmount <= 0)) return Task.FromResult(OperationResult.Failure("Enter a payment amount for at least one fee item."));
        if (model.Items.Any(item => item.PayingAmount < 0 || item.PayingAmount > item.DueAmount)) return Task.FromResult(OperationResult.Failure("Payment amount cannot exceed the current due amount."));
        model.PaymentMode = string.IsNullOrWhiteSpace(model.PaymentMode) ? "Cash" : model.PaymentMode.Trim();
        return repository.CollectFeeAsync(model, actorSerial, cancellationToken);
    }
}
