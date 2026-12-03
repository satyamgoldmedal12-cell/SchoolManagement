using Microsoft.Extensions.DependencyInjection;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Services;

namespace SchoolManagement.Application;

public static class DependencyInjection
{
    public static IServiceCollection AddApplicationServices(this IServiceCollection services)
    {
        services.AddScoped<IUserService, UserService>();
        services.AddScoped<IAccountService, AccountService>();
        services.AddScoped<ICatalogService, CatalogService>();
        services.AddScoped<ISubjectService, SubjectService>();
        services.AddScoped<IClassesService, ClassesService>();
        services.AddScoped<IAcademicSetupService, AcademicSetupService>();
        services.AddScoped<IAdminSetupService, AdminSetupService>();
        services.AddScoped<IDailyOperationsService, DailyOperationsService>();
        services.AddScoped<IFinanceService, FinanceService>();
        services.AddScoped<IReportCommunicationService, ReportCommunicationService>();
        services.AddScoped<IPageService, PageService>();
        services.AddScoped<IStudentService, StudentService>();
        services.AddScoped<PageInRoleService>();
        services.AddScoped<PageAccessService>();
        services.AddScoped<ILoginHistoryService, LoginHistoryService>();
        services.AddScoped<ILoginMetadataService, LoginMetadataService>();
        services.AddSingleton<ILoginAreaService, LoginAreaService>();
        services.AddHostedService<LoginHistoryCleanupService>();
        services.AddScoped<INotificationService, NotificationService>();
        services.AddSingleton<ITemporaryPasswordGenerator, TemporaryPasswordGenerator>();
        services.AddScoped<PasswordLinkService>();
        services.AddScoped<AdministrationBootstrapper>();

        return services;
    }
}
