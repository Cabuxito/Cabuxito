# Desarrollo

App de ayuda tecnológica para mayores (SeniorHjælp). Monolito .NET 8 +
Supabase, según el plan de desarrollo y los ADRs de `docs/adr/`.

## Estructura

```
src/
├── Api/        # ASP.NET Core 8: endpoints, chat IA, auth. Sirve también el WASM.
├── Web/        # Blazor WebAssembly PWA (modo senior + CMS admin)
└── Shared/     # DTOs y modelos comunes
tests/
└── Api.Tests/  # unit + integration (xunit + WebApplicationFactory)
docs/adr/       # decisiones de arquitectura (1 archivo por decisión)
supabase/
└── migrations/ # esquema versionado (SQL)
```

## Requisitos

- .NET SDK 8.0

## Comandos

```bash
dotnet build SeniorHjaelp.sln        # compilar todo
dotnet test SeniorHjaelp.sln         # tests
dotnet run --project src/Api         # API + PWA en http://localhost:5120
```

El API sirve la PWA: con `dotnet run --project src/Api` la app entera queda
en una sola URL. `GET /api/health` responde `{ "status": "ok", ... }`.

## Base de datos

El esquema vive en `supabase/migrations/` y se aplica al proyecto Supabase
del entorno (pendiente de crear el proyecto del MVP — los proyectos Supabase
existentes de la cuenta pertenecen a otras apps). Multi-tenant por
`tenant_id` + RLS; el API usa `service_role`, los clientes solo leen su
tenant.

## Secretos

Ninguno en el repo ni en el cliente. La key de Claude y el `service_role`
de Supabase van en variables de entorno del servidor / secrets de GitHub
Actions.
