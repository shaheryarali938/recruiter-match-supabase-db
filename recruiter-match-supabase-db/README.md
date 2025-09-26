# RecruiterMatch SaaS — Supabase Database-as-Code

This repo contains database migrations, seed data, and RLS policies for a multi-tenant recruitment matching SaaS.

## Prereqs
- Supabase CLI installed
- Project linked to your Supabase instance

## Quickstart
```bash
supabase start               # local dev stack
supabase db reset            # apply migrations + seed locally
supabase db push             # push migrations to remote project
```

## Environment prep
- Create auth users for your team (via Supabase Dashboard or Auth API) and note their `auth.users.id`.
- Update `/seed/000_seed_sample_data.sql` with real user IDs.

## Security model
- **Tenant isolation**: every row carries `org_id`; RLS validates membership via helper functions.
- **Least privilege**: role enum `owner|admin|recruiter|viewer` gates CUD.
- **Private storage**: bucket names are private; path prefix `{org_id}/...` enforced by policies.
- **API keys**: only **hashes** are stored. Generate tokens app-side, display once, hash with a strong algorithm (e.g., bcrypt/argon2). Never store raw keys.
- **Embeddings**: stored with pgvector; access limited to org members; write by admins or service role.
- **Audit logs**: append-only usage; prefer writes via service role to avoid tampering.

## Copilot prompts
- “Generate a migration adding `pipeline_runs` linked to `processing_tasks` with RLS for org admins.”
- “Write an RPC to compute match scores using skill overlap + embedding cosine similarity.”
- “Suggest indexes for dashboard queries: matches by job sorted by score, filter by status.”

## Next steps
- Integrate Stripe for seat-based billing using `subscriptions`.
- Implement workers for `processing_tasks` (parse → embed → match → summarize).
- Add RPCs for secured operations (e.g., `rpc.submit_cv_upload(job_id, file_path)` validates path prefix).
- Add soft-delete columns if you need recoverability (`deleted_at`).
