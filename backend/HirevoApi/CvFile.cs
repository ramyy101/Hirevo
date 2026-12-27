using System.Diagnostics;
using UglyToad.PdfPig;

namespace HirevoApi;

internal static class CvFile
{
    internal const int MaxBytes = 10 * 1024 * 1024;

    internal static bool Valid(byte[] bytes)
    {
        if (bytes.Length is < 12 or > MaxBytes || !bytes.AsSpan().StartsWith("%PDF-"u8))
            return false;
        int end = bytes.Length;
        while (end > 0 && bytes[end - 1] is 9 or 10 or 12 or 13 or 32) end--;
        if (!bytes.AsSpan(0, end).EndsWith("%%EOF"u8)) return false;

        try
        {
            using var pdf = PdfDocument.Open(bytes, new ParsingOptions { UseLenientParsing = false });
            if (pdf.IsEncrypted || pdf.NumberOfPages < 1) return false;
            if (pdf.Advanced.TryGetEmbeddedFiles(out var attachments) && attachments.Count > 0)
                return false;
            return pdf.GetPage(1).Width > 0;
        }
        catch (Exception e) when (e is not OutOfMemoryException)
        {
            // Parser diagnostics may contain applicant data.
            return false;
        }
    }

    internal static async Task<int> ScanAsync(string executable, byte[] bytes, CancellationToken token)
    {
        using var deadline = CancellationTokenSource.CreateLinkedTokenSource(token);
        deadline.CancelAfter(TimeSpan.FromSeconds(30));
        using var process = new Process
        {
            StartInfo = new ProcessStartInfo(executable)
            {
                UseShellExecute = false,
                RedirectStandardInput = true,
                ArgumentList = { "--no-summary", "--quiet", "-" }
            }
        };
        if (!Path.IsPathFullyQualified(executable) || !process.Start()) return 2;
        try
        {
            await process.StandardInput.BaseStream.WriteAsync(bytes, deadline.Token);
            process.StandardInput.Close();
            await process.WaitForExitAsync(deadline.Token);
            return process.ExitCode;
        }
        finally
        {
            if (!process.HasExited) process.Kill(entireProcessTree: true);
        }
    }
}
