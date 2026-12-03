using SchoolManagement.Models;
namespace SchoolManagement.Interfaces.ServiceInterfaces;
public interface IReportCommunicationService { Task<(string? StudentName,string? AdmissionNo,string? ExamName,IReadOnlyList<ReportCardRow> Rows)> GetReportCardAsync(int examId,int studentSlno,CancellationToken ct=default); Task<IReadOnlyList<StudentParentReportRow>> GetRecipientsAsync(CancellationToken ct=default); Task<OperationResult> SendEmailAsync(CommunicationModel model,CancellationToken ct=default); }
