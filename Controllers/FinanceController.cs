using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SchoolManagement.Authorization;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Models;
using SchoolManagement.Services;

namespace SchoolManagement.Controllers;

[Authorize]
public sealed class FinanceController(
    IFinanceService finance,
    IAcademicSetupService academicSetup,
    IClassesService classesService,
    IStudentService studentService) : BaseController
{
    [HttpGet]
    public IActionResult Index() => RedirectToAction(nameof(FeeStructure));

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.FeeStructureReadPolicy)]
    public async Task<IActionResult> FeeStructure([FromServices] PageAccessService pageAccess, CancellationToken cancellationToken)
    {
        ViewData["CanAdd"] = await pageAccess.CanAccessPathAsync(User, "/Finance/FeeStructure", true, cancellationToken);
        return View(await BuildStructurePageAsync(cancellationToken));
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.FeeStructureAddPolicy)]
    public async Task<IActionResult> FeeStructure(FeeStructurePageViewModel model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid)
        {
            ViewData["CanAdd"] = true;
            return View(await BuildStructurePageAsync(cancellationToken, model.NewFee));
        }
        var result = await finance.CreateFeeStructureAsync(model.NewFee, await GetCurrentUserSlnoAsync(cancellationToken), cancellationToken);
        if (!result.Succeeded)
        {
            ViewData["CanAdd"] = true;
            AddModelErrors(result);
            return View(await BuildStructurePageAsync(cancellationToken, model.NewFee));
        }
        ShowResultMessage(result, "Fee structure created.");
        return RedirectToAction(nameof(FeeStructure));
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.FeeCollectionReadPolicy)]
    public async Task<IActionResult> FeeCollection(int? academicYearId, int? studentSlno, [FromServices] PageAccessService pageAccess, CancellationToken cancellationToken)
    {
        ViewData["CanAdd"] = await pageAccess.CanAccessPathAsync(User, "/Finance/FeeCollection", true, cancellationToken);
        return View(await BuildCollectionPageAsync(academicYearId, studentSlno, cancellationToken));
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.FeeCollectionAddPolicy)]
    public async Task<IActionResult> FeeCollection(FeeCollectionViewModel model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid)
        {
            ViewData["CanAdd"] = true;
            return View(await BuildCollectionPageAsync(model.AcademicYearId, model.StudentSlno, cancellationToken, model));
        }
        var result = await finance.CollectFeeAsync(model, await GetCurrentUserSlnoAsync(cancellationToken), cancellationToken);
        if (!result.Succeeded)
        {
            ViewData["CanAdd"] = true;
            AddModelErrors(result);
            return View(await BuildCollectionPageAsync(model.AcademicYearId, model.StudentSlno, cancellationToken, model));
        }
        ShowResultMessage(result, $"Fee collected successfully. Receipt: {result.Id}");
        return RedirectToAction(nameof(Receipts));
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.FeeDueReportReadPolicy)]
    public async Task<IActionResult> DueReport(int? academicYearId, CancellationToken cancellationToken)
    {
        ViewBag.AcademicYears = await academicSetup.GetAcademicYearsAsync(cancellationToken);
        ViewBag.SelectedAcademicYearId = academicYearId;
        return View(await finance.GetDueReportAsync(academicYearId, cancellationToken));
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.FeeReceiptsReadPolicy)]
    public async Task<IActionResult> Receipts(CancellationToken cancellationToken) => View(await finance.GetReceiptsAsync(cancellationToken));

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.FeeReceiptsReadPolicy)]
    public async Task<IActionResult> Receipt(int id, CancellationToken cancellationToken)
    {
        var receipt = await finance.GetReceiptAsync(id, cancellationToken);
        return receipt is null ? NotFound() : View(receipt);
    }

    private async Task<FeeStructurePageViewModel> BuildStructurePageAsync(CancellationToken cancellationToken, FeeStructureCreateModel? form = null)
    {
        var model = new FeeStructurePageViewModel { NewFee = form ?? new FeeStructureCreateModel() };
        model.AcademicYears = await academicSetup.GetAcademicYearsAsync(cancellationToken);
        model.Classes = await classesService.GetClassesAsync(cancellationToken);
        model.Structures = await finance.GetFeeStructuresAsync(cancellationToken);
        if (form is null) model.NewFee.AcademicYearId = model.AcademicYears.FirstOrDefault(item => item.IsActive)?.AcademicYearId ?? 0;
        return model;
    }

    private async Task<FeeCollectionViewModel> BuildCollectionPageAsync(int? academicYearId, int? studentSlno, CancellationToken cancellationToken, FeeCollectionViewModel? form = null)
    {
        var model = form ?? new FeeCollectionViewModel { AcademicYearId = academicYearId ?? 0, StudentSlno = studentSlno ?? 0 };
        model.AcademicYears = await academicSetup.GetAcademicYearsAsync(cancellationToken);
        model.Students = await studentService.GetStudentsAsync(status: 1, pageNumber: 1, pageSize: 100, cancellationToken: cancellationToken);
        if (model.AcademicYearId == 0) model.AcademicYearId = model.AcademicYears.FirstOrDefault(item => item.IsActive)?.AcademicYearId ?? 0;
        if (form is null && model.AcademicYearId > 0 && model.StudentSlno > 0)
        {
            var dues = await finance.GetStudentDuesAsync(model.AcademicYearId, model.StudentSlno, cancellationToken);
            model.StudentName = dues.StudentName;
            model.AdmissionNo = dues.AdmissionNo;
            model.Items = dues.Items.ToList();
        }
        return model;
    }
}
