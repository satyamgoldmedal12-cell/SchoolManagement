using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using SchoolManagement.Authorization;
using SchoolManagement.Interfaces.ServiceInterfaces;

namespace SchoolManagement.Controllers;

[Authorize]
public sealed class AdminSetupController(IAdminSetupService adminSetup) : Controller
{
    [HttpGet]
    [Authorize(Policy = PageAccessRequirement.ReadPolicy)]
    public async Task<IActionResult> Index(CancellationToken cancellationToken)
    {
        return View(await adminSetup.GetDashboardAsync(cancellationToken));
    }
}
