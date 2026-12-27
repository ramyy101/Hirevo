using HirevoApi.Data;
using HirevoApi.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace HirevoApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class ApplicationsController : ControllerBase
{
    private string Uid => User.FindFirst("sub")!.Value;
    private string Folder => Path.Combine(_environment.ContentRootPath, "PrivateCV");
    private IQueryable<Application> Visible => _context.Applications.Where(x => x.Owner == Uid || x.Job!.Owner == Uid);
    [HttpPut("{id:int}/status")]
    [Microsoft.AspNetCore.Authorization.Authorize(Policy = "Company")]
    public async Task<IActionResult> Decide(int id, [FromQuery] string status)
    {
        if (status is not ("Accepted" or "Rejected" or "Pending")) return BadRequest();
        var a = await Visible.SingleOrDefaultAsync(x => x.Id == id && x.Job!.Owner == Uid);
        if (a == null) return NotFound();
        a.Status = status;
        await _context.SaveChangesAsync();
        return NoContent();
    }
    [HttpGet("{id:int}/cv")]
    public async Task<IActionResult> Download(int id)
    {
        var a = await Visible.SingleOrDefaultAsync(x => x.Id == id);
        if (a == null || !Guid.TryParseExact(a.CvFilePath, "N", out var key)) return NotFound();
        var path = Path.Combine(Folder, key.ToString("N") + ".pdf");
        if (!System.IO.File.Exists(path)) return NotFound();
        Response.Headers["X-Content-Type-Options"] = "nosniff";
        Response.Headers.CacheControl = "private, no-store";
        return PhysicalFile(path, "application/pdf", "CV.pdf");
    }
    private readonly HirevoDbContext _context;
    private readonly IWebHostEnvironment _environment;

    public ApplicationsController(
        HirevoDbContext context,
        IWebHostEnvironment environment)
    {
        _context = context;
        _environment = environment;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<Application>>> GetApplications()
    {
        var applications = await Visible
            .Include(application => application.Job)
            .OrderByDescending(application => application.CreatedAt)
            .ToListAsync();

        return Ok(applications);
    }

    [HttpGet("{id:int}")]
    public async Task<ActionResult<Application>> GetApplication(int id)
    {
        var application = await Visible
            .Include(application => application.Job)
            .FirstOrDefaultAsync(
                application => application.Id == id);

        if (application == null)
        {
            return NotFound("Application not found.");
        }

        return Ok(application);
    }

    [HttpPost]
    public async Task<ActionResult<Application>> CreateApplication(
        Application application)
    {
        var job = await _context.Jobs.FindAsync(
            application.JobId);

        if (job == null)
        {
            return NotFound("Job not found.");
        }

        if (!Guid.TryParseExact(application.CvFilePath, "N", out var key) ||
           !System.IO.File.Exists(Path.Combine(Folder, key.ToString("N") + ".pdf")) ||
           !System.IO.File.Exists(Path.Combine(Folder, key.ToString("N") + ".owner")) ||
           await System.IO.File.ReadAllTextAsync(Path.Combine(Folder, key.ToString("N") + ".owner")) != Uid) return BadRequest("Upload a PDF first.");
        application.Owner = Uid;
        application.Job = null;
        application.CvFileName = "CV.pdf";
        application.Id = 0;
        application.Status = "Pending";
        application.CreatedAt = DateTime.UtcNow;

        _context.Applications.Add(application);

        await _context.SaveChangesAsync();

        return CreatedAtAction(
            nameof(GetApplication),
            new { id = application.Id },
            application);
    }

    [HttpPost("upload-cv")]
    [RequestSizeLimit(CvFile.MaxBytes + 65536)]
    public async Task<IActionResult> UploadCv(
        IFormFile file)
    {
        if (file == null || file.Length == 0)
        {
            return BadRequest("CV file is required.");
        }

        var extension =
            Path.GetExtension(file.FileName)
                .ToLowerInvariant();

        if (extension != ".pdf")
        {
            return BadRequest(
                "Only PDF files are allowed.");
        }

        if (file.Length > CvFile.MaxBytes) return BadRequest();
        var bytes = new byte[(int)file.Length];
        var token = HttpContext.RequestAborted;
        await using (var input = file.OpenReadStream())
            await input.ReadExactlyAsync(bytes, token);

        var scanner = Environment.GetEnvironmentVariable("HIREVO_CLAMSCAN");
        if (!string.IsNullOrWhiteSpace(scanner))
        {
            try
            {
                int status = await CvFile.ScanAsync(scanner, bytes, token);
                if (status == 1) return BadRequest("File rejected.");
                if (status != 0) return StatusCode(503);
            }
            catch (Exception e) when (e is IOException or System.ComponentModel.Win32Exception
                or InvalidOperationException or OperationCanceledException)
            {
                return StatusCode(503);
            }
        }
        if (!CvFile.Valid(bytes)) return BadRequest();

        Directory.CreateDirectory(Folder);
        var cvUrl = Guid.NewGuid().ToString("N");
        var pdf = Path.Combine(Folder, cvUrl + ".pdf");
        var owner = Path.Combine(Folder, cvUrl + ".owner");
        try
        {
            await System.IO.File.WriteAllBytesAsync(pdf, bytes, token);
            await System.IO.File.WriteAllTextAsync(owner, Uid, token);
            return Ok(new { cvUrl });
        }
        catch
        {
            System.IO.File.Delete(owner);
            System.IO.File.Delete(pdf);
            throw;
        }
    }

    [HttpDelete("{id:int}")]
    public async Task<IActionResult> DeleteApplication(
        int id)
    {
        var application =
            await _context.Applications.SingleOrDefaultAsync(x => x.Id == id && x.Owner == Uid);

        if (application == null)
        {
            return NotFound("Application not found.");
        }

        _context.Applications.Remove(application);

        await _context.SaveChangesAsync();

        return NoContent();
    }
}
