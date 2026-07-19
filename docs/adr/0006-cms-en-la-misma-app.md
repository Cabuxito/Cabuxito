# ADR-0006: CMS = la misma app

**Estado:** aceptada · **Fecha:** 2026-07-19

## Contexto

Un proyecto separado para el panel admin duplica auth, deploy, estilos y
mantenimiento — para un solo developer es puro lastre.

## Decisión

El panel admin es **una zona de la misma app Blazor con rol admin**, no un
proyecto aparte. Incluye: editor de guías con pasos, subida de capturas,
preview en "modo senior", publicación, y campo `valid_until` con job semanal
que avisa por email de guías por caducar.

## Consecuencias

Un solo deployable sigue siendo cierto también para el CMS. El control de
acceso se hace por rol (`users.role = 'admin'`) en el API.
