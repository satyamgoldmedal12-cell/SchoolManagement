using System.Security.Claims;
using SchoolManagement.Models;

namespace SchoolManagement.Extensions;

/// <summary>
/// Extension methods for mapping ClaimsPrincipal to strongly-typed models.
/// </summary>
public static class ClaimsPrincipalExtensions
{
    /// <summary>
    /// Maps the claims principal to a strongly-typed <see cref="CurrentUserModel"/>.
    /// </summary>
    public static CurrentUserModel ToCurrentUser(this ClaimsPrincipal? principal)
    {
        if (principal?.Identity?.IsAuthenticated != true)
        {
            return new CurrentUserModel { IsAuthenticated = false };
        }

        var slnoClaim = principal.FindFirstValue(AppClaimTypes.Slno)
                        ?? principal.FindFirstValue("slno")
                        ?? principal.FindFirstValue("UserSlno");
        _ = int.TryParse(slnoClaim, out int slno);

        var designationClaim = principal.FindFirstValue(AppClaimTypes.DesignationId);
        int? designationId = int.TryParse(designationClaim, out int desig) ? desig : null;

        var roles = principal.FindAll(ClaimTypes.Role)
            .Select(c => c.Value)
            .Distinct(StringComparer.OrdinalIgnoreCase)
            .ToList();

        var primaryRole = roles.FirstOrDefault() ?? string.Empty;

        return new CurrentUserModel
        {
            IsAuthenticated = true,
            Id = principal.FindFirstValue(ClaimTypes.NameIdentifier) ?? string.Empty,
            Slno = slno,
            Email = principal.FindFirstValue(ClaimTypes.Email) ?? principal.FindFirstValue(ClaimTypes.Name) ?? string.Empty,
            FullName = principal.FindFirstValue(AppClaimTypes.FullName) ?? principal.FindFirstValue(ClaimTypes.GivenName) ?? string.Empty,
            DesignationId = designationId,
            Role = primaryRole,
            Roles = roles
        };
    }
}
