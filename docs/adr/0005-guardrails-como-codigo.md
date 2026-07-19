# ADR-0005: Guardrails como código, no como prompt

**Estado:** aceptada · **Fecha:** 2026-07-19

## Contexto

El público es especialmente vulnerable a estafas. Confiar solo en el system
prompt para bloquear temas peligrosos no es suficiente.

## Decisión

- **System prompt:** tono paciente, frases cortas, una instrucción por
  mensaje, nunca pedir códigos/contraseñas, nunca aconsejar sobre dinero.
- **Filtro server-side pre-Claude:** temas bancarios/legales/dinero →
  respuesta fija con derivación al humano o al banco. El filtro es código
  testeable con unit tests, no una instrucción en el prompt.
- El botón **"hablar con una persona" es visible en todo momento** — la IA
  nunca es un callejón sin salida.

## Consecuencias

El filtro de guardrails es de las pocas piezas con cobertura de unit tests
obligatoria (estrategia de testing, plan §6). Ningún cambio de prompt se
despliega sin pasar el set de evaluación.
