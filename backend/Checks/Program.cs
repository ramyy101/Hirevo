using HirevoApi.Controllers;
using HirevoApi.Data;
using HirevoApi.Models;
using Microsoft.AspNetCore.Mvc;
using System.Security.Claims;
using Microsoft.EntityFrameworkCore;
using Microsoft.Data.Sqlite;
var builder = WebApplication.CreateBuilder(args);
using var conn = new SqliteConnection("Data Source=:memory:");
conn.Open();
var db = new HirevoDbContext(new DbContextOptionsBuilder<HirevoDbContext>().UseSqlite(conn).Options);
db.Database.EnsureCreated();
db.Jobs.Add(new Job { Id = 1, Owner = "company" });
db.Applications.Add(new Application { Id = 1, Owner = "candidate", JobId = 1 });
db.SaveChanges();
DefaultHttpContext For(string user) => new() { User = new ClaimsPrincipal(new ClaimsIdentity(new[] { new Claim("sub", user) }, "test")) };
ApplicationsController Controller(string user) => new(db, builder.Environment) { ControllerContext = new ControllerContext { HttpContext = For(user) } };
void Check(bool ok) { if (!ok) throw new Exception("Check failed"); }
var stranger = Controller("other");
Check((await stranger.GetApplication(1)).Result is NotFoundObjectResult);
Check(await stranger.Download(1) is NotFoundResult);
Check(await stranger.Decide(1, "Accepted") is NotFoundResult);
Check(await stranger.DeleteApplication(1) is NotFoundObjectResult);
var owner = Controller("candidate");
Check((await owner.GetApplication(1)).Result is OkObjectResult);
Check(await owner.Decide(1, "Rejected") is NotFoundResult);
Check(await Controller("company").Decide(1, "Accepted") is NoContentResult);
Check(db.Applications.Single().Status == "Accepted");
Check((await owner.CreateApplication(new Application { JobId = 1 })).Result is BadRequestObjectResult);
using var data = new MemoryStream(new byte[] { 1, 2, 3, 4, 5, 6 });
Check(await owner.UploadCv(new FormFile(data, 0, 6, "file", "invalid.pdf")) is BadRequestResult);
Check(await owner.DeleteApplication(1) is NoContentResult);

// No real applicant data or external bucket is needed for the attachment check.
var sandbox = Directory.CreateTempSubdirectory("hirevo-");
builder.Environment.ContentRootPath = sandbox.FullName;
try
{
    using var writer = new UglyToad.PdfPig.Writer.PdfDocumentBuilder();
    writer.AddPage(595, 842);
    var bytes = writer.Build();
    foreach (var invalid in new[] {
        "%PDF-1.7\n%%EOF"u8.ToArray(), bytes[..^12], bytes.Concat(new byte[]{42}).ToArray()
    })
    {
        using var bad = new MemoryStream(invalid);
        Check(await owner.UploadCv(new FormFile(bad, 0, bad.Length, "file", "bad.pdf")) is BadRequestResult);
    }
    Environment.SetEnvironmentVariable("HIREVO_CLAMSCAN", "invalid-relative-path");
    using (var blocked = new MemoryStream(bytes))
        Check(await owner.UploadCv(new FormFile(blocked, 0, bytes.Length, "file", "test.pdf"))
            is StatusCodeResult { StatusCode: 503 });
    Environment.SetEnvironmentVariable("HIREVO_CLAMSCAN", null);
    Check(!Directory.Exists(Path.Combine(sandbox.FullName, "PrivateCV")));
    using var pdf = new MemoryStream(bytes);
    var uploaded = await owner.UploadCv(new FormFile(pdf, 0, bytes.Length, "file", "test.pdf"));
    var payload = System.Text.Json.JsonSerializer.SerializeToElement(((OkObjectResult)uploaded).Value);
    var key = payload.GetProperty("cvUrl").GetString()!;
    Check((await stranger.CreateApplication(new Application { JobId = 1, CvFilePath = key })).Result is BadRequestObjectResult);
    var submission = new Application { JobId = 1, CvFilePath = key };
    Check((await owner.CreateApplication(submission)).Result is CreatedAtActionResult);
    Check(submission.Status == "Pending" && submission.Owner == "candidate");
    Check(await stranger.Download(submission.Id) is NotFoundResult);
    foreach (var allowed in new[] { owner, Controller("company") })
    {
        var result = (PhysicalFileResult)await allowed.Download(submission.Id);
        Check(result.ContentType == "application/pdf" && File.ReadAllBytes(result.FileName).SequenceEqual(bytes));
    }
    Check(await owner.DeleteApplication(submission.Id) is NoContentResult);
    Check(await owner.Download(submission.Id) is NotFoundResult);
    Console.WriteLine("Attachment upload, ownership, retrieval and deletion checks passed");
}
finally
{
    sandbox.Delete(true);
}
Console.WriteLine("Hirevo controller checks passed");
