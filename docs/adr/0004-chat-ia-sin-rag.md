# ADR-0004: Chat de IA sin infraestructura RAG

**Estado:** aceptada · **Fecha:** 2026-07-19

## Contexto

Con 15-20 guías no se necesitan embeddings ni vector DB. El 80% de los chats
nacen del botón "no me funciona" dentro de un paso concreto.

## Decisión

- Chat desde un paso: el contexto es **esa guía completa, inyectada en el
  prompt**.
- Chat global: **match simple por tema/título** para elegir 1-2 guías de
  contexto.
- Modelo: empezar con **Haiku** (barato, suficiente para respuestas cortas
  guiadas por contexto); subir a Sonnet solo si la evaluación lo justifica
  con datos.
- System prompt **versionado en el repo** (es código), con set de evaluación
  de ~30 casos que corre antes de cada cambio de prompt.

## Consecuencias

Revisar cuando haya más de ~50 guías y el match simple falle en la
evaluación; antes no.
