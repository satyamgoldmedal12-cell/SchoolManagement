using System.ComponentModel.DataAnnotations;
using System.Threading.RateLimiting;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.RateLimiting;
using SchoolManagement.Authorization;
using SchoolManagement.Configuration;
using SchoolManagement.Data;
using SchoolManagement.Services;

var builder = WebApplication.CreateBuilder(args);

// 1. Register MVC, application services and access policies.
builder.Services.AddControllersWithViews(options =>
{
    options.Filters.Add(new AutoValidateAntiforgeryTokenAttribute());
});

builder.Services.AddSchoolManagement(
    builder.Configuration,
    builder.Environment.ContentRootPath,
    builder.Environment.IsDevelopment());

builder.Services.AddScoped<IAuthorizationHandler, PageAccessHandler>();
builder.Services.AddAuthorization(options =>
{
    options.FallbackPolicy = new AuthorizationPolicyBuilder()
        .RequireAuthenticatedUser()
        .Build();

    options.AddPolicy(PageAccessRequirement.ReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false)));
    options.AddPolicy(PageAccessRequirement.AddPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: true)));
    options.AddPolicy(PageAccessRequirement.StudentDirectoryReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/Students")));
    options.AddPolicy(PageAccessRequirement.StudentAdmissionAddPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: true, Path: "/Students/Create")));
    options.AddPolicy(PageAccessRequirement.StudentPromotionAddPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: true, Path: "/Students/Promotion")));
    options.AddPolicy(PageAccessRequirement.StudentIdCardsReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/Students/IdCards")));
    options.AddPolicy(PageAccessRequirement.DailyAttendanceReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/DailyOperations/Attendance")));
    options.AddPolicy(PageAccessRequirement.DailyAttendanceAddPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: true, Path: "/DailyOperations/Attendance")));
    options.AddPolicy(PageAccessRequirement.DailyHomeworkReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/DailyOperations/Homework")));
    options.AddPolicy(PageAccessRequirement.DailyHomeworkAddPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: true, Path: "/DailyOperations/Homework")));
    options.AddPolicy(PageAccessRequirement.DailyTimetableReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/DailyOperations/Timetable")));
    options.AddPolicy(PageAccessRequirement.DailyTimetableAddPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: true, Path: "/DailyOperations/Timetable")));
    options.AddPolicy(PageAccessRequirement.DailyExamsReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/DailyOperations/Exams")));
    options.AddPolicy(PageAccessRequirement.DailyExamsAddPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: true, Path: "/DailyOperations/Exams")));
    options.AddPolicy(PageAccessRequirement.DailyMarksReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/DailyOperations/Marks")));
    options.AddPolicy(PageAccessRequirement.DailyMarksAddPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: true, Path: "/DailyOperations/Marks")));
    options.AddPolicy(PageAccessRequirement.AcademicYearsReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/AcademicSetup/AcademicYears")));
    options.AddPolicy(PageAccessRequirement.AcademicYearsAddPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: true, Path: "/AcademicSetup/AcademicYears")));
    options.AddPolicy(PageAccessRequirement.ClassSectionsReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/AcademicSetup/Sections")));
    options.AddPolicy(PageAccessRequirement.ClassSectionsAddPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: true, Path: "/AcademicSetup/Sections")));
    options.AddPolicy(PageAccessRequirement.ClassSubjectsReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/AcademicSetup/ClassSubjects")));
    options.AddPolicy(PageAccessRequirement.ClassSubjectsAddPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: true, Path: "/AcademicSetup/ClassSubjects")));
    options.AddPolicy(PageAccessRequirement.FeeStructureReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/Finance/FeeStructure")));
    options.AddPolicy(PageAccessRequirement.FeeStructureAddPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: true, Path: "/Finance/FeeStructure")));
    options.AddPolicy(PageAccessRequirement.FeeCollectionReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/Finance/FeeCollection")));
    options.AddPolicy(PageAccessRequirement.FeeCollectionAddPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: true, Path: "/Finance/FeeCollection")));
    options.AddPolicy(PageAccessRequirement.FeeDueReportReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/Finance/DueReport")));
    options.AddPolicy(PageAccessRequirement.FeeReceiptsReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/Finance/Receipts")));
    options.AddPolicy(PageAccessRequirement.ReportCardReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/Reports/ReportCard")));
    options.AddPolicy(PageAccessRequirement.StudentParentReportsReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/Reports/StudentParentReports")));
    options.AddPolicy(PageAccessRequirement.NotificationsReadPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: false, Path: "/Reports/Notifications")));
    options.AddPolicy(PageAccessRequirement.NotificationsAddPolicy, policy => policy.RequireAuthenticatedUser()
        .AddRequirements(new PageAccessRequirement(RequireAdd: true, Path: "/Reports/Notifications")));

    options.AddPolicy("PasswordSetup", policy =>
    {
        policy.AddAuthenticationSchemes(PasswordSetupAuthentication.Scheme);
        policy.RequireAuthenticatedUser();
    });
});

