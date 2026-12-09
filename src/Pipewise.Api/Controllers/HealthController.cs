using Microsoft.AspNetCore.Mvc;

namespace Pipewise.Api.Controllers;

/// <summary>
/// Liveness check used by Docker health checks and the frontend.
/// </summary>
[ApiController]
[Route("api/health")]
public sealed class HealthController : ControllerBase
{
    [HttpGet]
    [ProducesResponseType<HealthResponse>(StatusCodes.Status200OK)]
    public ActionResult<HealthResponse> Get() => Ok(new HealthResponse("ok"));
}

public sealed record HealthResponse(string Status);
