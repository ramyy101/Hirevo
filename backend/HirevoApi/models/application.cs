namespace HirevoApi.Models;

public class Application
{
    public string Owner { get; set; } = "";
    public int Id { get; set; }

    public int JobId { get; set; }

    public Job? Job { get; set; }

    public string FirstName { get; set; } = string.Empty;

    public string LastName { get; set; } = string.Empty;

    public string CountryCode { get; set; } = string.Empty;

    public string Phone { get; set; } = string.Empty;

    public string Email { get; set; } = string.Empty;

    public string CoverLetter { get; set; } = string.Empty;

    public string CvFileName { get; set; } = string.Empty;

    [System.Text.Json.Serialization.JsonPropertyName("cvUrl")]
    public string CvFilePath { get; set; } = string.Empty;

    public string? LinkedInUrl { get; set; }

    public string YearsOfExperience { get; set; } = string.Empty;

    public string CurrentLocation { get; set; } = string.Empty;

    public decimal ExpectedSalary { get; set; }

    public string Currency { get; set; } = string.Empty;

    public string Availability { get; set; } = string.Empty;

    public string WorkAuthorization { get; set; } = string.Empty;

    public string Status { get; set; } = "Pending";

    public DateTime CreatedAt { get; set; } = DateTime.UtcNow;
}