using Microsoft.AspNetCore.Authorization;
using SchoolManagement.Services;

namespace SchoolManagement.Authorization;

public sealed record PageAccessRequirement(bool RequireAdd, string? Path = null) : IAuthorizationRequirement
{
    public const string ReadPolicy = "ModulePageRead";
    public const string AddPolicy = "ModulePageAdd";
    public const string StudentDirectoryReadPolicy = "StudentDirectoryRead";
    public const string StudentAdmissionAddPolicy = "StudentAdmissionAdd";
    public const string StudentPromotionAddPolicy = "StudentPromotionAdd";
    public const string StudentIdCardsReadPolicy = "StudentIdCardsRead";
    public const string DailyAttendanceReadPolicy = "DailyAttendanceRead";
    public const string DailyAttendanceAddPolicy = "DailyAttendanceAdd";
    public const string DailyHomeworkReadPolicy = "DailyHomeworkRead";
    public const string DailyHomeworkAddPolicy = "DailyHomeworkAdd";
    public const string DailyTimetableReadPolicy = "DailyTimetableRead";
    public const string DailyTimetableAddPolicy = "DailyTimetableAdd";
    public const string DailyExamsReadPolicy = "DailyExamsRead";
    public const string DailyExamsAddPolicy = "DailyExamsAdd";
    public const string DailyMarksReadPolicy = "DailyMarksRead";
    public const string DailyMarksAddPolicy = "DailyMarksAdd";
    public const string AcademicYearsReadPolicy = "AcademicYearsRead";
    public const string AcademicYearsAddPolicy = "AcademicYearsAdd";
    public const string ClassSectionsReadPolicy = "ClassSectionsRead";
    public const string ClassSectionsAddPolicy = "ClassSectionsAdd";
    public const string ClassSubjectsReadPolicy = "ClassSubjectsRead";
    public const string ClassSubjectsAddPolicy = "ClassSubjectsAdd";
    public const string FeeStructureReadPolicy = "FeeStructureRead";
    public const string FeeStructureAddPolicy = "FeeStructureAdd";
    public const string FeeCollectionReadPolicy = "FeeCollectionRead";
    public const string FeeCollectionAddPolicy = "FeeCollectionAdd";
    public const string FeeDueReportReadPolicy = "FeeDueReportRead";
    public const string FeeReceiptsReadPolicy = "FeeReceiptsRead";
    public const string ReportCardReadPolicy = "ReportCardRead";
    public const string StudentParentReportsReadPolicy = "StudentParentReportsRead";
    public const string NotificationsReadPolicy = "NotificationsRead";
    public const string NotificationsAddPolicy = "NotificationsAdd";
}

public sealed class PageAccessHandler(PageAccessService pageAccess) : AuthorizationHandler<PageAccessRequirement>
{
    protected override async Task HandleRequirementAsync(AuthorizationHandlerContext context, PageAccessRequirement requirement)
    {
        if (context.Resource is HttpContext httpContext
            && (requirement.Path is not null
                ? await pageAccess.CanAccessPathAsync(context.User, requirement.Path, requirement.RequireAdd,
                    httpContext.RequestAborted)
                : httpContext.Request.RouteValues["controller"] is string controller
                  && await pageAccess.CanAccessAsync(context.User, controller, requirement.RequireAdd,
                      httpContext.RequestAborted)))
        {
            context.Succeed(requirement);
        }
    }
}
