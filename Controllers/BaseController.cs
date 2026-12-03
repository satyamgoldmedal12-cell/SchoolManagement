using Dapper;
using Microsoft.AspNetCore.Mvc;
using SchoolManagement.Data;
using SchoolManagement.Extensions;
using SchoolManagement.Models;

namespace SchoolManagement.Controllers;

public abstract class BaseController : Controller
{
    private CurrentUserModel? _currentUser;

    /// <summary>
    /// Gets the strongly-typed model of the currently signed-in user.
    /// </summary>
    protected CurrentUserModel CurrentUser => _currentUser ??= User.ToCurrentUser();

    /// <summary>
    /// Gets the user's string ID (GUID).
    /// </summary>
    protected string CurrentUserId => CurrentUser.Id;

    /// <summary>
    /// Gets the user's integer serial number (slno) from claims.
    /// </summary>
    protected int CurrentUserSlno => CurrentUser.Slno;

    /// <summary>
    /// Returns the user's integer serial number (slno). If missing from claims, queries dbo.tblUsers.
    /// </summary>
    protected async Task<int> GetCurrentUserSlnoAsync(CancellationToken cancellationToken = default)
    {
        if (CurrentUser.Slno > 0)
        {
            return CurrentUser.Slno;
        }

        if (!CurrentUser.IsAuthenticated || string.IsNullOrWhiteSpace(CurrentUser.Id))
        {
            return 0;
        }

        var connectionFactory = HttpContext.RequestServices.GetService<SqlConnectionFactory>();

        if (connectionFactory is null)
        {
            return 0;
        }

        await using var connection = connectionFactory.CreateConnection();
        const string sql = "SELECT slno FROM dbo.tblUsers WHERE Id = @Id;";
        var slno = await connection.ExecuteScalarAsync<int?>(
            new CommandDefinition(sql, new { Id = CurrentUser.Id }, cancellationToken: cancellationToken));

        return slno ?? 0;
    }

    /// <summary>
    /// Adds validation errors from an OperationResult to ModelState.
    /// </summary>
    protected void AddModelErrors(OperationResult result)
    {
        foreach (var error in result.Errors)
        {
            ModelState.AddModelError(string.Empty, error);
        }
    }

    /// <summary>
    /// Sets success or warning message in TempData based on the OperationResult.
    /// </summary>
    protected void ShowResultMessage(OperationResult result, string successMessage)
    {
        if (!result.Succeeded)
        {
            TempData["Warning"] = string.Join(" ", result.Errors);
            return;
        }

        if (!string.IsNullOrWhiteSpace(result.Warning))
        {
            TempData["Warning"] = result.Warning;
            return;
        }

        TempData["Success"] = successMessage;
    }
}
