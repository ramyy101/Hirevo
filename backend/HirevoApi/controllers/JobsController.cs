using HirevoApi.Data;
using HirevoApi.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace HirevoApi.Controllers;

[ApiController]
[Route("api/[controller]")]
public class JobsController : ControllerBase
{
    private readonly HirevoDbContext _context;

    public JobsController(HirevoDbContext context)
    {
        _context = context;
    }

    // GET: api/jobs
    [HttpGet]
    public async Task<ActionResult<IEnumerable<Job>>> GetJobs()
    {
        var jobs = await _context.Jobs
            .OrderByDescending(job => job.CreatedAt)
            .ToListAsync();

        return Ok(jobs);
    }

    // GET: api/jobs/search
    [HttpGet("search")]
    public async Task<ActionResult<IEnumerable<Job>>> SearchJobs(
        [FromQuery] string? query,
        [FromQuery] string? location,
        [FromQuery] string? type,
        [FromQuery] string? category,
        [FromQuery] string? experience)
    {
        var jobs = _context.Jobs.AsQueryable();

        if (!string.IsNullOrWhiteSpace(query))
        {
            jobs = jobs.Where(job =>
                job.Title.Contains(query) ||
                job.Company.Contains(query) ||
                job.Description.Contains(query));
        }

        if (!string.IsNullOrWhiteSpace(location))
        {
            jobs = jobs.Where(job =>
                job.Location.Contains(location));
        }

        if (!string.IsNullOrWhiteSpace(type))
        {
            jobs = jobs.Where(job =>
                job.Type == type);
        }

        if (!string.IsNullOrWhiteSpace(category))
        {
            jobs = jobs.Where(job =>
                job.Category == category);
        }

        if (!string.IsNullOrWhiteSpace(experience))
        {
            jobs = jobs.Where(job =>
                job.Experience == experience);
        }

        var result = await jobs
            .OrderByDescending(job => job.CreatedAt)
            .ToListAsync();

        return Ok(result);
    }

    // GET: api/jobs/{id}
    [HttpGet("{id:int}")]
    public async Task<ActionResult<Job>> GetJobById(int id)
    {
        var job = await _context.Jobs.FindAsync(id);

        if (job == null)
        {
            return NotFound();
        }

        return Ok(job);
    }

    // POST: api/jobs
    [HttpPost]
    [Microsoft.AspNetCore.Authorization.Authorize(Policy = "Company")]
    public async Task<ActionResult<Job>> CreateJob(Job job)
    {
        job.Owner = User.FindFirst("sub")!.Value;
        job.Id = 0;
        job.CreatedAt = DateTime.UtcNow;

        _context.Jobs.Add(job);
        await _context.SaveChangesAsync();

        return CreatedAtAction(
            nameof(GetJobById),
            new { id = job.Id },
            job);
    }
}