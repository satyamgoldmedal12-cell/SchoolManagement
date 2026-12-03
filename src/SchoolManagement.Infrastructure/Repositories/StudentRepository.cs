using System.Data;
using Dapper;
using Microsoft.Data.SqlClient;
using SchoolManagement.Data;
using SchoolManagement.Interfaces.RepositoryInterfaces;
using SchoolManagement.Models;

namespace SchoolManagement.Repositories;

public class StudentRepository : IStudentRepository
{
    private readonly SqlConnectionFactory _connections;

    public StudentRepository(SqlConnectionFactory connections)
    {
        _connections = connections;
    }

    public async Task<IReadOnlyList<StudentSummaryDto>> ListStudentsAsync(
        string? search = null,
        int? classId = null,
        int? sectionId = null,
        byte? status = null,
        int pageNumber = 1,
        int pageSize = 20,
        CancellationToken cancellationToken = default)
    {
        var parameters = new DynamicParameters();
        parameters.Add("@Search", search);
        parameters.Add("@ClassId", classId);
        parameters.Add("@SectionId", sectionId);
        parameters.Add("@Status", status);
        parameters.Add("@PageNumber", pageNumber);
        parameters.Add("@PageSize", pageSize);

        var command = new CommandDefinition(
            "dbo.usp_Students_List",
            parameters,
            commandType: CommandType.StoredProcedure,
            cancellationToken: cancellationToken);

        await using var connection = _connections.CreateConnection();
        var students = await connection.QueryAsync<StudentSummaryDto>(command);
        return students.AsList();
    }

    public async Task<(Student? Student, IReadOnlyList<StudentGuardian> Guardians)> GetStudentBySlnoAsync(
        int slno,
        CancellationToken cancellationToken = default)
    {
        var parameters = new DynamicParameters();
        parameters.Add("@slno", slno);

        var command = new CommandDefinition(
            "dbo.usp_Students_GetBySlno",
            parameters,
            commandType: CommandType.StoredProcedure,
            cancellationToken: cancellationToken);

        await using var connection = _connections.CreateConnection();
        using var multi = await connection.QueryMultipleAsync(command);

        var student = await multi.ReadSingleOrDefaultAsync<Student>();
        var guardians = (await multi.ReadAsync<StudentGuardian>()).AsList();

        return (student, guardians);
    }

    public async Task<OperationResult> CreateStudentAsync(
        Student student,
        StudentGuardian? primaryGuardian,
        int actorSerial,
        CancellationToken cancellationToken = default)
    {
        await using var connection = _connections.CreateConnection();
        if (connection.State != ConnectionState.Open) await connection.OpenAsync(cancellationToken);
        await using var transaction = await connection.BeginTransactionAsync(cancellationToken);

        try
        {
            var parameters = new DynamicParameters();
            parameters.Add("@AdmissionNo", student.AdmissionNo);
            parameters.Add("@AdmissionDate", student.AdmissionDate);
            parameters.Add("@FirstName", student.FirstName);
            parameters.Add("@MiddleName", student.MiddleName);
            parameters.Add("@LastName", student.LastName);
            parameters.Add("@DateOfBirth", student.DateOfBirth);
            parameters.Add("@Gender", student.Gender);
            parameters.Add("@BloodGroup", student.BloodGroup);
            parameters.Add("@Email", student.Email);
            parameters.Add("@MobileNumber", student.MobileNumber);
            parameters.Add("@EmergencyContact", student.EmergencyContact);
            parameters.Add("@AddressLine1", student.AddressLine1);
            parameters.Add("@AddressLine2", student.AddressLine2);
            parameters.Add("@City", student.City);
            parameters.Add("@State", student.State);
            parameters.Add("@PostalCode", student.PostalCode);
            parameters.Add("@CurrentClassId", student.CurrentClassId);
            parameters.Add("@CurrentSectionId", student.CurrentSectionId);
            parameters.Add("@RollNo", student.RollNo);
            parameters.Add("@PhotoPath", student.PhotoPath);
            parameters.Add("@Status", student.Status);
            parameters.Add("@createid", actorSerial);
            parameters.Add("@createby", actorSerial);
            parameters.Add("@NewStudentSlno", dbType: DbType.Int32, direction: ParameterDirection.Output);

            var command = new CommandDefinition(
                "dbo.usp_Students_Create",
                parameters,
                (SqlTransaction)transaction,
                commandType: CommandType.StoredProcedure,
                cancellationToken: cancellationToken);

            await connection.ExecuteAsync(command);
            int studentSlno = parameters.Get<int>("@NewStudentSlno");

            if (studentSlno <= 0)
            {
                await transaction.RollbackAsync(cancellationToken);
                return OperationResult.Failure("Failed to insert student record.");
            }

            if (primaryGuardian is not null)
            {
                var guardianParams = new DynamicParameters();
                guardianParams.Add("@slno", 0);
                guardianParams.Add("@StudentSlno", studentSlno);
                guardianParams.Add("@RelationshipType", primaryGuardian.RelationshipType);
                guardianParams.Add("@GuardianName", primaryGuardian.GuardianName);
                guardianParams.Add("@Occupation", primaryGuardian.Occupation);
                guardianParams.Add("@MobileNumber", primaryGuardian.MobileNumber);
                guardianParams.Add("@Email", primaryGuardian.Email);
                guardianParams.Add("@AnnualIncome", primaryGuardian.AnnualIncome);
                guardianParams.Add("@IsPrimaryContact", true);
                guardianParams.Add("@actorId", actorSerial);

                var guardianCommand = new CommandDefinition(
                    "dbo.usp_StudentGuardians_Upsert",
                    guardianParams,
                    (SqlTransaction)transaction,
                    commandType: CommandType.StoredProcedure,
                    cancellationToken: cancellationToken);

                await connection.ExecuteAsync(guardianCommand);
            }

            await transaction.CommitAsync(cancellationToken);
            return OperationResult.Success(studentSlno.ToString());
        }
        catch (SqlException ex) when (ex.Number is 2601 or 2627 or 51106)
        {
            await transaction.RollbackAsync(cancellationToken);
            return OperationResult.Failure("This admission number already exists.");
        }
        catch (SqlException)
        {
            await transaction.RollbackAsync(cancellationToken);
            return OperationResult.Failure("Student admission could not be saved. Check the selected class and try again.");
        }
    }

