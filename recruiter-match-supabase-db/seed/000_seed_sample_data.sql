-- Create a sample org for Shaheryar and a demo user mapping
insert into public.organizations (id, name, slug)
values
  ('11111111-1111-1111-1111-111111111111', 'Shaheryar Recruiting', 'shaheryar')
on conflict do nothing;

-- NOTE: Replace the UUIDs below with real auth.users ids in your environment.
-- You can also convert this to a SQL function that looks up by email at seed time.
insert into public.org_memberships (org_id, user_id, role)
values
  ('11111111-1111-1111-1111-111111111111', '22222222-2222-2222-2222-222222222222', 'owner')
on conflict do nothing;

insert into public.subscriptions (org_id, plan, seats, status)
values ('11111111-1111-1111-1111-111111111111', 'team', 10, 'active')
on conflict do nothing;

-- Seed a job
insert into public.jobs (id, org_id, title, description, location, department, salary_range, created_by)
values (
  'aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa',
  '11111111-1111-1111-1111-111111111111',
  'Senior Backend Engineer',
  'We are looking for a Senior Backend Engineer with PostgreSQL, Node.js, and AI integration experience.',
  'Karachi', 'Engineering', 'PKR 800k–1.2M', '22222222-2222-2222-2222-222222222222'
) on conflict do nothing;

-- Seed candidates
insert into public.candidates (id, org_id, full_name, email, location, linkedin_url)
values
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', '11111111-1111-1111-1111-111111111111', 'Aisha Khan', 'aisha@example.com', 'Lahore', 'https://linkedin.com/in/aishak'),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc', '11111111-1111-1111-1111-111111111111', 'Omar Siddiqui', 'omar@example.com', 'Karachi', 'https://linkedin.com/in/omars')
on conflict do nothing;

-- Skills
insert into public.skills (id, name) values
  ('d1111111-1111-1111-1111-111111111111','PostgreSQL'),
  ('d2222222-2222-2222-2222-222222222222','Node.js'),
  ('d3333333-3333-3333-3333-333333333333','AI/ML'),
  ('d4444444-4444-4444-4444-444444444444','TypeScript')
on conflict do nothing;

insert into public.candidate_skills (candidate_id, skill_id, weight) values
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb','d1111111-1111-1111-1111-111111111111', 1.0),
  ('bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb','d2222222-2222-2222-2222-222222222222', 0.8),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc','d1111111-1111-1111-1111-111111111111', 0.7),
  ('cccccccc-cccc-cccc-cccc-cccccccccccc','d3333333-3333-3333-3333-333333333333', 0.9)
  on conflict do nothing;

insert into public.job_skills (job_id, skill_id, importance) values
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa','d1111111-1111-1111-1111-111111111111', 1.0),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa','d2222222-2222-2222-2222-222222222222', 0.9),
  ('aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa','d3333333-3333-3333-3333-333333333333', 0.6)
  on conflict do nothing;

-- Seed a couple of matches (scores and AI fields)
insert into public.matches (org_id, job_id, candidate_id, score, rationale, summary, status)
values
  ('11111111-1111-1111-1111-111111111111','aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa','bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb', 89.5,
   '{"top_skills":["PostgreSQL","Node.js"],"years_experience":6}'::jsonb,
   'Aisha has strong PostgreSQL and Node.js experience, plus exposure to ML tooling.', 'shortlisted'),
  ('11111111-1111-1111-1111-111111111111','aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa','cccccccc-cccc-cccc-cccc-cccccccccccc', 78.0,
   '{"top_skills":["AI/ML","PostgreSQL"],"years_experience":5}'::jsonb,
   'Omar is strong on AI/ML and comfortable with PostgreSQL; would benefit from more Node.js depth.', 'pending')
  on conflict do nothing;
