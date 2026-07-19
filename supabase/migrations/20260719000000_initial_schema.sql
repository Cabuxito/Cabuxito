-- Esquema inicial: 8 tablas, ninguna más hasta que duela.
-- Multi-tenant por columna tenant_id + Row Level Security.
-- El backend accede con service_role (salta RLS); las políticas cubren el
-- acceso directo desde cliente con el anon/authenticated key.

-- =============================================================
-- tenants: kommune o "b2c"; branding white-label en jsonb.
-- =============================================================
create table public.tenants (
    id          uuid primary key default gen_random_uuid(),
    slug        text not null unique,
    name        text not null,
    kind        text not null check (kind in ('kommune', 'b2c')),
    branding    jsonb not null default '{}'::jsonb,
    created_at  timestamptz not null default now()
);

-- =============================================================
-- users: senior | helper | admin. El senior se vincula a su helper.
-- Datos mínimos: nombre de pila y poco más.
-- auth_user_id es null para seniors (entran con PIN + token de
-- dispositivo, nunca con login tradicional — ver ADR-0002).
-- =============================================================
create table public.users (
    id            uuid primary key default gen_random_uuid(),
    tenant_id     uuid not null references public.tenants (id),
    auth_user_id  uuid unique references auth.users (id) on delete set null,
    role          text not null check (role in ('senior', 'helper', 'admin')),
    display_name  text not null,
    helper_id     uuid references public.users (id),
    pin_hash      text,
    created_at    timestamptz not null default now(),
    -- solo los seniors tienen helper y PIN
    constraint senior_only_helper check (role = 'senior' or helper_id is null),
    constraint senior_only_pin    check (role = 'senior' or pin_hash is null)
);

create index users_tenant_idx on public.users (tenant_id);
create index users_helper_idx on public.users (helper_id) where helper_id is not null;

-- =============================================================
-- guides: título, tema, estado, caducidad de capturas, versión.
-- =============================================================
create table public.guides (
    id           uuid primary key default gen_random_uuid(),
    tenant_id    uuid not null references public.tenants (id),
    title        text not null,
    topic        text not null,
    status       text not null default 'draft' check (status in ('draft', 'published')),
    valid_until  date,
    version      int not null default 1,
    created_at   timestamptz not null default now(),
    updated_at   timestamptz not null default now()
);

create index guides_tenant_status_idx on public.guides (tenant_id, status);

-- =============================================================
-- guide_steps: orden, texto (máx. ~2 frases), imagen en storage,
-- anotaciones (flechas/círculos sobre la captura) en jsonb.
-- =============================================================
create table public.guide_steps (
    id           uuid primary key default gen_random_uuid(),
    guide_id     uuid not null references public.guides (id) on delete cascade,
    position     int not null,
    text         text not null,
    image_path   text,
    annotations  jsonb not null default '[]'::jsonb,
    constraint guide_steps_unique_position unique (guide_id, position)
);

-- =============================================================
-- chat_sessions / chat_messages: vinculadas opcionalmente a
-- guía+paso (contexto). Retención corta: un job borra sesiones
-- con más de 30 días (se añadirá cuando exista el chat, Sprint 4).
-- =============================================================
create table public.chat_sessions (
    id          uuid primary key default gen_random_uuid(),
    tenant_id   uuid not null references public.tenants (id),
    user_id     uuid not null references public.users (id),
    guide_id    uuid references public.guides (id) on delete set null,
    step_id     uuid references public.guide_steps (id) on delete set null,
    started_at  timestamptz not null default now()
);

create index chat_sessions_tenant_idx on public.chat_sessions (tenant_id, started_at);

create table public.chat_messages (
    id          uuid primary key default gen_random_uuid(),
    session_id  uuid not null references public.chat_sessions (id) on delete cascade,
    sender      text not null check (sender in ('user', 'assistant', 'system')),
    content     text not null,
    created_at  timestamptz not null default now()
);

create index chat_messages_session_idx on public.chat_messages (session_id, created_at);

-- =============================================================
-- events: analytics propio. Una tabla, no una plataforma.
-- =============================================================
create table public.events (
    id          bigint generated always as identity primary key,
    tenant_id   uuid not null references public.tenants (id),
    user_id     uuid references public.users (id) on delete set null,
    type        text not null check (type in (
                    'guide_started',
                    'step_failed',
                    'guide_completed',
                    'chat_opened',
                    'escalated_to_human'
                )),
    guide_id    uuid references public.guides (id) on delete set null,
    step_id     uuid references public.guide_steps (id) on delete set null,
    payload     jsonb not null default '{}'::jsonb,
    created_at  timestamptz not null default now()
);

create index events_tenant_type_idx on public.events (tenant_id, type, created_at);

-- =============================================================
-- escalations: cola simple para el soporte humano.
-- =============================================================
create table public.escalations (
    id           uuid primary key default gen_random_uuid(),
    tenant_id    uuid not null references public.tenants (id),
    user_id      uuid not null references public.users (id),
    guide_id     uuid references public.guides (id) on delete set null,
    reason       text not null,
    status       text not null default 'open' check (status in ('open', 'in_progress', 'resolved')),
    created_at   timestamptz not null default now(),
    resolved_at  timestamptz
);

create index escalations_tenant_status_idx on public.escalations (tenant_id, status);

-- =============================================================
-- Row Level Security
-- =============================================================
-- El tenant del usuario autenticado se resuelve desde su fila en users.
create or replace function public.current_tenant_id()
returns uuid
language sql
stable
security definer
set search_path = public
as $$
    select tenant_id from public.users where auth_user_id = auth.uid()
$$;

alter table public.tenants       enable row level security;
alter table public.users         enable row level security;
alter table public.guides        enable row level security;
alter table public.guide_steps   enable row level security;
alter table public.chat_sessions enable row level security;
alter table public.chat_messages enable row level security;
alter table public.events        enable row level security;
alter table public.escalations   enable row level security;

-- Lectura del propio tenant. La escritura pasa siempre por el API
-- (service_role); no hay políticas de insert/update/delete para clientes.
create policy tenants_select on public.tenants
    for select to authenticated
    using (id = public.current_tenant_id());

create policy users_select on public.users
    for select to authenticated
    using (tenant_id = public.current_tenant_id());

create policy guides_select on public.guides
    for select to authenticated
    using (tenant_id = public.current_tenant_id());

create policy guide_steps_select on public.guide_steps
    for select to authenticated
    using (exists (
        select 1 from public.guides g
        where g.id = guide_id and g.tenant_id = public.current_tenant_id()
    ));

create policy chat_sessions_select on public.chat_sessions
    for select to authenticated
    using (tenant_id = public.current_tenant_id());

create policy chat_messages_select on public.chat_messages
    for select to authenticated
    using (exists (
        select 1 from public.chat_sessions s
        where s.id = session_id and s.tenant_id = public.current_tenant_id()
    ));

create policy events_select on public.events
    for select to authenticated
    using (tenant_id = public.current_tenant_id());

create policy escalations_select on public.escalations
    for select to authenticated
    using (tenant_id = public.current_tenant_id());
