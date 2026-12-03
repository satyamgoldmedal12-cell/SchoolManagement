using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SchoolManagement.Authorization;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Models;
using SchoolManagement.Services;

namespace SchoolManagement.Controllers;

[Authorize]
public sealed class DailyOperationsController(
    IDailyOperationsService dailyOperations,
    IAcademicSetupService academicSetup,
    IClassesService classesService,
    ISubjectService subjectService) : BaseController
{
    [HttpGet]
    public IActionResult Index()
    {
        return RedirectToAction(nameof(Attendance));
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.DailyAttendanceReadPolicy)]
    public async Task<IActionResult> Attendance(int? academicYearId, int? classId, int? sectionId, DateTime? attendanceDate,
        [FromServices] PageAccessService pageAccess, CancellationToken cancellationToken)
    {
        ViewData["CanAdd"] = await pageAccess.CanAccessPathAsync(User, "/DailyOperations/Attendance", requireAdd: true, cancellationToken);
        return View(await BuildAttendanceAsync(academicYearId, classId, sectionId, attendanceDate, cancellationToken));
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.DailyAttendanceAddPolicy)]
    public async Task<IActionResult> Attendance(DailyAttendanceViewModel model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid)
        {
            return View(await BuildAttendanceAsync(model.AcademicYearId, model.ClassId, model.SectionId, model.AttendanceDate, cancellationToken, model));
        }

        var result = await dailyOperations.SaveAttendanceAsync(model, await GetCurrentUserSlnoAsync(cancellationToken), cancellationToken);
        if (!result.Succeeded)
        {
            AddModelErrors(result);
            return View(await BuildAttendanceAsync(model.AcademicYearId, model.ClassId, model.SectionId, model.AttendanceDate, cancellationToken, model));
        }

        ShowResultMessage(result, $"Attendance saved for {result.Id} student(s).");
        return RedirectToAction(nameof(Attendance), new { academicYearId = model.AcademicYearId, classId = model.ClassId, sectionId = model.SectionId, attendanceDate = model.AttendanceDate.ToString("yyyy-MM-dd") });
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.DailyHomeworkReadPolicy)]
    public async Task<IActionResult> Homework([FromServices] PageAccessService pageAccess, CancellationToken cancellationToken)
    {
        ViewData["CanAdd"] = await pageAccess.CanAccessPathAsync(User, "/DailyOperations/Homework", requireAdd: true, cancellationToken);
        return View(await BuildHomeworkPageAsync(cancellationToken));
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.DailyHomeworkAddPolicy)]
    public async Task<IActionResult> Homework(HomeworkPageViewModel model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid)
        {
            return View(await BuildHomeworkPageAsync(cancellationToken, model.NewHomework));
        }

        var result = await dailyOperations.CreateHomeworkAsync(model.NewHomework, await GetCurrentUserSlnoAsync(cancellationToken), cancellationToken);
        if (!result.Succeeded)
        {
            AddModelErrors(result);
            return View(await BuildHomeworkPageAsync(cancellationToken, model.NewHomework));
        }

        ShowResultMessage(result, "Homework assigned.");
        return RedirectToAction(nameof(Homework));
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.DailyTimetableReadPolicy)]
    public async Task<IActionResult> Timetable([FromServices] PageAccessService pageAccess, CancellationToken cancellationToken)
    {
        ViewData["CanAdd"] = await pageAccess.CanAccessPathAsync(User, "/DailyOperations/Timetable", requireAdd: true, cancellationToken);
        return View(await BuildTimetablePageAsync(cancellationToken));
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.DailyTimetableAddPolicy)]
    public async Task<IActionResult> Timetable(TimetablePageViewModel model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid)
        {
            return View(await BuildTimetablePageAsync(cancellationToken, model.NewTimetable));
        }

        var result = await dailyOperations.CreateTimetableAsync(model.NewTimetable, await GetCurrentUserSlnoAsync(cancellationToken), cancellationToken);
        if (!result.Succeeded)
        {
            AddModelErrors(result);
            return View(await BuildTimetablePageAsync(cancellationToken, model.NewTimetable));
        }

        ShowResultMessage(result, "Timetable period created.");
        return RedirectToAction(nameof(Timetable));
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.DailyExamsReadPolicy)]
    public async Task<IActionResult> Exams([FromServices] PageAccessService pageAccess, CancellationToken cancellationToken)
    {
        ViewData["CanAdd"] = await pageAccess.CanAccessPathAsync(User, "/DailyOperations/Exams", requireAdd: true, cancellationToken);
        return View(await BuildExamsPageAsync(cancellationToken));
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.DailyExamsAddPolicy)]
    public async Task<IActionResult> Exams(ExamPageViewModel model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid) return View(await BuildExamsPageAsync(cancellationToken, model.NewExam));
        var result = await dailyOperations.CreateExamAsync(model.NewExam, await GetCurrentUserSlnoAsync(cancellationToken), cancellationToken);
        if (!result.Succeeded) { AddModelErrors(result); return View(await BuildExamsPageAsync(cancellationToken, model.NewExam)); }
        ShowResultMessage(result, "Exam created. Add subject schedules before entering marks.");
        return RedirectToAction(nameof(Exams));
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.DailyExamsAddPolicy)]
    public async Task<IActionResult> PublishExam(int examId, CancellationToken cancellationToken)
    {
        var result = await dailyOperations.PublishExamAsync(examId, await GetCurrentUserSlnoAsync(cancellationToken), cancellationToken);
        ShowResultMessage(result, "Exam result published.");
        return RedirectToAction(nameof(Exams));
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.DailyExamsReadPolicy)]
    public async Task<IActionResult> ExamSchedules([FromServices] PageAccessService pageAccess, CancellationToken cancellationToken)
    {
        ViewData["CanAdd"] = await pageAccess.CanAccessPathAsync(User, "/DailyOperations/Exams", requireAdd: true, cancellationToken);
        return View(await BuildSchedulesPageAsync(cancellationToken));
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.DailyExamsAddPolicy)]
    public async Task<IActionResult> ExamSchedules(ExamSchedulePageViewModel model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid) return View(await BuildSchedulesPageAsync(cancellationToken, model.NewSchedule));
        var result = await dailyOperations.CreateExamScheduleAsync(model.NewSchedule, await GetCurrentUserSlnoAsync(cancellationToken), cancellationToken);
        if (!result.Succeeded) { AddModelErrors(result); return View(await BuildSchedulesPageAsync(cancellationToken, model.NewSchedule)); }
        ShowResultMessage(result, "Exam subject schedule created.");
        return RedirectToAction(nameof(ExamSchedules));
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.DailyMarksReadPolicy)]
    public async Task<IActionResult> Marks(int? examScheduleId, [FromServices] PageAccessService pageAccess, CancellationToken cancellationToken)
    {
        ViewData["CanAdd"] = await pageAccess.CanAccessPathAsync(User, "/DailyOperations/Marks", requireAdd: true, cancellationToken);
        return View(await BuildMarksPageAsync(examScheduleId, cancellationToken));
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.DailyMarksAddPolicy)]
    public async Task<IActionResult> Marks(ExamMarksPageViewModel model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid) return View(await BuildMarksPageAsync(model.ExamScheduleId, cancellationToken, model));
        var result = await dailyOperations.SaveExamMarksAsync(model, await GetCurrentUserSlnoAsync(cancellationToken), cancellationToken);
        if (!result.Succeeded) { AddModelErrors(result); return View(await BuildMarksPageAsync(model.ExamScheduleId, cancellationToken, model)); }
        ShowResultMessage(result, $"Marks saved for {result.Id} student(s).");
        return RedirectToAction(nameof(Marks), new { examScheduleId = model.ExamScheduleId });
    }

    private async Task<DailyAttendanceViewModel> BuildAttendanceAsync(int? academicYearId, int? classId, int? sectionId,
        DateTime? date, CancellationToken cancellationToken, DailyAttendanceViewModel? form = null)
    {
        var model = form ?? new DailyAttendanceViewModel
        {
            AcademicYearId = academicYearId ?? 0,
            ClassId = classId ?? 0,
            SectionId = sectionId,
            AttendanceDate = date?.Date ?? IndianTime.Today
        };

        model.AcademicYears = await academicSetup.GetAcademicYearsAsync(cancellationToken);
        model.Classes = await classesService.GetClassesAsync(cancellationToken);
        model.Sections = await academicSetup.GetSectionsAsync(cancellationToken);

        if (model.AcademicYearId == 0)
            model.AcademicYearId = model.AcademicYears.FirstOrDefault(item => item.IsActive)?.AcademicYearId ?? 0;

        if (form is null && model.AcademicYearId > 0 && model.ClassId > 0)
            model.Students = (await dailyOperations.LoadAttendanceAsync(model.AcademicYearId, model.ClassId, model.SectionId, model.AttendanceDate, cancellationToken)).ToList();

        return model;
    }

    private async Task<HomeworkPageViewModel> BuildHomeworkPageAsync(CancellationToken cancellationToken, HomeworkCreateModel? form = null)
    {
        var model = new HomeworkPageViewModel { NewHomework = form ?? new HomeworkCreateModel() };
        model.AcademicYears = await academicSetup.GetAcademicYearsAsync(cancellationToken);
        model.Classes = await classesService.GetClassesAsync(cancellationToken);
        model.Sections = await academicSetup.GetSectionsAsync(cancellationToken);
        model.Subjects = await subjectService.GetSubjectsAsync(cancellationToken);
        model.Homework = await dailyOperations.GetHomeworkAsync(cancellationToken);
        if (form is null) model.NewHomework.AcademicYearId = model.AcademicYears.FirstOrDefault(item => item.IsActive)?.AcademicYearId ?? 0;
        return model;
    }

    private async Task<TimetablePageViewModel> BuildTimetablePageAsync(CancellationToken cancellationToken, TimetableCreateModel? form = null)
    {
        var model = new TimetablePageViewModel { NewTimetable = form ?? new TimetableCreateModel() };
        model.AcademicYears = await academicSetup.GetAcademicYearsAsync(cancellationToken);
        model.Classes = await classesService.GetClassesAsync(cancellationToken);
        model.Sections = await academicSetup.GetSectionsAsync(cancellationToken);
        model.Subjects = await subjectService.GetSubjectsAsync(cancellationToken);
        model.Timetable = await dailyOperations.GetTimetableAsync(cancellationToken);
        if (form is null) model.NewTimetable.AcademicYearId = model.AcademicYears.FirstOrDefault(item => item.IsActive)?.AcademicYearId ?? 0;
        return model;
    }

    private async Task<ExamPageViewModel> BuildExamsPageAsync(CancellationToken cancellationToken, ExamCreateModel? form = null)
    {
        var model = new ExamPageViewModel { NewExam = form ?? new ExamCreateModel() };
        model.AcademicYears = await academicSetup.GetAcademicYearsAsync(cancellationToken);
        model.Exams = await dailyOperations.GetExamsAsync(cancellationToken);
        if (form is null) model.NewExam.AcademicYearId = model.AcademicYears.FirstOrDefault(item => item.IsActive)?.AcademicYearId ?? 0;
        return model;
    }

    private async Task<ExamSchedulePageViewModel> BuildSchedulesPageAsync(CancellationToken cancellationToken, ExamScheduleCreateModel? form = null)
    {
        var model = new ExamSchedulePageViewModel { NewSchedule = form ?? new ExamScheduleCreateModel() };
        model.Exams = await dailyOperations.GetExamsAsync(cancellationToken);
        model.Classes = await classesService.GetClassesAsync(cancellationToken);
        model.Subjects = await subjectService.GetSubjectsAsync(cancellationToken);
        model.Schedules = await dailyOperations.GetExamSchedulesAsync(cancellationToken);
        return model;
    }

    private async Task<ExamMarksPageViewModel> BuildMarksPageAsync(int? examScheduleId, CancellationToken cancellationToken,
        ExamMarksPageViewModel? form = null)
    {
        var model = form ?? new ExamMarksPageViewModel { ExamScheduleId = examScheduleId ?? 0 };
        model.Schedules = await dailyOperations.GetExamSchedulesAsync(cancellationToken);
        if (form is null && model.ExamScheduleId > 0)
        {
            var loaded = await dailyOperations.LoadExamMarksAsync(model.ExamScheduleId, cancellationToken);
            if (loaded.Schedule is not null)
            {
                model.MaxMarks = loaded.Schedule.MaxMarks;
                model.PassMarks = loaded.Schedule.PassMarks;
                model.ScheduleLabel = $"{loaded.Schedule.ExamName} · {loaded.Schedule.ClassName} · {loaded.Schedule.SubjectName}";
                model.Students = loaded.Students.ToList();
            }
        }

        return model;
    }
}
