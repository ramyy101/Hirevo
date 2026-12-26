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
        if (Database.IsSqlServer())
        {
            // Firebase subject identifiers are case-sensitive even in case-insensitive databases.
            modelBuilder.Entity<Job>().Property(x => x.Owner).UseCollation("Latin1_General_100_BIN2");
            modelBuilder.Entity<Application>().Property(x => x.Owner).UseCollation("Latin1_General_100_BIN2");
            modelBuilder.Entity<SavedJob>().Property(x => x.Owner).UseCollation("Latin1_General_100_BIN2");
        }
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