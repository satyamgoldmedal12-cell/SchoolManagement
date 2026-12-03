using System.Security.Claims;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Identity;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using SchoolManagement.Application;
using SchoolManagement.Infrastructure;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Models;
using SchoolManagement.Repositories;
using SchoolManagement.Services;

namespace SchoolManagement.Configuration;

public static class ServiceRegistration
{
    public static IServiceCollection AddSchoolManagement(
        this IServiceCollection services,
        IConfiguration configuration,
        string contentRoot,
        bool development)
    {
        // 1. Layer Dependencies
        services.AddApplicationServices();
        services.AddInfrastructureServices(configuration, contentRoot);

        // 2. Identity (Configured with custom Dapper Stores)
        services.AddIdentity<ApplicationUser, ApplicationRole>(options =>
        {
            options.User.RequireUniqueEmail = true;
            options.Password.RequiredLength = 8;
            options.Lockout.MaxFailedAccessAttempts = 5;
            options.Lockout.DefaultLockoutTimeSpan = TimeSpan.FromMinutes(15);
        })
        .AddUserStore<DapperUserStore>()
        .AddRoleStore<DapperRoleStore>()
        .AddSignInManager<ActiveUserSignInManager>()
        .AddClaimsPrincipalFactory<AppUserClaimsPrincipalFactory>()
        .AddDefaultTokenProviders();

        // 3. Authentication & Cookies
        services.AddAuthentication().AddCookie(PasswordSetupAuthentication.Scheme, options =>
        {
            options.Cookie.Name = "SchoolManagement.PasswordSetup";
            options.Cookie.HttpOnly = true;
            options.Cookie.SameSite = SameSiteMode.Strict;
            options.Cookie.SecurePolicy = development ? CookieSecurePolicy.SameAsRequest : CookieSecurePolicy.Always;
            options.ExpireTimeSpan = TimeSpan.FromMinutes(10);
            options.SlidingExpiration = false;
            options.LoginPath = "/Account/Login";
        });

        services.Configure<DataProtectionTokenProviderOptions>(options => options.TokenLifespan = TimeSpan.FromHours(1));
        services.Configure<SecurityStampValidatorOptions>(options => options.ValidationInterval = TimeSpan.Zero);

        services.ConfigureApplicationCookie(options =>
        {
            options.LoginPath = "/Account/Login";
            options.AccessDeniedPath = "/Account/AccessDenied";
            options.Cookie.Name = "SchoolManagement.Auth";
            options.Cookie.HttpOnly = true;
            options.Cookie.SameSite = SameSiteMode.Lax;
            options.Cookie.SecurePolicy = development ? CookieSecurePolicy.SameAsRequest : CookieSecurePolicy.Always;
            options.ExpireTimeSpan = TimeSpan.FromMinutes(30);
            options.SlidingExpiration = true;
            options.Events.OnValidatePrincipal = async context =>
            {
                var history = context.HttpContext.RequestServices.GetRequiredService<ILoginHistoryService>();
                var sessionId = context.Principal?.FindFirstValue(LoginHistoryConstants.SessionClaim);
                var userId = context.Principal?.FindFirstValue(ClaimTypes.NameIdentifier);

                await SecurityStampValidator.ValidatePrincipalAsync(context);
                if (context.Principal?.Identity?.IsAuthenticated != true)
                {
                    await history.EndSessionAsync(sessionId, userId, LoginHistoryConstants.Revoked);
                    return;
                }

                var users = context.HttpContext.RequestServices.GetRequiredService<UserManager<ApplicationUser>>();
                var signIn = context.HttpContext.RequestServices.GetRequiredService<SignInManager<ApplicationUser>>();
                var user = await users.GetUserAsync(context.Principal);
                if (user is null || user.MustChangePassword || !await signIn.CanSignInAsync(user))
                {
                    await history.EndSessionAsync(sessionId, userId, LoginHistoryConstants.Revoked);
                    context.RejectPrincipal();
                    await signIn.SignOutAsync();
                    return;
                }

                await history.ValidateSessionAsync(context, sessionId);
            };
        });

        return services;
    }
}
