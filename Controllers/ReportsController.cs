using Microsoft.AspNetCore.Authorization; using Microsoft.AspNetCore.Mvc; using SchoolManagement.Authorization; using SchoolManagement.Interfaces.ServiceInterfaces; using SchoolManagement.Models; using SchoolManagement.Services;
namespace SchoolManagement.Controllers;
[Authorize] public sealed class ReportsController(IReportCommunicationService reports, IDailyOperationsService daily, IStudentService students):BaseController
{
    public IActionResult Index()=>RedirectToAction(nameof(ReportCard));
    [Authorize(Policy=PageAccessRequirement.ReportCardReadPolicy)] public async Task<IActionResult>
        ReportCard(int? examId,int? studentSlno,CancellationToken ct){var m=new ReportCardViewModel{ExamId=examId??0,StudentSlno=studentSlno??0,Exams=await daily.GetExamsAsync(ct),Students=await students.GetStudentsAsync(status:1,pageNumber:1,pageSize:100, cancellationToken:ct)};if(m.ExamId>0&&m.StudentSlno>0){var x=await reports.GetReportCardAsync(m.ExamId,m.StudentSlno,ct);m.StudentName=x.StudentName;m.AdmissionNo=x.AdmissionNo;m.ExamName=x.ExamName;m.Rows=x.Rows;}return View(m);}
    [Authorize(Policy=PageAccessRequirement.StudentParentReportsReadPolicy)] public async Task<IActionResult> StudentParentReports(CancellationToken ct)=>View(await reports.GetRecipientsAsync(ct));
    [Authorize(Policy=PageAccessRequirement.NotificationsReadPolicy)] public async Task<IActionResult> Notifications([FromServices] PageAccessService access,CancellationToken ct){return View(new CommunicationModel{Recipients=await reports.GetRecipientsAsync(ct)});}
    [HttpPost,Authorize(Policy=PageAccessRequirement.NotificationsAddPolicy)] public async Task<IActionResult> Notifications(CommunicationModel m,CancellationToken ct){m.Recipients=await reports.GetRecipientsAsync(ct);if(!ModelState.IsValid)return View(m);var r=await reports.SendEmailAsync(m,ct);if(!r.Succeeded){AddModelErrors(r);return View(m);}ShowResultMessage(r,"Email notification sent.");return RedirectToAction(nameof(Notifications));}
}
