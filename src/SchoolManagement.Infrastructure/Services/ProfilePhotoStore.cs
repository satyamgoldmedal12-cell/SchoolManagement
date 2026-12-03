using System.Security.Cryptography;
using System.Text;
using SkiaSharp;

namespace SchoolManagement.Services;

public sealed class ProfilePhotoStore(string directory)
{
    public const int MaxUploadBytes = 5 * 1024 * 1024;
    private const int AvatarSize = 256;
    private const int MaxPixels = 20_000_000;

    public bool Exists(string userId)
    {
        return File.Exists(GetPath(userId));
    }

    public Stream? OpenPhoto(string userId)
    {
        try
        {
            return File.Open(GetPath(userId), FileMode.Open, FileAccess.Read, FileShare.Read | FileShare.Delete);
        }
        catch (IOException exception) when (exception is FileNotFoundException or DirectoryNotFoundException)
        {
            return null;
        }
    }

    public async Task<string?> SaveAsync(string userId, IFormFile? photo, CancellationToken cancellationToken)
    {
        if (photo is null || photo.Length == 0)
        {
            return "Choose a photo to upload.";
        }

        if (photo.Length > MaxUploadBytes)
        {
            return "Choose a photo that is 5 MB or smaller.";
        }

        cancellationToken.ThrowIfCancellationRequested();
        using var stream = photo.OpenReadStream();
        using var codec = SKCodec.Create(stream);
        if (codec is null || codec.EncodedFormat is not (SKEncodedImageFormat.Jpeg or SKEncodedImageFormat.Png or SKEncodedImageFormat.Webp))
        {
            return "Choose a valid JPEG, PNG, or WebP photo.";
        }

        var width = codec.Info.Width;
        var height = codec.Info.Height;
        if (width <= 0 || height <= 0 || (long)width * height > MaxPixels)
        {
            return "Choose a photo that is 20 megapixels or smaller.";
        }

        using var bitmap = new SKBitmap(new SKImageInfo(width, height));
        if (codec.GetPixels(bitmap.Info, bitmap.GetPixels()) != SKCodecResult.Success)
        {
            return "This photo could not be read. Choose another photo.";
        }

        using var portrait = SKSurface.Create(new SKImageInfo(AvatarSize, AvatarSize));
        var canvas = portrait.Canvas;
        canvas.Clear(SKColors.Transparent);
        var half = AvatarSize / 2f;
        canvas.Translate(half, half);
        ApplyOrientation(canvas, codec.EncodedOrigin);

        var side = Math.Min(width, height);
        var left = (width - side) / 2f;
        var top = (height - side) / 2f;
        using var source = SKImage.FromBitmap(bitmap);
        canvas.DrawImage(source, new SKRect(left, top, left + side, top + side),
            new SKRect(-half, -half, half, half), new SKSamplingOptions(SKCubicResampler.Mitchell));

        using var image = portrait.Snapshot();
        using var encoded = image.Encode(SKEncodedImageFormat.Png, 100);
        if (encoded is null)
        {
            return "This photo could not be saved. Choose another photo.";
        }

        Directory.CreateDirectory(directory);
        var temporaryPath = Path.Combine(directory, Guid.NewGuid().ToString("N") + ".tmp");
        try
        {
            await File.WriteAllBytesAsync(temporaryPath, encoded.ToArray(), cancellationToken);
            cancellationToken.ThrowIfCancellationRequested();
            File.Move(temporaryPath, GetPath(userId), overwrite: true);
        }
        finally
        {
            File.Delete(temporaryPath);
        }

        return null;
    }

    private string GetPath(string userId)
    {
        var key = Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(userId)));
        return Path.Combine(directory, key + ".png");
    }

    private static void ApplyOrientation(SKCanvas canvas, SKEncodedOrigin origin)
    {
        switch (origin)
        {
            case SKEncodedOrigin.TopRight:
                canvas.Scale(-1, 1);
                break;
            case SKEncodedOrigin.BottomRight:
                canvas.RotateDegrees(180);
                break;
            case SKEncodedOrigin.BottomLeft:
                canvas.Scale(1, -1);
                break;
            case SKEncodedOrigin.LeftTop:
                canvas.RotateDegrees(90);
                canvas.Scale(1, -1);
                break;
            case SKEncodedOrigin.RightTop:
                canvas.RotateDegrees(90);
                break;
            case SKEncodedOrigin.RightBottom:
                canvas.RotateDegrees(90);
                canvas.Scale(-1, 1);
                break;
            case SKEncodedOrigin.LeftBottom:
                canvas.RotateDegrees(270);
                break;
        }
    }
}
