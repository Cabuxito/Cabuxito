using System.Reflection;
using Microsoft.AspNetCore.Mvc;
using SeniorHjaelp.Shared.Dtos;

namespace SeniorHjaelp.Api.Controllers;

[ApiController]
[Route("api/health")]
public sealed class HealthController : ControllerBase
{
    [HttpGet]
    public HealthResponse Get()
    {
        var version = Assembly.GetExecutingAssembly()
            .GetCustomAttribute<AssemblyInformationalVersionAttribute>()?
            .InformationalVersion ?? "unknown";
        return new HealthResponse("ok", version);
    }
}
