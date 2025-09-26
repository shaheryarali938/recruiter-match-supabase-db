-- Centralized security helpers for multi-tenant RLS

-- Users live in auth.users. We store lightweight profile info and link by user_id.
create table if not exists public.profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.touch_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at := now();
  return new;
end;$$;

-- Organizations (tenants) and roles
create type if not exists public.org_role as enum ('owner','admin','recruiter','viewer');

create table if not exists public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug citext unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger if not exists trg_organizations_touch
before update on public.organizations
for each row execute function public.touch_updated_at();

create table if not exists public.org_memberships (
  org_id uuid not null references public.organizations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role public.org_role not null default 'viewer',
  invited_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  primary key (org_id, user_id)
);
create trigger if not exists trg_org_memberships_touch
before update on public.org_memberships
for each row execute function public.touch_updated_at();

-- Helper to check if current user is member of an org
create or replace function public.is_org_member(p_org uuid)
returns boolean language sql stable as $$
  select exists (
    select 1 from public.org_memberships m
    where m.org_id = p_org and m.user_id = auth.uid()
  );
$$;

-- Helper to check if current user has any of the roles in an org
create or replace function public.has_org_role(p_org uuid, roles public.org_role[])
returns boolean language sql stable as $$
  select exists (
    select 1 from public.org_memberships m
    where m.org_id = p_org and m.user_id = auth.uid() and m.role = any(roles)
  );
$$;

-- Extract org_id from a storage path "orgId/whatever/…"
create or replace function public.org_id_from_path(p_name text)
returns uuid language sql immutable as $$
  select nullif(split_part(p_name, '/', 1), '')::uuid;
$$;
