-- Pragmatic indexes for performance & text search
create index if not exists idx_jobs_org on public.jobs(org_id);
create index if not exists idx_candidates_org on public.candidates(org_id);
create index if not exists idx_matches_job_score on public.matches(job_id, score desc);
create index if not exists idx_matches_org on public.matches(org_id);
create index if not exists idx_processing_tasks_org_status on public.processing_tasks(org_id, status);
create index if not exists idx_candidate_files_candidate on public.candidate_files(candidate_id);

-- Trigram search on names/emails
create index if not exists idx_candidates_name_trgm on public.candidates using gin (full_name gin_trgm_ops);
create index if not exists idx_candidates_email_trgm on public.candidates using gin (email gin_trgm_ops);

-- Embeddings vector index (adjust lists/ivf params to model size)
create index if not exists idx_embeddings_vector on public.embeddings using ivfflat (embedding vector_l2_ops) with (lists = 100);
create index if not exists idx_embeddings_org_source on public.embeddings(org_id, source, source_id);
