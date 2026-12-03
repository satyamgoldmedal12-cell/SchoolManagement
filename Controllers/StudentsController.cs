using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SchoolManagement.Authorization;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Models;
using SchoolManagement.Services;

namespace SchoolManagement.Controllers;

[Authorize]
public class StudentsController : BaseController
{
    private readonly IStudentService _studentService;
    private readonly IClassesService _classesService;

    public StudentsController(
        IStudentService studentService,
        IClassesService classesService)
    {
        _studentService = studentService;
        _classesService = classesService;
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.ReadPolicy)]
    public async Task<IActionResult> Index(
        [FromServices] PageAccessService pageAccess,
        string? search,
        int? classId,
        int? sectionId,
        byte? status,
        int page = 1,
        CancellationToken cancellationToken = default)
    {
        ViewData["CanAdd"] = await pageAccess.CanAccessAsync(User, ControllerContext.ActionDescriptor.ControllerName,
            requireAdd: true, cancellationToken);

        var students = await _studentService.GetStudentsAsync(search, classId, sectionId, status, page, 20, cancellationToken);
        var classes = await _classesService.GetClassesAsync(cancellationToken);

        ViewBag.Classes = classes;
        ViewBag.Search = search;
        ViewBag.SelectedClassId = classId;
        ViewBag.SelectedStatus = status;

        return View(students);
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.ReadPolicy)]
    public async Task<IActionResult> Details(int id, CancellationToken cancellationToken)
    {
        var model = await _studentService.GetStudentDetailsAsync(id, cancellationToken);
        if (model is null)
        {
            TempData["Warning"] = "Student not found.";
            return RedirectToAction(nameof(Index));
        }

        return View(model);
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.ReadPolicy)]
    public async Task<IActionResult> IdCards(int? classId, CancellationToken cancellationToken)
    {
        ViewBag.Classes = await _classesService.GetClassesAsync(cancellationToken);
        ViewBag.SelectedClassId = classId;

        var students = await _studentService.GetStudentsAsync(
            classId: classId,
            status: 1,
            pageNumber: 1,
            pageSize: 100,
            cancellationToken: cancellationToken);

        return View(students);
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.ReadPolicy)]
    public async Task<IActionResult> Promotion(int? fromClassId, CancellationToken cancellationToken)
    {
        return View(await BuildPromotionModelAsync(fromClassId, cancellationToken));
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.AddPolicy)]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Promotion(StudentBatchPromotionViewModel model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid)
        {
            return View(await BuildPromotionModelAsync(model.FromClassId, cancellationToken, model));
        }

        var actorSerial = await GetCurrentUserSlnoAsync(cancellationToken);
        var result = await _studentService.MoveStudentsAsync(model, actorSerial, cancellationToken);
        if (!result.Succeeded)
        {
            AddModelErrors(result);
            return View(await BuildPromotionModelAsync(model.FromClassId, cancellationToken, model));
        }

        var action = model.IsTransfer ? "transferred" : "promoted";
        ShowResultMessage(result, $"{result.Id ?? model.SelectedStudentSlnos.Count.ToString()} student(s) {action} successfully.");
        return RedirectToAction(nameof(Promotion), new { fromClassId = model.FromClassId });
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.AddPolicy)]
    public async Task<IActionResult> Create(CancellationToken cancellationToken)
    {
        var classes = await _classesService.GetClassesAsync(cancellationToken);
        ViewBag.Classes = classes;

        var model = new StudentCreateViewModel
        {
            AdmissionNo = $"ADM-{IndianTime.Now:yyyyMMdd}-{Random.Shared.Next(100, 999)}",
            AdmissionDate = IndianTime.Today,
            DateOfBirth = IndianTime.Today.AddYears(-6)
        };

        return View(model);
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.AddPolicy)]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Create(StudentCreateViewModel model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid)
        {
            ViewBag.Classes = await _classesService.GetClassesAsync(cancellationToken);
            return View(model);
        }

        int actorSerial = await GetCurrentUserSlnoAsync(cancellationToken);

        var result = await _studentService.RegisterStudentAsync(model, actorSerial, cancellationToken);

        if (!result.Succeeded)
        {
            AddModelErrors(result);
            ViewBag.Classes = await _classesService.GetClassesAsync(cancellationToken);
            return View(model);
        }

        ShowResultMessage(result, "Student admission completed successfully.");
        return RedirectToAction(nameof(Index));
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.ReadPolicy)]
    public async Task<IActionResult> Edit(int id, CancellationToken cancellationToken)
    {
        var details = await _studentService.GetStudentDetailsAsync(id, cancellationToken);
        if (details is null)
        {
            TempData["Warning"] = "Student not found.";
            return RedirectToAction(nameof(Index));
        }

        var student = details.Student;
        var editModel = new StudentEditViewModel
        {
            Slno = student.Slno,
            AdmissionNo = student.AdmissionNo,
            AdmissionDate = student.AdmissionDate,
            FirstName = student.FirstName,
            MiddleName = student.MiddleName,
            LastName = student.LastName,
            DateOfBirth = student.DateOfBirth,
            Gender = student.Gender,
            BloodGroup = student.BloodGroup,
            Email = student.Email,
            MobileNumber = student.MobileNumber,
            EmergencyContact = student.EmergencyContact,
            AddressLine1 = student.AddressLine1,
            AddressLine2 = student.AddressLine2,
            City = student.City,
            State = student.State,
            PostalCode = student.PostalCode,
            CurrentClassId = student.CurrentClassId,
            CurrentSectionId = student.CurrentSectionId,
            RollNo = student.RollNo,
            Status = student.Status,
            PhotoPath = student.PhotoPath,
            RowVersion = student.RowVersion
        };

        ViewBag.Classes = await _classesService.GetClassesAsync(cancellationToken);
        return View(editModel);
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.ReadPolicy)]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Edit(int id, StudentEditViewModel model, CancellationToken cancellationToken)
    {
        if (id != model.Slno)
        {
            return BadRequest();
        }

        if (!ModelState.IsValid)
        {
            ViewBag.Classes = await _classesService.GetClassesAsync(cancellationToken);
            return View(model);
        }

        int actorSerial = await GetCurrentUserSlnoAsync(cancellationToken);

        var result = await _studentService.UpdateStudentAsync(model, actorSerial, cancellationToken);

        if (!result.Succeeded)
        {
            AddModelErrors(result);
            ViewBag.Classes = await _classesService.GetClassesAsync(cancellationToken);
            return View(model);
        }

        ShowResultMessage(result, "Student record updated successfully.");
        return RedirectToAction(nameof(Details), new { id = model.Slno });
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.ReadPolicy)]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Delete(int id, CancellationToken cancellationToken)
    {
        int actorSerial = await GetCurrentUserSlnoAsync(cancellationToken);

        var result = await _studentService.RemoveStudentAsync(id, actorSerial, cancellationToken);
        ShowResultMessage(result, "Student record deleted.");

        return RedirectToAction(nameof(Index));
    }

    private async Task<StudentBatchPromotionViewModel> BuildPromotionModelAsync(
        int? fromClassId,
        CancellationToken cancellationToken,
        StudentBatchPromotionViewModel? source = null)
    {
        var model = source ?? new StudentBatchPromotionViewModel { FromClassId = fromClassId ?? 0 };
        model.Classes = await _classesService.GetClassesAsync(cancellationToken);

        if (model.FromClassId > 0)
        {
            model.Students = await _studentService.GetStudentsAsync(
                classId: model.FromClassId,
                status: 1,
                pageNumber: 1,
                pageSize: 100,
                cancellationToken: cancellationToken);
        }

        return model;
    }
}
