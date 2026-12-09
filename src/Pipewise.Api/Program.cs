var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();
builder.Services.AddOpenApi();

// Module registrations (builder.Services.AddFlakyModule(), ...) are added as modules are implemented.

var app = builder.Build();

if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

app.UseHttpsRedirection();
app.UseAuthorization();
app.MapControllers();

app.Run();

/// <summary>
/// Exposed for integration tests (WebApplicationFactory).
/// </summary>
public partial class Program;
