-- Migration 010: Explicit onboarding_completed flag for post-login Profile Setup flow
alter table public.profiles
  add column if not exists onboarding_completed boolean not null default false;