builder.Services.AddRateLimiter(options =>
{
    options.RejectionStatusCode = StatusCodes.Status429TooManyRequests;

    options.AddPolicy("password-help", context =>
    {
        var ipAddress = context.Connection.RemoteIpAddress?.ToString() ?? "unknown";

        return RateLimitPartition.GetFixedWindowLimiter(ipAddress, _ => new FixedWindowRateLimiterOptions
        {
            PermitLimit = 10,
            Window = TimeSpan.FromMinutes(15),
            QueueLimit = 0
        });
    });
});

var app = builder.Build();

// 2. Handle database commands and exit without starting the website.
bool printSchema = args.Contains("--print-schema");
bool initializeDatabase = args.Contains("--initialize-database");

if (printSchema || initializeDatabase)
{
    using var scope = app.Services.CreateScope();
    var database = scope.ServiceProvider.GetRequiredService<DatabaseSetup>();

    if (printSchema)
    {
        var schema = database.ReadSchema();
        Console.WriteLine(schema);
    }
    else
    {
        bool databaseCreated = await database.InitializeAsync();
        if (databaseCreated)
        {
            Console.WriteLine("SchoolManagement database initialized.");
        }
        else
        {
            Console.WriteLine("Database already has tables. Apply the SQL scripts in Database/ to upgrade it.");
        }
    }

    return;
}

// 3. Handle administrator creation or invitation commands.
int bootstrapIndex = Array.IndexOf(args, "--bootstrap-admin");
int resendIndex = Array.IndexOf(args, "--resend-invitation");

if (bootstrapIndex >= 0 || resendIndex >= 0)
{
    bool createAdministrator = bootstrapIndex >= 0;

    int commandIndex;
    if (createAdministrator)
    {
        commandIndex = bootstrapIndex;
    }
    else
    {
        commandIndex = resendIndex;
    }

    if (args.Length <= commandIndex + 1)
    {
        throw new ArgumentException("Provide an email address after the administration command.");
    }

    var email = args[commandIndex + 1];
    var emailValidator = new EmailAddressAttribute();
    if (!emailValidator.IsValid(email))
    {
        throw new ArgumentException("Provide an email address after the administration command.");
    }

    using var scope = app.Services.CreateScope();
    var bootstrapper = scope.ServiceProvider.GetRequiredService<AdministrationBootstrapper>();
    await bootstrapper.RunAsync(email, createAdministrator);

    return;
}

// 4. Configure the HTTP request pipeline. The order of these calls matters.
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.Use(async (context, next) =>
{
    context.Response.Headers["Referrer-Policy"] = "no-referrer";
    context.Response.Headers["X-Content-Type-Options"] = "nosniff";
    await next();
});

app.UseHttpsRedirection();
app.UseRouting();
app.UseAuthentication();
app.UseAuthorization();
app.UseRateLimiter();

// 5. Map the routes and start the website.
app.MapStaticAssets().AllowAnonymous();
app.MapControllers();
app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Home}/{action=Index}/{id?}")
    .WithStaticAssets();

app.Run();

// Allows the integration tests to start the application.
public partial class Program
{
}
