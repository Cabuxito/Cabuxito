using SeniorHjaelp.Shared.Models;

namespace SeniorHjaelp.Shared.Dtos;

/// <summary>Guía publicada tal y como la consume el modo senior.</summary>
public sealed record GuideDto(
    Guid Id,
    string Title,
    string Topic,
    GuideStatus Status,
    DateOnly? ValidUntil,
    int Version,
    IReadOnlyList<GuideStepDto> Steps);
