using HirevoApi.Models;
using Microsoft.EntityFrameworkCore;

namespace HirevoApi.Data;

public class HirevoDbContext : DbContext
{
    public HirevoDbContext(DbContextOptions<HirevoDbContext> options)
        : base(options)
    {
    }

    public DbSet<Job> Jobs { get; set; }

    public DbSet<SavedJob> SavedJobs { get; set; }

    public DbSet<Application> Applications { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);
        modelBuilder.Entity<SavedJob>().HasIndex(x => new { x.Owner, x.JobId }).IsUnique();

        modelBuilder.Entity<Job>()
            .Property(job => job.Salary)
            .HasPrecision(18, 2);

        modelBuilder.Entity<Application>()
            .Property(application => application.ExpectedSalary)
            .HasPrecision(18, 2);

        modelBuilder.Entity<Application>()
            .HasOne(application => application.Job)
            .WithMany()
            .HasForeignKey(application => application.JobId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}