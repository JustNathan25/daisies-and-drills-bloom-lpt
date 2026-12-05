-- ============================================================================
-- Bloom Community (Text-Only Threads, Nested Replies, Daisy Likes & Reports)
-- Optimized for Supabase Free Tier with cursor pagination indexes & counter
-- triggers so feed loads stay tiny (~10-15 KB per page).
-- ============================================================================

create table if not exists public.community_posts (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  author_name text not null check (char_length(trim(author_name)) between 1 and 60),
  author_track text not null default 'Future LPT' check (char_length(author_track) <= 60),
  topic text not null check (topic in ('ProfEd', 'GenEd', 'Major', 'Drill Win')),
  body text not null check (char_length(trim(body)) between 1 and 600),
  quiz_title text check (quiz_title is null or char_length(quiz_title) <= 100),
  quiz_score_label text check (quiz_score_label is null or char_length(quiz_score_label) <= 40),
  likes_count integer not null default 0 check (likes_count >= 0),
  comments_count integer not null default 0 check (comments_count >= 0),
  created_at timestamptz not null default now()
);

create index if not exists idx_community_posts_created_at
  on public.community_posts (created_at desc);

create index if not exists idx_community_posts_topic_created_at
  on public.community_posts (topic, created_at desc);

create table if not exists public.community_comments (
  id uuid primary key default gen_random_uuid(),
  post_id uuid not null references public.community_posts(id) on delete cascade,
  parent_comment_id uuid references public.community_comments(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  author_name text not null check (char_length(trim(author_name)) between 1 and 60),
  body text not null check (char_length(trim(body)) between 1 and 400),
  likes_count integer not null default 0 check (likes_count >= 0),
  created_at timestamptz not null default now()
);

create index if not exists idx_community_comments_post_created
  on public.community_comments (post_id, created_at asc);

create table if not exists public.community_post_likes (
  post_id uuid not null references public.community_posts(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (post_id, user_id)
);

create table if not exists public.community_comment_likes (
  comment_id uuid not null references public.community_comments(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (comment_id, user_id)
);

create table if not exists public.community_reports (
  id uuid primary key default gen_random_uuid(),
  post_id uuid references public.community_posts(id) on delete cascade,
  comment_id uuid references public.community_comments(id) on delete cascade,
  reporter_id uuid not null references auth.users(id) on delete cascade,
  reason text not null check (char_length(trim(reason)) between 1 and 200),
  created_at timestamptz not null default now()
);

-- ============================================================================
-- Automatic Counter Triggers (avoids costly COUNT(*) queries on Free Tier)
-- ============================================================================

create or replace function public.handle_community_post_like_delta()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if (tg_op = 'INSERT') then
    update public.community_posts
       set likes_count = likes_count + 1
     where id = new.post_id;
    return new;
  elsif (tg_op = 'DELETE') then
    update public.community_posts
       set likes_count = greatest(0, likes_count - 1)
     where id = old.post_id;
    return old;
  end if;
  return null;
end;
$$;

drop trigger if exists trg_community_post_likes_delta on public.community_post_likes;
create trigger trg_community_post_likes_delta
  after insert or delete on public.community_post_likes
  for each row execute function public.handle_community_post_like_delta();

create or replace function public.handle_community_comment_like_delta()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if (tg_op = 'INSERT') then
    update public.community_comments
       set likes_count = likes_count + 1
     where id = new.comment_id;
    return new;
  elsif (tg_op = 'DELETE') then
    update public.community_comments
       set likes_count = greatest(0, likes_count - 1)
     where id = old.comment_id;
    return old;
  end if;
  return null;
end;
$$;

drop trigger if exists trg_community_comment_likes_delta on public.community_comment_likes;
create trigger trg_community_comment_likes_delta
  after insert or delete on public.community_comment_likes
  for each row execute function public.handle_community_comment_like_delta();

create or replace function public.handle_community_comments_count_delta()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if (tg_op = 'INSERT') then
    update public.community_posts
       set comments_count = comments_count + 1
     where id = new.post_id;
    return new;
  elsif (tg_op = 'DELETE') then
    update public.community_posts
       set comments_count = greatest(0, comments_count - 1)
     where id = old.post_id;
    return old;
  end if;
  return null;
end;
$$;

drop trigger if exists trg_community_comments_count_delta on public.community_comments;
create trigger trg_community_comments_count_delta
  after insert or delete on public.community_comments
  for each row execute function public.handle_community_comments_count_delta();

-- ============================================================================
-- Row-Level Security (RLS)
-- ============================================================================

alter table public.community_posts enable row level security;
alter table public.community_comments enable row level security;
alter table public.community_post_likes enable row level security;
alter table public.community_comment_likes enable row level security;
alter table public.community_reports enable row level security;

-- Posts: anyone signed in (or anon read-only preview) can read; authenticated users create/delete own
drop policy if exists "community_posts_select" on public.community_posts;
create policy "community_posts_select"
  on public.community_posts for select
  using (true);

drop policy if exists "community_posts_insert_own" on public.community_posts;
create policy "community_posts_insert_own"
  on public.community_posts for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "community_posts_delete_own" on public.community_posts;
create policy "community_posts_delete_own"
  on public.community_posts for delete
  to authenticated
  using (auth.uid() = user_id);

-- Comments: readable by all; authenticated users create/delete own
drop policy if exists "community_comments_select" on public.community_comments;
create policy "community_comments_select"
  on public.community_comments for select
  using (true);

drop policy if exists "community_comments_insert_own" on public.community_comments;
create policy "community_comments_insert_own"
  on public.community_comments for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "community_comments_delete_own" on public.community_comments;
create policy "community_comments_delete_own"
  on public.community_comments for delete
  to authenticated
  using (auth.uid() = user_id);

-- Post likes: users read own likes & insert/delete own likes
drop policy if exists "community_post_likes_select_own" on public.community_post_likes;
create policy "community_post_likes_select_own"
  on public.community_post_likes for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "community_post_likes_insert_own" on public.community_post_likes;
create policy "community_post_likes_insert_own"
  on public.community_post_likes for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "community_post_likes_delete_own" on public.community_post_likes;
create policy "community_post_likes_delete_own"
  on public.community_post_likes for delete
  to authenticated
  using (auth.uid() = user_id);

-- Comment likes: users read own likes & insert/delete own likes
drop policy if exists "community_comment_likes_select_own" on public.community_comment_likes;
create policy "community_comment_likes_select_own"
  on public.community_comment_likes for select
  to authenticated
  using (auth.uid() = user_id);

drop policy if exists "community_comment_likes_insert_own" on public.community_comment_likes;
create policy "community_comment_likes_insert_own"
  on public.community_comment_likes for insert
  to authenticated
  with check (auth.uid() = user_id);

drop policy if exists "community_comment_likes_delete_own" on public.community_comment_likes;
create policy "community_comment_likes_delete_own"
  on public.community_comment_likes for delete
  to authenticated
  using (auth.uid() = user_id);

-- Reports: insert-only by authenticated users
drop policy if exists "community_reports_insert_own" on public.community_reports;
create policy "community_reports_insert_own"
  on public.community_reports for insert
  to authenticated
  with check (auth.uid() = reporter_id);
