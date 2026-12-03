namespace SchoolManagement.Models;

/// <summary>
/// Strongly-typed user-defined model representing the currently signed-in user's claims and identity.
/// </summary>
public sealed class CurrentUserModel
{
    public string Id { get; init; } = string.Empty;
    public int Slno { get; init; }
    public string Email { get; init; } = string.Empty;
    public string FullName { get; init; } = string.Empty;
    public int? DesignationId { get; init; }
    public string Role { get; init; } = string.Empty;
    public IReadOnlyList<string> Roles { get; init; } = Array.Empty<string>();
    public bool IsAuthenticated { get; init; }

    public bool IsInRole(string roleName) =>
        Roles.Contains(roleName, StringComparer.OrdinalIgnoreCase);
}
