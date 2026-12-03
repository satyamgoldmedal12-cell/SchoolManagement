using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.ServiceInterfaces;

public interface INotificationService
{
    string LoginUrl { get; }
    Task<bool> SendEmailAsync(string email, string name, string subject, string textBody, string htmlBody);
    Task<bool> SendTemporaryPasswordAsync(UserAccess user, string password, DateTime expiresAt);
    Task<bool> SendResetLinkAsync(UserAccess user);
}
