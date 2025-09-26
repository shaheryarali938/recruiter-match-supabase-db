-- Enable RLS and define per-table tenant & role policies

-- Organizations: users can read orgs they belong to; only owners/admins can update
alter table public.organizations enable row level security;
create policy if not exists orgs_select on public.organizations
  for select using (public.is_org_member(id));
create policy if not exists orgs_update on public.organizations
  for update using (public.has_org_role(id, array['owner','admin']::public.org_role[]));
create policy if not exists orgs_insert on public.organizations
  for insert with check (true); -- allow creation; app should add creator as owner
create policy if not exists orgs_delete on public.organizations
  for delete using (public.has_org_role(id, array['owner']::public.org_role[]));

-- Org memberships: members can read; owners/admins manage
alter table public.org_memberships enable row level security;
create policy if not exists org_memberships_select on public.org_memberships
  for select using (public.is_org_member(org_id));
create policy if not exists org_memberships_modify on public.org_memberships
  for all using (public.has_org_role(org_id, array['owner','admin']::public.org_role[]))
  with check (public.has_org_role(org_id, array['owner','admin']::public.org_role[]));

-- Profiles: user can read own; org members can read colleagues linked via membership
alter table public.profiles enable row level security;
create policy if not exists profiles_self on public.profiles
  for select using (user_id = auth.uid());
create policy if not exists profiles_org on public.profiles
  for select using (exists (
    select 1 from public.org_memberships m1
    join public.org_memberships m2 on m2.org_id = m1.org_id
    where m1.user_id = auth.uid() and m2.user_id = user_id
  ));
create policy if not exists profiles_upd_self on public.profiles
  for update using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Subscriptions: readable by org members, updatable by owner/admin
alter table public.subscriptions enable row level security;
create policy if not exists subs_select on public.subscriptions
  for select using (public.is_org_member(org_id));
create policy if not exists subs_modify on public.subscriptions
  for all using (public.has_org_role(org_id, array['owner','admin']::public.org_role[]))
  with check (public.has_org_role(org_id, array['owner','admin']::public.org_role[]));

-- Jobs
alter table public.jobs enable row level security;
create policy if not exists jobs_select on public.jobs
  for select using (public.is_org_member(org_id));
create policy if not exists jobs_insert on public.jobs
  for insert with check (public.has_org_role(org_id, array['owner','admin','recruiter']::public.org_role[]));
create policy if not exists jobs_modify on public.jobs
  for update using (public.has_org_role(org_id, array['owner','admin','recruiter']::public.org_role[]))
  with check (public.has_org_role(org_id, array['owner','admin','recruiter']::public.org_role[]));
create policy if not exists jobs_delete on public.jobs
  for delete using (public.has_org_role(org_id, array['owner','admin']::public.org_role[]));

-- Candidates
alter table public.candidates enable row level security;
create policy if not exists candidates_select on public.candidates
  for select using (public.is_org_member(org_id));
create policy if not exists candidates_cud on public.candidates
  for all using (public.has_org_role(org_id, array['owner','admin','recruiter']::public.org_role[]))
  with check (public.has_org_role(org_id, array['owner','admin','recruiter']::public.org_role[]));

-- Candidate files
alter table public.candidate_files enable row level security;
create policy if not exists cfiles_select on public.candidate_files
  for select using (public.is_org_member(org_id));
create policy if not exists cfiles_cud on public.candidate_files
  for all using (public.has_org_role(org_id, array['owner','admin','recruiter']::public.org_role[]))
  with check (public.has_org_role(org_id, array['owner','admin','recruiter']::public.org_role[]));

-- Processing tasks
alter table public.processing_tasks enable row level security;
create policy if not exists tasks_select on public.processing_tasks
  for select using (public.is_org_member(org_id));
create policy if not exists tasks_cud on public.processing_tasks
  for all using (public.has_org_role(org_id, array['owner','admin']::public.org_role[]))
  with check (public.has_org_role(org_id, array['owner','admin']::public.org_role[]));

