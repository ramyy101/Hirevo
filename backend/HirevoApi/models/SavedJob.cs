namespace HirevoApi.Models;

public class SavedJob
{
    public string Owner { get; set; } = "";
    public int Id { get; set; }

    public int JobId { get; set; }

    public Job? Job { get; set; }

    public DateTime CreatedAt { get; set; }
}