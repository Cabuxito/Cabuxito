# ADR-0002: Auth sin fricción y sin contraseñas para el senior

**Estado:** aceptada · **Fecha:** 2026-07-19

## Contexto

El usuario final es un senior con poca soltura digital. Una pantalla de login
tradicional (email + contraseña) es una barrera que mata el producto.

## Decisión

- El **helper** se registra con magic link (Supabase Auth).
- El **senior** entra con un **PIN de 4 dígitos** que el helper configura,
  ligado al dispositivo (token persistente tras el primer login).
- El senior nunca ve una pantalla de login tradicional.
- **MitID-login: explícitamente descartado.**

En el modelo de datos: `users.auth_user_id` es null para seniors (no tienen
cuenta Supabase Auth); `users.pin_hash` guarda el PIN hasheado.

## Consecuencias

El API gestiona los tokens de dispositivo de los seniors; Supabase Auth solo
cubre helper/admin. La seguridad del senior descansa en el binding al
dispositivo, aceptable para el nivel de riesgo (no hay datos sensibles ni
operaciones de dinero en la app).
