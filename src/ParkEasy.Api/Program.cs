using FluentValidation;

using Microsoft.EntityFrameworkCore;

using ParkEasy.Application.Gate;
using ParkEasy.Application.Lots;
using ParkEasy.Application.Lots.Validators;
using ParkEasy.Infrastructure.Persistence;
using ParkEasy.Infrastructure.Repositories;

var builder = WebApplication.CreateBuilder(args);

var connectionString = builder.Configuration.GetConnectionString("Default");

builder.Services.AddDbContext<ParkEasyDbContext>(options =>
    options.UseSqlServer(connectionString, sql =>
        sql.MigrationsAssembly(typeof(ParkEasyDbContext).Assembly.FullName)));

// Register checkout repository and service
builder.Services.AddScoped<ICheckOutRepository, CheckOutRepository>();
builder.Services.AddScoped<CheckOutService>();
builder.Services.AddScoped<ILotRepository, LotRepository>();
builder.Services.AddScoped<LotService>();

builder.Services.AddValidatorsFromAssemblyContaining<LotSearchRequestValidator>();

builder.Services.AddControllers();
builder.Services.AddProblemDetails();
builder.Services.AddOpenApi();
builder.Services.AddHealthChecks();

var app = builder.Build();
app.UseExceptionHandler();

if (app.Environment.IsDevelopment())
{
    // OpenAPI document: /openapi/v1.json. Swagger UI: /swagger
    app.MapOpenApi();
    app.UseSwaggerUI(options => options.SwaggerEndpoint("/openapi/v1.json", "v1"));
}

app.MapHealthChecks("/health/live");
app.MapHealthChecks("/health/ready");
app.MapControllers();

if (args.Contains("--seed"))
{
    using var scope = app.Services.CreateScope();
    var db = scope.ServiceProvider.GetRequiredService<ParkEasyDbContext>();
    await DbSeeder.SeedAsync(db);
    return;
}

app.Run();

// Exposed so integration tests can use WebApplicationFactory<Program>.
public partial class Program;