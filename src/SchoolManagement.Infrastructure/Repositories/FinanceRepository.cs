using System.Data;
using System.Text.Json;
using Dapper;
using Microsoft.Data.SqlClient;
using SchoolManagement.Data;
using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Models;

namespace SchoolManagement.Repositories;

public sealed class FinanceRepository(SqlConnectionFactory connections) : IFinanceRepository
{
    private static readonly JsonSerializerOptions JsonOptions = new(JsonSerializerDefaults.Web);

    public async Task<IReadOnlyList<FeeStructure>> ListFeeStructuresAsync(CancellationToken cancellationToken = default)
    {
        await using var connection = connections.CreateConnection();
        return (await connection.QueryAsync<FeeStructure>(new CommandDefinition("dbo.usp_FeeStructures_List", commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken))).AsList();
    }

    public async Task<OperationResult> CreateFeeStructureAsync(FeeStructureCreateModel model, int actorSerial, CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_FeeStructures_Create", new { model.AcademicYearId, model.ClassId, model.FeeName, model.Amount, model.DueDate, ActorSerial = actorSerial }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return await ExecuteAsync(connection, command, "Fee structure could not be saved.");
    }

    public async Task<(string? StudentName, string? AdmissionNo, IReadOnlyList<StudentFeeDueItem> Items)> LoadStudentDuesAsync(int academicYearId, int studentSlno, CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_FeeCollection_Load", new { AcademicYearId = academicYearId, StudentSlno = studentSlno }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        using var results = await connection.QueryMultipleAsync(command);
        var student = await results.ReadSingleOrDefaultAsync<FeeCollectionStudent>();
        var items = (await results.ReadAsync<StudentFeeDueItem>()).AsList();
        return (student?.StudentName, student?.AdmissionNo, items);
    }

    public async Task<OperationResult> CollectFeeAsync(FeeCollectionViewModel model, int actorSerial, CancellationToken cancellationToken = default)
    {
        var command = new CommandDefinition("dbo.usp_FeeCollection_Save", new
        {
            model.AcademicYearId, model.StudentSlno, model.PaymentDate, model.PaymentMode, model.ReferenceNo, model.Remarks,
            PaymentItems = JsonSerializer.Serialize(model.Items.Where(item => item.PayingAmount > 0), JsonOptions),
            ActorSerial = actorSerial
        }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        await using var connection = connections.CreateConnection();
        return await ExecuteAsync(connection, command, "Fee payment could not be saved.");
    }

    public async Task<IReadOnlyList<FeeDueSummary>> ListDueReportAsync(int? academicYearId, CancellationToken cancellationToken = default)
    {
        await using var connection = connections.CreateConnection();
        var command = new CommandDefinition("dbo.usp_FeeDueReport_List", new { AcademicYearId = academicYearId }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken);
        return (await connection.QueryAsync<FeeDueSummary>(command)).AsList();
    }

    public async Task<IReadOnlyList<FeeReceipt>> ListReceiptsAsync(CancellationToken cancellationToken = default)
    {
        await using var connection = connections.CreateConnection();
        return (await connection.QueryAsync<FeeReceipt>(new CommandDefinition("dbo.usp_FeeReceipts_List", commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken))).AsList();
    }

    public async Task<FeeReceiptDetailViewModel?> GetReceiptAsync(int paymentId, CancellationToken cancellationToken = default)
    {
        await using var connection = connections.CreateConnection();
        using var results = await connection.QueryMultipleAsync(new CommandDefinition("dbo.usp_FeeReceipt_Get", new { PaymentId = paymentId }, commandType: CommandType.StoredProcedure, cancellationToken: cancellationToken));
        var receipt = await results.ReadSingleOrDefaultAsync<FeeReceipt>();
        if (receipt is null) return null;
        return new FeeReceiptDetailViewModel { Receipt = receipt, Items = (await results.ReadAsync<FeeReceiptItem>()).AsList() };
    }

    private static async Task<OperationResult> ExecuteAsync(SqlConnection connection, CommandDefinition command, string fallback)
    {
        try
        {
            var value = await connection.QuerySingleAsync<string>(command);
            return string.IsNullOrWhiteSpace(value) ? OperationResult.Failure("No records were saved.") : OperationResult.Success(value);
        }
        catch (SqlException exception) when (exception.Number is >= 51310 and <= 51339)
        {
            return OperationResult.Failure(exception.Message);
        }
        catch (SqlException)
        {
            return OperationResult.Failure(fallback);
        }
    }
}
