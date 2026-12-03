using SchoolManagement.Models;
namespace SchoolManagement.Interfaces.RepositoryInterfaces;
public interface IReportCommunicationRepository { Task<(string? StudentName,string? AdmissionNo,string? ExamName,IReadOnlyList<ReportCardRow> Rows)> LoadReportCardAsync(int examId,int studentSlno,CancellationToken ct=default); Task<IReadOnlyList<StudentParentReportRow>> ListRecipientsAsync(CancellationToken ct=default); }
