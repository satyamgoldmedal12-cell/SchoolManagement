namespace SchoolManagement.Interfaces.ServiceInterfaces;

public interface IEmailSender
{
    Task SendAsync(string email, string name, string subject, string textBody, string htmlBody);
    Task SendPasswordLinkAsync(string email, string name, string url, bool invitation);
    Task SendTemporaryCredentialsAsync(string email, string name, string password, string loginUrl, DateTime expiresAt);
}
