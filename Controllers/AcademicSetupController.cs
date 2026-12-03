using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SchoolManagement.Authorization;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Models;
using SchoolManagement.Services;

namespace SchoolManagement.Controllers;

[Authorize]
public sealed class AcademicSetupController(
    IAcademicSetupService academicSetup,
    IClassesService classesService,
    ISubjectService subjectService) : BaseController
{
    [HttpGet]
    public IActionResult Index()
    {
        return RedirectToAction(nameof(AcademicYears));
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.AcademicYearsReadPolicy)]
    public async Task<IActionResult> AcademicYears([FromServices] PageAccessService pageAccess, CancellationToken cancellationToken)
    {
        ViewData["CanAdd"] = await pageAccess.CanAccessPathAsync(User, "/AcademicSetup/AcademicYears", requireAdd: true, cancellationToken);
        return View(await academicSetup.GetAcademicYearsAsync(cancellationToken));
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.AcademicYearsAddPolicy)]
    public async Task<IActionResult> AcademicYears(AcademicYearCreateModel model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid)
        {
            TempData["Warning"] = "Correct the academic year details and try again.";
            return RedirectToAction(nameof(AcademicYears));
        }

        var result = await academicSetup.CreateAcademicYearAsync(model, await GetCurrentUserSlnoAsync(cancellationToken), cancellationToken);
        ShowResultMessage(result, "Academic year created.");
        return RedirectToAction(nameof(AcademicYears));
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.ClassSectionsReadPolicy)]
    public async Task<IActionResult> Sections([FromServices] PageAccessService pageAccess, CancellationToken cancellationToken)
    {
        ViewData["CanAdd"] = await pageAccess.CanAccessPathAsync(User, "/AcademicSetup/Sections", requireAdd: true, cancellationToken);
        return View(await BuildSectionsPageAsync(cancellationToken));
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.ClassSectionsAddPolicy)]
    public async Task<IActionResult> Sections(ClassSectionPageViewModel model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid)
        {
            ModelState.AddModelError(string.Empty, "Correct the section details and try again.");
            return View(await BuildSectionsPageAsync(cancellationToken, model.NewSection));
        }

        var result = await academicSetup.CreateSectionAsync(model.NewSection, await GetCurrentUserSlnoAsync(cancellationToken), cancellationToken);
        if (!result.Succeeded)
        {
            AddModelErrors(result);
            return View(await BuildSectionsPageAsync(cancellationToken, model.NewSection));
        }

        ShowResultMessage(result, "Section created.");
        return RedirectToAction(nameof(Sections));
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.ClassSubjectsReadPolicy)]
    public async Task<IActionResult> ClassSubjects(int? academicYearId, int? classId,
        [FromServices] PageAccessService pageAccess, CancellationToken cancellationToken)
    {
        ViewData["CanAdd"] = await pageAccess.CanAccessPathAsync(User, "/AcademicSetup/ClassSubjects", requireAdd: true, cancellationToken);
        return View(await BuildClassSubjectsPageAsync(academicYearId, classId, cancellationToken));
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.ClassSubjectsAddPolicy)]
    public async Task<IActionResult> ClassSubjects(ClassSubjectSetupViewModel model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid)
        {
            return View(await BuildClassSubjectsPageAsync(model.AcademicYearId, model.ClassId, cancellationToken, model));
        }

        var result = await academicSetup.SaveClassSubjectsAsync(model, await GetCurrentUserSlnoAsync(cancellationToken), cancellationToken);
        if (!result.Succeeded)
        {
            AddModelErrors(result);
            return View(await BuildClassSubjectsPageAsync(model.AcademicYearId, model.ClassId, cancellationToken, model));
        }

        ShowResultMessage(result, $"{result.Id} subject(s) saved for the selected class.");
        return RedirectToAction(nameof(ClassSubjects), new { academicYearId = model.AcademicYearId, classId = model.ClassId });
    }

    private async Task<ClassSectionPageViewModel> BuildSectionsPageAsync(CancellationToken cancellationToken, ClassSectionCreateModel? form = null)
    {
        return new ClassSectionPageViewModel
        {
            NewSection = form ?? new ClassSectionCreateModel(),
            Classes = await classesService.GetClassesAsync(cancellationToken),
            Sections = await academicSetup.GetSectionsAsync(cancellationToken)
        };
    }

    private async Task<ClassSubjectSetupViewModel> BuildClassSubjectsPageAsync(int? academicYearId, int? classId,
        CancellationToken cancellationToken, ClassSubjectSetupViewModel? form = null)
    {
        var model = form ?? new ClassSubjectSetupViewModel
        {
            AcademicYearId = academicYearId ?? 0,
            ClassId = classId ?? 0
        };

        model.AcademicYears = await academicSetup.GetAcademicYearsAsync(cancellationToken);
        model.Classes = await classesService.GetClassesAsync(cancellationToken);
        model.Subjects = await subjectService.GetSubjectsAsync(cancellationToken);
        model.ExistingMappings = await academicSetup.GetClassSubjectsAsync(
            model.AcademicYearId > 0 ? model.AcademicYearId : null,
            model.ClassId > 0 ? model.ClassId : null,
            cancellationToken);

        if (form is null && model.AcademicYearId > 0 && model.ClassId > 0)
        {
            model.SelectedSubjectIds = model.ExistingMappings.Select(item => item.SubjectId).ToList();
        }

        return model;
    }
}
