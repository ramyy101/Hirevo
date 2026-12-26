using HirevoApi.Data;
using HirevoApi.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace HirevoApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class SavedJobsController : ControllerBase
{
    private string Uid => User.FindFirst("sub")!.Value;
    private readonly HirevoDbContext _context;

    public SavedJobsController(HirevoDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<IEnumerable<SavedJob>>> GetSavedJobs()
    {
        var savedJobs = await _context.SavedJobs
            .Where(x => x.Owner == Uid).Include(savedJob => savedJob.Job)
            .OrderByDescending(savedJob => savedJob.CreatedAt)
            .ToListAsync();

        return Ok(savedJobs);
    }

    [HttpPost("{jobId:int}")]
    public async Task<ActionResult<SavedJob>> SaveJob(int jobId)
    {
        var job = await _context.Jobs.FindAsync(jobId);

        if (job == null)
        {
            return NotFound("Job not found.");
        }

        var alreadySaved = await _context.SavedJobs
            .AnyAsync(savedJob => savedJob.Owner == Uid && savedJob.JobId == jobId);

        if (alreadySaved)
        {
            return Conflict("Job is already saved.");
        }

        var savedJob = new SavedJob
        {
            Owner = Uid,
            JobId = jobId,
            CreatedAt = DateTime.UtcNow,
        };

        _context.SavedJobs.Add(savedJob);

        await _context.SaveChangesAsync();

        return Ok(savedJob);
    }

    [HttpDelete("{jobId:int}")]
    public async Task<IActionResult> RemoveSavedJob(int jobId)
    {
        var savedJob = await _context.SavedJobs
            .FirstOrDefaultAsync(savedJob => savedJob.Owner == Uid && savedJob.JobId == jobId);

        if (savedJob == null)
        {
            return NotFound("Saved job not found.");
        }

        _context.SavedJobs.Remove(savedJob);

        await _context.SaveChangesAsync();

        return NoContent();
    }
}