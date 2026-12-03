using System.Security.Claims;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.Options;
using SchoolManagement.Models;

namespace SchoolManagement.Services;

/// <summary>
/// Custom claims principal factory that enriches identity claims with user-defined application claims (slno, FullName, DesignationId).
/// </summary>
public class AppUserClaimsPrincipalFactory : UserClaimsPrincipalFactory<ApplicationUser, ApplicationRole>
{
    public AppUserClaimsPrincipalFactory(
        UserManager<ApplicationUser> userManager,
        RoleManager<ApplicationRole> roleManager,
        IOptions<IdentityOptions> optionsAccessor)
        : base(userManager, roleManager, optionsAccessor)
    {
    }

    protected override async Task<ClaimsIdentity> GenerateClaimsAsync(ApplicationUser user)
    {
        var identity = await base.GenerateClaimsAsync(user);

        if (user.slno > 0)
        {
            identity.AddClaim(new Claim(AppClaimTypes.Slno, user.slno.ToString()));
        }

        if (!string.IsNullOrWhiteSpace(user.FullName))
        {
            identity.AddClaim(new Claim(AppClaimTypes.FullName, user.FullName));
        }

        if (user.DesignationId.HasValue)
        {
            identity.AddClaim(new Claim(AppClaimTypes.DesignationId, user.DesignationId.Value.ToString()));
        }

        return identity;
    }
}
