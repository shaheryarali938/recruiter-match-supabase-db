-- Enable extensions commonly used by Supabase
create extension if not exists pgcrypto;       -- gen_random_uuid()
create extension if not exists pg_trgm;        -- trigram text search
create extension if not exists citext;         -- case-insensitive text
create extension if not exists "uuid-ossp";    -- uuid_generate_v4() (optional)
create extension if not exists "vector";       -- pgvector for embeddings