    public async Task<OperationResult> UpdateStudentAsync(
        Student student,
        int actorSerial,
        CancellationToken cancellationToken = default)
    {
        var parameters = new DynamicParameters();
        parameters.Add("@slno", student.Slno);
        parameters.Add("@AdmissionNo", student.AdmissionNo);
        parameters.Add("@AdmissionDate", student.AdmissionDate);
        parameters.Add("@FirstName", student.FirstName);
        parameters.Add("@MiddleName", student.MiddleName);
        parameters.Add("@LastName", student.LastName);
        parameters.Add("@DateOfBirth", student.DateOfBirth);
        parameters.Add("@Gender", student.Gender);
        parameters.Add("@BloodGroup", student.BloodGroup);
        parameters.Add("@Email", student.Email);
        parameters.Add("@MobileNumber", student.MobileNumber);
        parameters.Add("@EmergencyContact", student.EmergencyContact);
        parameters.Add("@AddressLine1", student.AddressLine1);
        parameters.Add("@AddressLine2", student.AddressLine2);
        parameters.Add("@City", student.City);
        parameters.Add("@State", student.State);
        parameters.Add("@PostalCode", student.PostalCode);
        parameters.Add("@CurrentClassId", student.CurrentClassId);
        parameters.Add("@CurrentSectionId", student.CurrentSectionId);
        parameters.Add("@RollNo", student.RollNo);
        parameters.Add("@PhotoPath", student.PhotoPath);
        parameters.Add("@Status", student.Status);
        parameters.Add("@lmodifyby", actorSerial);
        parameters.Add("@RowVersion", student.RowVersion);

        var command = new CommandDefinition(
            "dbo.usp_Students_Update",
            parameters,
            commandType: CommandType.StoredProcedure,
            cancellationToken: cancellationToken);

        await using var connection = _connections.CreateConnection();
        try
        {
            int rows = await connection.QuerySingleAsync<int>(command);
            return rows > 0 ? OperationResult.Success() : OperationResult.Failure("Student record was not found or already deleted.");
        }
        catch (SqlException ex) when (ex.Number is 2601 or 2627 or 51106)
        {
            return OperationResult.Failure("This admission number already exists.");
        }
        catch (SqlException)
        {
            return OperationResult.Failure("Student record could not be updated. Refresh the record and try again.");
        }
    }

    public async Task<OperationResult> DeleteStudentAsync(
        int slno,
        int actorSerial,
        CancellationToken cancellationToken = default)
    {
        var parameters = new DynamicParameters();
        parameters.Add("@slno", slno);
        parameters.Add("@deluid", actorSerial);

        var command = new CommandDefinition(
            "dbo.usp_Students_Delete",
            parameters,
            commandType: CommandType.StoredProcedure,
            cancellationToken: cancellationToken);

        await using var connection = _connections.CreateConnection();
        try
        {
            int rows = await connection.QuerySingleAsync<int>(command);
            return rows > 0 ? OperationResult.Success() : OperationResult.Failure("Student record was not found.");
        }
        catch (SqlException)
        {
            return OperationResult.Failure("Student record could not be deleted. Refresh and try again.");
        }
    }

    public async Task<OperationResult> MoveStudentsAsync(
        IReadOnlyCollection<int> studentSlnos,
        int fromClassId,
        int? toClassId,
        bool isTransfer,
        DateTime effectiveDate,
        int actorSerial,
        CancellationToken cancellationToken = default)
    {
        var parameters = new DynamicParameters();
        parameters.Add("@StudentSlnos", string.Join(',', studentSlnos));
        parameters.Add("@FromClassId", fromClassId);
        parameters.Add("@ToClassId", toClassId);
        parameters.Add("@IsTransfer", isTransfer);
        parameters.Add("@EffectiveDate", effectiveDate.Date);
        parameters.Add("@ActorSerial", actorSerial);

        var command = new CommandDefinition(
            "dbo.usp_Students_BatchMove",
            parameters,
            commandType: CommandType.StoredProcedure,
            cancellationToken: cancellationToken);

        await using var connection = _connections.CreateConnection();
        try
        {
            int rows = await connection.QuerySingleAsync<int>(command);
            return rows > 0
                ? OperationResult.Success(rows.ToString())
                : OperationResult.Failure("No active students were moved. Refresh the list and try again.");
        }
        catch (SqlException ex) when (ex.Number is >= 51210 and <= 51219)
        {
            return OperationResult.Failure(ex.Message);
        }
        catch (SqlException)
        {
            return OperationResult.Failure("Student movement could not be saved. Confirm the database procedure has been executed and try again.");
        }
    }
}
