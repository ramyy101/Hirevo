namespace HirevoApi.Models;

public class Job
{
    public string Owner { get; set; } = "";
    public int Id { get; set; }

    public string Title { get; set; } = string.Empty;

    public string Company { get; set; } = string.Empty;

    public string Location { get; set; } = string.Empty;

    public string Type { get; set; } = string.Empty;

    public string Category { get; set; } = string.Empty;

    public string Experience { get; set; } = string.Empty;

    public string Description { get; set; } = string.Empty;

    public decimal? Salary { get; set; }

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}