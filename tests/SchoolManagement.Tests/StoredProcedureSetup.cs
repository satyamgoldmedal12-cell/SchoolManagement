namespace SchoolManagement.Tests;

internal static class StoredProcedureSetup
{
    public static async Task ApplyAsync(TestDatabase database)
    {
        foreach (var file in new[]
        {
            "20261103_LoginArea.sql",
            "20261103_LoginGeoLocation.sql",
            "20261103_StoredProcedures.sql",
            "20261103_DapperIdentity.sql",
            "20261111_Subjects.sql",
            "20261113_Pages.sql",
            "20261116_PageInRole.sql",
            "20261116_PageMenu.sql",
            "20261117_StudentInformationSystem.sql",
            "20261118_Classes_Edit.sql"
        })
        {
            var path = Path.Combine(AppContext.BaseDirectory, file);
            if (File.Exists(path))
            {
                await database.ExecuteScriptAsync(await File.ReadAllTextAsync(path));
            }
        }
    }
}
