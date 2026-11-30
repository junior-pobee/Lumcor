create table if not exists public.opportunities (
 id uuid primary key default gen_random_uuid(),
 title text not null check (length(trim(title)) between 3 and 200),
 summary text not null default '',
 description text not null default '',
 category text not null,
 opportunity_type text not null default 'Other',
 organization text,
 country text,
 eligibility text,
 deadline date,
 application_url text,
 source_url text,
 status text not null default 'active' check(status in ('active','closed','draft')),
 featured boolean not null default false,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
create table if not exists public.saved_opportunities (
 user_id uuid not null references auth.users(id) on delete cascade,
 opportunity_id uuid not null references public.opportunities(id) on delete cascade,
 saved_at timestamptz not null default now(),
 primary key(user_id,opportunity_id)
);
create table if not exists public.recent_opportunities (
 user_id uuid not null references auth.users(id) on delete cascade,
 opportunity_id uuid not null references public.opportunities(id) on delete cascade,
 viewed_at timestamptz not null default now(),
 primary key(user_id,opportunity_id)
);
create table if not exists public.user_preferences (
 user_id uuid primary key references auth.users(id) on delete cascade,
 preferred_categories text[] not null default '{}',
 preferred_countries text[] not null default '{}',
 updated_at timestamptz not null default now()
);
alter table public.opportunities enable row level security;
alter table public.saved_opportunities enable row level security;
alter table public.recent_opportunities enable row level security;
alter table public.user_preferences enable row level security;
drop policy if exists opportunities_public_read on public.opportunities;
create policy opportunities_public_read on public.opportunities for select to anon, authenticated using (status='active');
drop policy if exists saved_opportunities_owner on public.saved_opportunities;
create policy saved_opportunities_owner on public.saved_opportunities for all to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
drop policy if exists recent_opportunities_owner on public.recent_opportunities;
create policy recent_opportunities_owner on public.recent_opportunities for all to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
drop policy if exists user_preferences_owner on public.user_preferences;
create policy user_preferences_owner on public.user_preferences for all to authenticated using ((select auth.uid())=user_id) with check ((select auth.uid())=user_id);
grant select on public.opportunities to anon, authenticated;
grant select,insert,update,delete on public.saved_opportunities, public.recent_opportunities, public.user_preferences to authenticated;