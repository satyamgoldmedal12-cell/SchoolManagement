using Microsoft.AspNetCore.DataProtection;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using SchoolManagement.Data;
using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Models;
using SchoolManagement.Repositories;
using SchoolManagement.Services;

namespace SchoolManagement.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructureServices(
        this IServiceCollection services,
        IConfiguration configuration,
        string contentRoot)
    {
        var dataPath = Path.Combine(contentRoot, "App_Data");
        Directory.CreateDirectory(dataPath);

        var protection = services.AddDataProtection()
            .SetApplicationName("SchoolManagement")
            .PersistKeysToFileSystem(new DirectoryInfo(Path.Combine(dataPath, "keys")));

        if (OperatingSystem.IsWindows())
        {
            protection.ProtectKeysWithDpapi();
        }

        // External Storage & Adapters
        services.AddSingleton(new ProfilePhotoStore(Path.Combine(dataPath, "profile-photos")));
        services.AddSingleton<IStudentAssetStore>(new StudentAssetStore(Path.Combine(dataPath, "student-assets")));
        services.AddSingleton(TimeProvider.System);

        // Database & Sessions
        services.AddSingleton<SqlConnectionFactory>();
        services.AddScoped<SqlSession>();
        services.AddScoped<ISqlSession>(provider => provider.GetRequiredService<SqlSession>());
        services.AddScoped<DatabaseSetup>();

        // Configuration Settings
        services.Configure<SmtpSettings>(configuration.GetSection("Smtp"));
        services.Configure<ApplicationSettings>(configuration.GetSection("Application"));
        services.Configure<GeocodingSettings>(configuration.GetSection("Geocoding"));

        // HTTP Client & External Integrations
        services.AddHttpClient<IGeoLocationService, GeoLocationService>(client => client.Timeout = TimeSpan.FromSeconds(3))
            .ConfigurePrimaryHttpMessageHandler(() => new HttpClientHandler { AllowAutoRedirect = false })
            .RemoveAllLoggers();

        services.AddScoped<IEmailSender, SmtpEmailSender>();

        // Repositories
        services.AddScoped<ISchoolRepository, SchoolRepository>();
        services.AddScoped<UserRepository>();
        services.AddScoped<IUserRepository>(provider => provider.GetRequiredService<UserRepository>());
        services.AddScoped<IAccountRepository, AccountRepository>();
        services.AddScoped<ILoginHistoryRepository, LoginHistoryRepository>();
        services.AddScoped<ISubjectRepository, SubjectRepository>();
        services.AddScoped<IClassesRepository, ClassesRepository>();
        services.AddScoped<IAcademicSetupRepository, AcademicSetupRepository>();
        services.AddScoped<IAdminSetupRepository, AdminSetupRepository>();
        services.AddScoped<IDailyOperationsRepository, DailyOperationsRepository>();
        services.AddScoped<IFinanceRepository, FinanceRepository>();
        services.AddScoped<IReportCommunicationRepository, ReportCommunicationRepository>();
        services.AddScoped<IPageRepository, PageRepository>();
        services.AddScoped<IStudentRepository, StudentRepository>();
        services.AddScoped<PageInRoleRepository>();
        services.AddScoped<IPageInRoleRepository>(provider => provider.GetRequiredService<PageInRoleRepository>());

        return services;
    }
}
