using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Identity;
using Microsoft.AspNetCore.Mvc;
using SchoolManagement.Models;
using SchoolManagement.Services;

namespace SchoolManagement.Controllers;

[Authorize]
[ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
public sealed class ProfileController(
    UserManager<ApplicationUser> users, ProfilePhotoStore photos, ILogger<ProfileController> logger) : Controller
{
    [HttpGet]
    public async Task<IActionResult> Index()
    {
        var user = await users.GetUserAsync(User);
        if (user is not { IsActive: true, DeletedAt: null, MustChangePassword: false })
        {
            return Forbid();
        }

        return View(new ProfileEditViewModel
        {
            FullName = user.FullName,
            PhoneNumber = user.PhoneNumber,
            Email = user.Email,
            Version = Convert.ToBase64String(user.RowVersion)
        });
    }

    [HttpPost]
    public async Task<IActionResult> Index(ProfileEditViewModel model)
    {
        var user = await users.GetUserAsync(User);
        if (user is not { IsActive: true, DeletedAt: null, MustChangePassword: false })
        {
            return Forbid();
        }

        model.Email = user.Email;
        if (!string.Equals(model.Version, Convert.ToBase64String(user.RowVersion), StringComparison.Ordinal))
        {
            return ProfileConflict(model);
        }

        if (!ModelState.IsValid)
        {
            return View(model);
        }

        var fullName = model.FullName.Trim();
        var phoneNumber = string.IsNullOrWhiteSpace(model.PhoneNumber) ? null : model.PhoneNumber.Trim();
        var phoneChanged = phoneNumber != user.PhoneNumber;
        if (phoneChanged && user.TwoFactorEnabled && user.PhoneNumberConfirmed)
        {
            ModelState.AddModelError(nameof(model.PhoneNumber),
                "Contact your administrator to change the phone number used for two-factor authentication.");
            return View(model);
        }

        if (fullName == user.FullName && !phoneChanged)
        {
            TempData["Success"] = "Your profile is up to date.";
            return RedirectToAction(nameof(Index));
        }

        user.FullName = fullName;
        if (phoneChanged)
        {
            user.PhoneNumber = phoneNumber;
            user.PhoneNumberConfirmed = false;
        }

        user.ModifiedBy = user.Id;
        user.ModifiedAt = IndianTime.Now;
        var result = await users.UpdateAsync(user);
        if (!result.Succeeded)
        {
            if (result.Errors.Any(error => error.Code == nameof(IdentityErrorDescriber.ConcurrencyFailure)))
            {
                return ProfileConflict(model);
            }

            ModelState.AddModelError(string.Empty, "Your profile could not be saved. Check your details and try again.");
            return View(model);
        }

        TempData["Success"] = "Your profile was updated.";
        return RedirectToAction(nameof(Index));
    }

    [HttpGet]
    public IActionResult Photo()
    {
        var userId = users.GetUserId(User);
        var photo = userId is null ? null : photos.OpenPhoto(userId);
        return photo is null ? NotFound() : File(photo, "image/png");
    }

    [HttpPost]
    [RequestSizeLimit(ProfilePhotoStore.MaxUploadBytes + 64 * 1024)]
    public async Task<IActionResult> UploadPhoto(IFormFile? photo, CancellationToken cancellationToken)
    {
        var user = await users.GetUserAsync(User);
        if (user is not { IsActive: true, DeletedAt: null, MustChangePassword: false })
        {
            return Forbid();
        }

        try
        {
            var error = await photos.SaveAsync(user.Id, photo, cancellationToken);
            if (error is null)
            {
                TempData["Success"] = "Your profile photo was updated.";
            }
            else
            {
                TempData["Warning"] = error;
            }
        }
        catch (Exception exception) when (exception is IOException or UnauthorizedAccessException)
        {
            logger.LogWarning(exception, "Could not save the profile photo.");
            TempData["Warning"] = "Your photo could not be saved. Please try again.";
        }

        return RedirectToAction(nameof(Index));
    }

    private IActionResult ProfileConflict(ProfileEditViewModel model)
    {
        Response.StatusCode = StatusCodes.Status409Conflict;
        ModelState.AddModelError(string.Empty, "This profile changed after you opened it. Reload the page before saving.");
        return View(model);
    }
}
