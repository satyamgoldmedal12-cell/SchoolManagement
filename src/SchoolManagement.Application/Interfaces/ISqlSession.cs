using System;
using System.Threading;
using System.Threading.Tasks;

namespace SchoolManagement.Data;

public interface ISqlWork : IAsyncDisposable
{
    Task CommitAsync(CancellationToken cancellationToken = default);
    Task RollbackAsync(CancellationToken cancellationToken = default);
}

public interface ISqlSession : IDisposable, IAsyncDisposable
{
    Task<ISqlWork> BeginTransactionAsync(CancellationToken cancellationToken = default);
}
