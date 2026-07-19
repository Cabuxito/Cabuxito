namespace SeniorHjaelp.Shared.Dtos;

/// <summary>Respuesta de /api/health: la app corre y con qué versión.</summary>
public sealed record HealthResponse(string Status, string Version);
