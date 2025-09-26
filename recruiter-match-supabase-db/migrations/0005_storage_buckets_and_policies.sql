-- Buckets for private files
select storage.create_bucket('resumes', public => false);
select storage.create_bucket('exports', public => false);

-- Storage policies use path convention: "{org_id}/{candidate_id}/filename.pdf"
-- Allow authenticated members of an org to read/write only their org paths.

-- READ access to org members
create policy if not exists "Resumes read by org members"
  on storage.objects for select
  using (
    bucket_id = 'resumes'
    and auth.role() = 'authenticated'
    and public.is_org_member(public.org_id_from_path(name))
  );

-- WRITE (insert) by org members
create policy if not exists "Resumes insert by org members"
  on storage.objects for insert
  with check (
    bucket_id = 'resumes'
    and auth.role() = 'authenticated'
    and public.is_org_member(public.org_id_from_path(name))
  );

-- UPDATE/DELETE by org members
create policy if not exists "Resumes update by org members"
  on storage.objects for update
  using (
    bucket_id = 'resumes'
    and auth.role() = 'authenticated'
    and public.is_org_member(public.org_id_from_path(name))
  );

create policy if not exists "Resumes delete by org members"
  on storage.objects for delete
  using (
    bucket_id = 'resumes'
    and auth.role() = 'authenticated'
    and public.is_org_member(public.org_id_from_path(name))
  );

-- (Duplicate similar policies for 'exports' if needed.)
