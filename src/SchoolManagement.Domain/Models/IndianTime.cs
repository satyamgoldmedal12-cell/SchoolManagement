namespace SchoolManagement.Models;

/// <summary>
/// Provides helper properties and methods for India Standard Time (IST, UTC+05:30).
/// </summary>
public static class IndianTime
{
    private static readonly TimeZoneInfo _timeZone = ResolveIndiaTimeZone();

    public static TimeZoneInfo TimeZone => _timeZone;

    /// <summary>
    /// Gets the current date and time in India Standard Time (IST).
    /// </summary>
    public static DateTime Now => TimeZoneInfo.ConvertTimeFromUtc(DateTime.UtcNow, _timeZone);

    /// <summary>
    /// Gets the current date at midnight in India Standard Time (IST).
    /// </summary>
    public static DateTime Today => Now.Date;

    /// <summary>
    /// Converts a UTC DateTime to India Standard Time.
    /// </summary>
    public static DateTime ToIndianTime(this DateTime utcDateTime)
    {
        var utc = utcDateTime.Kind == DateTimeKind.Utc
            ? utcDateTime
            : DateTime.SpecifyKind(utcDateTime, DateTimeKind.Utc);
        return TimeZoneInfo.ConvertTimeFromUtc(utc, _timeZone);
    }

    private static TimeZoneInfo ResolveIndiaTimeZone()
    {
        try
        {
            return TimeZoneInfo.FindSystemTimeZoneById("India Standard Time");
        }
        catch (TimeZoneNotFoundException)
        {
            return TimeZoneInfo.FindSystemTimeZoneById("Asia/Kolkata");
        }
    }
}
