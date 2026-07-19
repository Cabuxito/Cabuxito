var builder = WebApplication.CreateBuilder(args);

builder.Services.AddControllers();

var app = builder.Build();

// El API sirve también la PWA Blazor WASM: un solo deployable, un solo servidor.
app.UseBlazorFrameworkFiles();
app.UseStaticFiles();

app.MapControllers();
app.MapFallbackToFile("index.html");

app.Run();

// Expuesto para los tests de integración (WebApplicationFactory<Program>).
public partial class Program;
