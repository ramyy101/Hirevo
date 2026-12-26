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
    [RequestSizeLimit(10 * 1024 * 1024)]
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

        var uploadsFolder = Folder;

        Directory.CreateDirectory(uploadsFolder);

        using var input = file.OpenReadStream();
        byte[] header = new byte[5];
        if (file.Length < 5) return BadRequest();
        await input.ReadExactlyAsync(header);
        if (System.Text.Encoding.ASCII.GetString(header) != "%PDF-") return BadRequest();
        var cvUrl = Guid.NewGuid().ToString("N");
        var fileName = cvUrl + ".pdf";


        var filePath = Path.Combine(
            uploadsFolder,
            fileName);

        await using var stream =
            new FileStream(
                filePath,
                FileMode.Create);

        await file.CopyToAsync(stream);
        await stream.FlushAsync();
        await System.IO.File.WriteAllTextAsync(Path.Combine(Folder, cvUrl + ".owner"), Uid);



        return Ok(new
        {
            cvUrl
        });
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