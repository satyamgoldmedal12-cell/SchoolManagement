using Microsoft.AspNetCore.Http;
using SchoolManagement.Interfaces.ServiceInterfaces;
using SchoolManagement.Models;
using SkiaSharp;

namespace SchoolManagement.Services;

public sealed class StudentAssetStore : IStudentAssetStore
{
    private const long MaxPhotoBytes = 5 * 1024 * 1024;
    private const long MaxDocumentBytes = 10 * 1024 * 1024;
    private const long MaxPixels = 20_000_000;
    private readonly string _rootPath;

    public StudentAssetStore(string rootPath)
    {
        _rootPath = Path.GetFullPath(rootPath);
        Directory.CreateDirectory(_rootPath);
    }

    public void ValidatePhoto(IFormFile file)
    {
        ValidateFile(file, MaxPhotoBytes, "Student photo");
        if (!IsImageExtension(Path.GetExtension(file.FileName)))
        {
            throw new InvalidOperationException("Student photo must be a JPG, PNG, or WebP image.");
        }

        using var stream = file.OpenReadStream();
        using var codec = SKCodec.Create(stream);
        if (codec is null || codec.Info.Width <= 0 || codec.Info.Height <= 0 ||
            (long)codec.Info.Width * codec.Info.Height > MaxPixels)
        {
            throw new InvalidOperationException("Student photo is not a valid image or is too large.");
        }
    }

    public void ValidateDocument(IFormFile file)
    {
        ValidateFile(file, MaxDocumentBytes, "Document");
        if (!TryGetDocumentExtension(Path.GetExtension(file.FileName), out _))
        {
            throw new InvalidOperationException("Documents must be PDF, JPG, PNG, or WebP files.");
        }
    }

    public async Task<StoredStudentFile> SavePhotoAsync(int studentSlno, IFormFile file,
        CancellationToken cancellationToken)
    {
        ValidatePhoto(file);
        var storedPath = $"{studentSlno}/photo.png";
        var fullPath = GetFullPath(storedPath);
        Directory.CreateDirectory(Path.GetDirectoryName(fullPath)!);

        await using var source = file.OpenReadStream();
        using var bitmap = SKBitmap.Decode(source)
            ?? throw new InvalidOperationException("Student photo could not be read.");
        using var resized = new SKBitmap(320, 320);
        using (var canvas = new SKCanvas(resized))
        {
            canvas.Clear(SKColors.Transparent);
            var scale = Math.Max(320f / bitmap.Width, 320f / bitmap.Height);
            var width = bitmap.Width * scale;
            var height = bitmap.Height * scale;
            canvas.DrawBitmap(bitmap, new SKRect((320f - width) / 2f, (320f - height) / 2f,
                (320f + width) / 2f, (320f + height) / 2f));
        }

        using var image = SKImage.FromBitmap(resized);
        using var encoded = image.Encode(SKEncodedImageFormat.Png, 92);
        var temporaryPath = fullPath + ".tmp";
        await using (var destination = new FileStream(temporaryPath, FileMode.Create, FileAccess.Write, FileShare.None,
            bufferSize: 81920, useAsync: true))
        {
            encoded.SaveTo(destination);
            await destination.FlushAsync(cancellationToken);
        }

        File.Move(temporaryPath, fullPath, overwrite: true);
        return new StoredStudentFile(storedPath, Path.GetFileName(file.FileName), "image/png", new FileInfo(fullPath).Length);
    }

    public async Task<StoredStudentFile> SaveDocumentAsync(int studentSlno, IFormFile file,
        CancellationToken cancellationToken)
    {
        ValidateDocument(file);
        _ = TryGetDocumentExtension(Path.GetExtension(file.FileName), out var extension);
        var storedPath = $"{studentSlno}/documents/{Guid.NewGuid():N}{extension}";
        var fullPath = GetFullPath(storedPath);
        Directory.CreateDirectory(Path.GetDirectoryName(fullPath)!);

        await using var source = file.OpenReadStream();
        await using var destination = new FileStream(fullPath, FileMode.CreateNew, FileAccess.Write, FileShare.None,
            bufferSize: 81920, useAsync: true);
        await source.CopyToAsync(destination, cancellationToken);
        await destination.FlushAsync(cancellationToken);

        var contentType = extension switch
        {
            ".pdf" => "application/pdf",
            ".png" => "image/png",
            ".webp" => "image/webp",
            _ => "image/jpeg"
        };
        return new StoredStudentFile(storedPath, Path.GetFileName(file.FileName), contentType,
            new FileInfo(fullPath).Length);
    }

    public bool TryOpenRead(string storedPath, out Stream? stream)
    {
        stream = null;
        if (string.IsNullOrWhiteSpace(storedPath))
        {
            return false;
        }

        try
        {
            var fullPath = GetFullPath(storedPath);
            if (!File.Exists(fullPath))
            {
                return false;
            }

            stream = new FileStream(fullPath, FileMode.Open, FileAccess.Read, FileShare.Read);
            return true;
        }
        catch (ArgumentException)
        {
            return false;
        }
    }

    private static void ValidateFile(IFormFile file, long maximumBytes, string label)
    {
        if (file.Length <= 0)
        {
            throw new InvalidOperationException($"{label} is empty.");
        }

        if (file.Length > maximumBytes)
        {
            throw new InvalidOperationException($"{label} must be smaller than {maximumBytes / 1024 / 1024} MB.");
        }
    }

    private static bool IsImageExtension(string extension) =>
        extension.Equals(".jpg", StringComparison.OrdinalIgnoreCase) ||
        extension.Equals(".jpeg", StringComparison.OrdinalIgnoreCase) ||
        extension.Equals(".png", StringComparison.OrdinalIgnoreCase) ||
        extension.Equals(".webp", StringComparison.OrdinalIgnoreCase);

    private static bool TryGetDocumentExtension(string extension, out string allowedExtension)
    {
        allowedExtension = extension.ToLowerInvariant();
        return allowedExtension is ".pdf" or ".jpg" or ".jpeg" or ".png" or ".webp";
    }

    private string GetFullPath(string storedPath)
    {
        var normalized = storedPath.Replace('/', Path.DirectorySeparatorChar).Replace('\\', Path.DirectorySeparatorChar);
        var fullPath = Path.GetFullPath(Path.Combine(_rootPath, normalized));
        if (!fullPath.StartsWith(_rootPath + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase))
        {
            throw new ArgumentException("The requested student asset path is invalid.", nameof(storedPath));
        }

        return fullPath;
    }
}
