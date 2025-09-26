-- Optional: Skills taxonomy & extracted entities for richer matching

create table if not exists public.skills (
  id uuid primary key default gen_random_uuid(),
  name citext not null unique,
  created_at timestamptz not null default now()
);

-- Many-to-many candidate skills
create table if not exists public.candidate_skills (
  candidate_id uuid not null references public.candidates(id) on delete cascade,
  skill_id uuid not null references public.skills(id) on delete cascade,
  weight numeric(4,2) default 1.0,
  primary key (candidate_id, skill_id)
);

-- Many-to-many job skills (requirements)
create table if not exists public.job_skills (
  job_id uuid not null references public.jobs(id) on delete cascade,
  skill_id uuid not null references public.skills(id) on delete cascade,
  importance numeric(4,2) default 1.0,
  primary key (job_id, skill_id)
);

-- Embeddings (text chunks for semantic search)
create table if not exists public.embeddings (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  source text not null,          -- 'candidate:resume:chunk', 'job:description:chunk'
  source_id uuid not null,       -- candidate_id or job_id
  chunk_index int not null,
  content text not null,
  embedding vector(1536),        -- adjust to your model dimension
  created_at timestamptz not null default now(),
  unique (org_id, source, source_id, chunk_index)
);
