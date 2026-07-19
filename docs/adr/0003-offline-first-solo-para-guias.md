# ADR-0003: Offline-first solo para lo que importa

**Estado:** aceptada · **Fecha:** 2026-07-19

## Contexto

El senior puede quedarse sin red (o sin datos) justo cuando necesita la guía.
Una cola offline completa de chat y eventos es complejidad alta con valor bajo.

## Decisión

- El Service Worker cachea el **shell de la app + guías publicadas**
  (JSON + imágenes) tras la primera carga.
- El **chat y los eventos requieren red** — sin cola offline de mensajes en
  el MVP.

## Consecuencias

Si no hay red, la guía cacheada sigue funcionando — que es lo esencial. La
cola offline de eventos/chat queda diferida hasta que los datos muestren
pérdida real de eventos (plan §9).
