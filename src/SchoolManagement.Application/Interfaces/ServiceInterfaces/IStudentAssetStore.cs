using Microsoft.AspNetCore.Http;
using SchoolManagement.Models;

namespace SchoolManagement.Interfaces.ServiceInterfaces;

public interface IStudentAssetStore
{
    void ValidatePhoto(IFormFile file);
    void ValidateDocument(IFormFile file);
    Task<StoredStudentFile> SavePhotoAsync(int studentSlno, IFormFile file, CancellationToken cancellationToken);
    Task<StoredStudentFile> SaveDocumentAsync(int studentSlno, IFormFile file, CancellationToken cancellationToken);
    bool TryOpenRead(string storedPath, out Stream? stream);
}
