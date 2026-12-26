using HirevoApi.Data;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

builder.Services.AddDbContext<HirevoDbContext>(options =>
    options.UseSqlServer(
        builder.Configuration.GetConnectionString("DefaultConnection")));

var project = builder.Configuration["FirebaseProject"] ?? throw new Exception("Set FirebaseProject");
var issuer = "https://securetoken.google.com/" + project;
builder.Services.AddAuthentication("Bearer").AddJwtBearer(o =>
{
    o.Authority = issuer;
    o.Audience = project;
    o.MapInboundClaims = false;
    o.TokenValidationParameters.ValidIssuer = issuer;
    o.TokenValidationParameters.ValidAlgorithms = new[] { "RS256" };
    o.Events = new Microsoft.AspNetCore.Authentication.JwtBearer.JwtBearerEvents
    {
        OnTokenValidated = context =>
        {
            var subject = context.Principal?.FindFirst("sub")?.Value;
            if (string.IsNullOrWhiteSpace(subject) || subject.Length > 128 || subject.Trim() != subject)
                context.Fail("Invalid subject");
            return Task.CompletedTask;
        }
    };
});
builder.Services.AddAuthorization(o =>
{
    o.AddPolicy("Company", p => p.RequireClaim("company", "true", "True"));
});
builder.Services.AddControllers();

builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.UseSwagger();
    app.UseSwaggerUI();
}

if (!app.Environment.IsDevelopment()) app.UseHttpsRedirection();
app.UseAuthentication();
app.UseAuthorization();
app.MapControllers().RequireAuthorization();

app.Run();