-- Matches
alter table public.matches enable row level security;
create policy if not exists matches_select on public.matches
  for select using (public.is_org_member(org_id));
create policy if not exists matches_insert on public.matches
  for insert with check (public.has_org_role(org_id, array['owner','admin','recruiter']::public.org_role[]));
create policy if not exists matches_update on public.matches
  for update using (public.has_org_role(org_id, array['owner','admin','recruiter']::public.org_role[]))
  with check (public.has_org_role(org_id, array['owner','admin','recruiter']::public.org_role[]));
create policy if not exists matches_delete on public.matches
  for delete using (public.has_org_role(org_id, array['owner','admin']::public.org_role[]));

-- Notes
alter table public.notes enable row level security;
create policy if not exists notes_select on public.notes
  for select using (public.is_org_member(org_id));
create policy if not exists notes_cud on public.notes
  for all using (public.has_org_role(org_id, array['owner','admin','recruiter']::public.org_role[]))
  with check (public.has_org_role(org_id, array['owner','admin','recruiter']::public.org_role[]));

-- Audit logs (readable by admins; append-only by server role)
alter table public.audit_logs enable row level security;
create policy if not exists audit_select on public.audit_logs
  for select using (public.has_org_role(org_id, array['owner','admin']::public.org_role[]));
create policy if not exists audit_insert on public.audit_logs
  for insert with check (
    public.has_org_role(org_id, array['owner','admin','recruiter']::public.org_role[])
  );

-- API keys (owner/admin only)
alter table public.api_keys enable row level security;
create policy if not exists apikeys_select on public.api_keys
  for select using (public.has_org_role(org_id, array['owner','admin']::public.org_role[]));
create policy if not exists apikeys_modify on public.api_keys
  for all using (public.has_org_role(org_id, array['owner','admin']::public.org_role[]))
  with check (public.has_org_role(org_id, array['owner','admin']::public.org_role[]));

-- Skills and bridges
alter table public.skills enable row level security;
create policy if not exists skills_select on public.skills for select using (true);
create policy if not exists skills_modify on public.skills
  for all using (auth.role() = 'service_role') with check (auth.role() = 'service_role');

alter table public.candidate_skills enable row level security;
create policy if not exists cskills_select on public.candidate_skills
  for select using (exists (
    select 1 from public.candidates c where c.id = candidate_id and public.is_org_member(c.org_id)
  ));
create policy if not exists cskills_modify on public.candidate_skills
  for all using (exists (
    select 1 from public.candidates c where c.id = candidate_id and public.has_org_role(c.org_id, array['owner','admin','recruiter']::public.org_role[])
  )) with check (exists (
    select 1 from public.candidates c where c.id = candidate_id and public.has_org_role(c.org_id, array['owner','admin','recruiter']::public.org_role[])
  ));

alter table public.job_skills enable row level security;
create policy if not exists jskills_select on public.job_skills
  for select using (exists (
    select 1 from public.jobs j where j.id = job_id and public.is_org_member(j.org_id)
  ));
create policy if not exists jskills_modify on public.job_skills
  for all using (exists (
    select 1 from public.jobs j where j.id = job_id and public.has_org_role(j.org_id, array['owner','admin','recruiter']::public.org_role[])
  )) with check (exists (
    select 1 from public.jobs j where j.id = job_id and public.has_org_role(j.org_id, array['owner','admin','recruiter']::public.org_role[])
  ));

-- Embeddings (readable within org; insert/update by service role or admins)
alter table public.embeddings enable row level security;
create policy if not exists embeddings_select on public.embeddings
  for select using (public.is_org_member(org_id));
create policy if not exists embeddings_modify on public.embeddings
  for all using (
    public.has_org_role(org_id, array['owner','admin']::public.org_role[]) or auth.role() = 'service_role'
  ) with check (
    public.has_org_role(org_id, array['owner','admin']::public.org_role[]) or auth.role() = 'service_role'
  );
