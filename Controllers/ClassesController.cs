using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SchoolManagement.Authorization;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Services;
using SchoolManagement.Models;

namespace SchoolManagement.Controllers;

[Authorize]
public sealed class ClassesController(IClassesService classesService) : BaseController
{
    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.ReadPolicy)]
    public async Task<IActionResult> Index([FromServices] PageAccessService pageAccess, CancellationToken cancellationToken)
    {
        ViewData["CanAdd"] = await pageAccess.CanAccessAsync(User, ControllerContext.ActionDescriptor.ControllerName,
            requireAdd: true, cancellationToken);
        var classes = await classesService.GetClassesAsync(cancellationToken);
        return View(classes);
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.AddPolicy)]
    public IActionResult Create()
    {
        return View(new Classes());
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.AddPolicy)]
    public async Task<IActionResult> Create(Classes model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid)
        {
            return View(model);
        }

        var result = await classesService.CreateClassAsync(model, await GetCurrentUserSlnoAsync(cancellationToken), cancellationToken);

        if (!result.Succeeded)
        {
            AddModelErrors(result);
            return View(model);
        }

        ShowResultMessage(result, "Class created.");
        return RedirectToAction(nameof(Index));
    }

    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.AddPolicy)]
    public async Task<IActionResult> Edit(int id, CancellationToken cancellationToken)
    {
        var model = await classesService.GetClassByIdAsync(id, cancellationToken);
        if (model is null)
        {
            TempData["Warning"] = "Class not found.";
            return RedirectToAction(nameof(Index));
        }

        return View(model);
    }

    [HttpPost]
    [Authorize(Policy = PageAccessRequirement.AddPolicy)]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Edit(Classes model, CancellationToken cancellationToken)
    {
        if (!ModelState.IsValid)
        {
            return View(model);
        }

        var result = await classesService.UpdateClassAsync(model, await GetCurrentUserSlnoAsync(cancellationToken), cancellationToken);
        if (!result.Succeeded)
        {
            AddModelErrors(result);
            return View(model);
        }

        ShowResultMessage(result, "Class updated successfully.");
        return RedirectToAction(nameof(Index));
    }
}
