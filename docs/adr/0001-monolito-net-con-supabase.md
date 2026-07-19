# ADR-0001: Monolito .NET 8 con Supabase

**Estado:** aceptada · **Fecha:** 2026-07-19

## Contexto

Solo developer + IA como copiloto, MVP en ~10 semanas. Cada pieza de
infraestructura extra es coste fijo de mantenimiento sin usuarios que lo
justifiquen.

## Decisión

- **Frontend:** Blazor WebAssembly como PWA (offline-first).
- **Backend:** ASP.NET Core 8 Web API que además sirve el WASM — un solo
  deployable, un solo servidor.
- **DB:** Supabase (PostgreSQL, región EU) — Postgres, auth por magic link,
  storage para capturas.
- **IA:** Claude API, siempre desde el servidor. La key jamás toca el cliente.
- **CI/CD:** GitHub Actions → build + tests + deploy. Deploy automático de
  main desde el día 1.

Cero microservicios, cero colas, cero vector DB en el MVP.

## Consecuencias

Un monolito bien ordenado se refactoriza; una arquitectura distribuida
prematura entierra a un solo developer. Las decisiones diferidas y sus
disparadores están en el plan de desarrollo (§9).
