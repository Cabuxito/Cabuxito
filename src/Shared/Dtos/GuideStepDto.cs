namespace SeniorHjaelp.Shared.Dtos;

/// <summary>Un paso de guía: una pantalla, una instrucción (máx. ~2 frases).</summary>
public sealed record GuideStepDto(
    Guid Id,
    int Position,
    string Text,
    string? ImageUrl);
