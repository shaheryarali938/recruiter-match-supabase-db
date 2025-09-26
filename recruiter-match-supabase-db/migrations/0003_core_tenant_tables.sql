-- Core tenant-scoped tables (all rows carry org_id)

-- Billing & plans (minimal; integrate with Stripe/Braintree in app code)
create type if not exists public.plan_tier as enum('free','team','business');
create table if not exists public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  provider text not null default 'stripe',
  external_customer_id text,
  external_subscription_id text,
  plan public.plan_tier not null default 'free',
  seats int not null default 5,
  status text not null default 'active',
  renews_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger if not exists trg_subscriptions_touch
before update on public.subscriptions
for each row execute function public.touch_updated_at();

-- Jobs posted by recruiters (per org)
create table if not exists public.jobs (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  title text not null,
  description text not null,
  location text,
  department text,
  salary_range text,
  status text not null default 'open', -- open|paused|closed
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger if not exists trg_jobs_touch
before update on public.jobs
for each row execute function public.touch_updated_at();

-- Candidates & CVs
create type if not exists public.file_kind as enum('resume','cover_letter','portfolio');

create table if not exists public.candidates (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  full_name text not null,
  email citext,
  phone text,
  location text,
  linkedin_url text,
  website_url text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger if not exists trg_candidates_touch
before update on public.candidates
for each row execute function public.touch_updated_at();

-- Candidate files are stored in Storage; we mirror metadata here
create table if not exists public.candidate_files (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  candidate_id uuid not null references public.candidates(id) on delete cascade,
  kind public.file_kind not null default 'resume',
  storage_path text not null, -- e.g. "{org_id}/{candidate_id}/resume.pdf"
  mime_type text,
  size_bytes bigint,
  uploaded_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);

-- AI processing tasks (for ingestion, parsing, embedding, matching, summaries)
create type if not exists public.task_kind as enum('parse_cv','embed_text','match_job','summary');
create type if not exists public.task_status as enum('queued','running','succeeded','failed');
create table if not exists public.processing_tasks (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  job_id uuid references public.jobs(id) on delete set null,
  candidate_id uuid references public.candidates(id) on delete set null,
  kind public.task_kind not null,
  status public.task_status not null default 'queued',
  input jsonb,
  output jsonb,
  error text,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger if not exists trg_processing_tasks_touch
before update on public.processing_tasks
for each row execute function public.touch_updated_at();

-- Matching results (candidate ↔ job with score & AI rationale)
create type if not exists public.match_status as enum('pending','reviewed','shortlisted','rejected');
create table if not exists public.matches (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  job_id uuid not null references public.jobs(id) on delete cascade,
  candidate_id uuid not null references public.candidates(id) on delete cascade,
  score numeric(5,2) not null check (score >= 0 and score <= 100),
  rationale jsonb,         -- structured reasons/criteria
  summary text,            -- AI-generated summary for the recruiter
  status public.match_status not null default 'pending',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (job_id, candidate_id)
);
create trigger if not exists trg_matches_touch
before update on public.matches
for each row execute function public.touch_updated_at();

-- Recruiter notes & audit logs
create table if not exists public.notes (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  author_id uuid not null references auth.users(id),
  candidate_id uuid references public.candidates(id) on delete cascade,
  job_id uuid references public.jobs(id) on delete cascade,
  body text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  actor_id uuid references auth.users(id),
  action text not null, -- e.g., "MATCH_REVIEWED"
  entity text,          -- e.g., "match:{id}", "candidate:{id}"
  meta jsonb,
  created_at timestamptz not null default now()
);

-- API keys for programmatic access (hashed at rest)
create table if not exists public.api_keys (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  name text not null,
  hash text not null, -- store hash only; never raw token
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now(),
  last_used_at timestamptz
);
