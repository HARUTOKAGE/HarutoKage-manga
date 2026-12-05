-- HarutoKage schema. Run in the Supabase SQL editor before starting the app.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null default 'reader',
  role text not null default 'user' check (role in ('user','admin')),
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.manga (
  id uuid primary key default gen_random_uuid(), slug text not null unique,
  title text not null, alternative_title text, description text not null default '',
  author text not null default '', artist text, cover_url text not null default '', banner_url text,
  type text not null default 'Manga' check(type in ('Manga','Manhwa','Manhua')),
  status text not null default 'Ongoing' check(status in ('Ongoing','Completed','Hiatus')),
  release_year integer, rating numeric(3,1) not null default 0 check(rating between 0 and 10),
  featured boolean not null default false, created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists public.genres (id uuid primary key default gen_random_uuid(), name text not null unique, slug text not null unique);
create table if not exists public.manga_genres (manga_id uuid references public.manga(id) on delete cascade, genre_id uuid references public.genres(id) on delete cascade, primary key(manga_id,genre_id));
create table if not exists public.chapters (
  id uuid primary key default gen_random_uuid(), manga_id uuid not null references public.manga(id) on delete cascade,
  chapter_number numeric(8,2) not null, title text, created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
  unique(manga_id,chapter_number)
);
create table if not exists public.chapter_pages (
  id uuid primary key default gen_random_uuid(), chapter_id uuid not null references public.chapters(id) on delete cascade,
  page_number integer not null check(page_number > 0), image_url text not null, created_at timestamptz not null default now(), unique(chapter_id,page_number)
);
create table if not exists public.favorites (user_id uuid references public.profiles(id) on delete cascade, manga_id uuid references public.manga(id) on delete cascade, created_at timestamptz not null default now(), primary key(user_id,manga_id));
create table if not exists public.reading_history (user_id uuid references public.profiles(id) on delete cascade, manga_id uuid references public.manga(id) on delete cascade, chapter_id uuid references public.chapters(id) on delete cascade, page_number integer not null default 1, updated_at timestamptz not null default now(), primary key(user_id,manga_id));
create table if not exists public.bookmarks (id uuid primary key default gen_random_uuid(), user_id uuid references public.profiles(id) on delete cascade, chapter_id uuid references public.chapters(id) on delete cascade, page_number integer not null default 1, created_at timestamptz not null default now(), unique(user_id,chapter_id,page_number));
create table if not exists public.comments (id uuid primary key default gen_random_uuid(), user_id uuid references public.profiles(id) on delete cascade, manga_id uuid references public.manga(id) on delete cascade, chapter_id uuid references public.chapters(id) on delete cascade, body text not null check(length(body) between 1 and 2000), created_at timestamptz not null default now());
create table if not exists public.ratings (user_id uuid references public.profiles(id) on delete cascade, manga_id uuid references public.manga(id) on delete cascade, score smallint not null check(score between 1 and 10), created_at timestamptz not null default now(), primary key(user_id,manga_id));
create table if not exists public.admin_activity (id uuid primary key default gen_random_uuid(), admin_id uuid references public.profiles(id) on delete set null, action text not null, entity text not null, entity_id uuid, created_at timestamptz not null default now());

create index if not exists manga_updated_idx on public.manga(updated_at desc);
create index if not exists manga_rating_idx on public.manga(rating desc);
create index if not exists manga_title_idx on public.manga using gin(to_tsvector('simple', coalesce(title,'') || ' ' || coalesce(alternative_title,'') || ' ' || coalesce(author,'')));
create index if not exists chapters_manga_number_idx on public.chapters(manga_id,chapter_number desc);
create index if not exists pages_chapter_order_idx on public.chapter_pages(chapter_id,page_number);
create index if not exists history_user_updated_idx on public.reading_history(user_id,updated_at desc);

create or replace function public.is_admin() returns boolean language sql stable security definer set search_path=public as $$ select exists(select 1 from public.profiles where id=auth.uid() and role='admin') $$;
create or replace function public.touch_updated_at() returns trigger language plpgsql as $$ begin new.updated_at=now(); return new; end $$;
drop trigger if exists manga_touch_updated_at on public.manga;
create trigger manga_touch_updated_at before update on public.manga for each row execute function public.touch_updated_at();
drop trigger if exists profiles_touch_updated_at on public.profiles;
create trigger profiles_touch_updated_at before update on public.profiles for each row execute function public.touch_updated_at();
create or replace function public.bump_manga_updated_at() returns trigger language plpgsql as $$ begin if tg_op='DELETE' then update public.manga set updated_at=now() where id=old.manga_id; return old; else update public.manga set updated_at=now() where id=new.manga_id; return new; end if; end $$;
drop trigger if exists chapter_bumps_manga on public.chapters;
create trigger chapter_bumps_manga after insert or update or delete on public.chapters for each row execute function public.bump_manga_updated_at();
create or replace function public.new_profile() returns trigger language plpgsql security definer set search_path=public as $$ begin insert into public.profiles(id,username) values(new.id,coalesce(new.raw_user_meta_data->>'username',split_part(new.email,'@',1))); return new; end $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute function public.new_profile();

alter table public.profiles enable row level security; alter table public.manga enable row level security; alter table public.genres enable row level security; alter table public.manga_genres enable row level security; alter table public.chapters enable row level security; alter table public.chapter_pages enable row level security; alter table public.favorites enable row level security; alter table public.reading_history enable row level security; alter table public.bookmarks enable row level security; alter table public.comments enable row level security; alter table public.ratings enable row level security; alter table public.admin_activity enable row level security;

create policy "Profiles readable by owner or admin" on public.profiles for select using(id=auth.uid() or public.is_admin());
create policy "Users update own profile" on public.profiles for update using(id=auth.uid()) with check(id=auth.uid() and role='user' or (id=auth.uid() and public.is_admin()));
create policy "Public manga read" on public.manga for select using(true);
create policy "Admin manage manga" on public.manga for all using(public.is_admin()) with check(public.is_admin());
create policy "Public genres read" on public.genres for select using(true);
create policy "Admin manage genres" on public.genres for all using(public.is_admin()) with check(public.is_admin());
create policy "Public manga genres read" on public.manga_genres for select using(true);
create policy "Admin manage manga genres" on public.manga_genres for all using(public.is_admin()) with check(public.is_admin());
create policy "Public chapters read" on public.chapters for select using(true);
create policy "Admin manage chapters" on public.chapters for all using(public.is_admin()) with check(public.is_admin());
create policy "Public chapter pages read" on public.chapter_pages for select using(true);
create policy "Admin manage chapter pages" on public.chapter_pages for all using(public.is_admin()) with check(public.is_admin());
create policy "Owner favorites" on public.favorites for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "Owner reading history" on public.reading_history for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "Owner bookmarks" on public.bookmarks for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "Public comments read" on public.comments for select using(true);
create policy "Users post own comments" on public.comments for insert with check(user_id=auth.uid());
create policy "Owner or admin delete comments" on public.comments for delete using(user_id=auth.uid() or public.is_admin());
create policy "Public ratings read" on public.ratings for select using(true);
create policy "Users manage own ratings" on public.ratings for all using(user_id=auth.uid()) with check(user_id=auth.uid());
create policy "Admin reads activity" on public.admin_activity for select using(public.is_admin());
create policy "Admin writes activity" on public.admin_activity for insert with check(public.is_admin());

insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types)
values('manga-media','manga-media',true,20971520,array['image/jpeg','image/png','image/webp','image/avif'])
on conflict(id) do update set public=true,file_size_limit=20971520,allowed_mime_types=array['image/jpeg','image/png','image/webp','image/avif'];
create policy "Public manga media view" on storage.objects for select using(bucket_id='manga-media');
create policy "Admin manga media upload" on storage.objects for insert with check(bucket_id='manga-media' and public.is_admin());
create policy "Admin manga media update" on storage.objects for update using(bucket_id='manga-media' and public.is_admin()) with check(bucket_id='manga-media' and public.is_admin());
create policy "Admin manga media delete" on storage.objects for delete using(bucket_id='manga-media' and public.is_admin());

-- Enable live catalog refresh for clients that subscribe to manga changes.
do $$ begin
  if exists(select 1 from pg_publication where pubname='supabase_realtime') and not exists(select 1 from pg_publication_tables where pubname='supabase_realtime' and schemaname='public' and tablename='manga') then
    alter publication supabase_realtime add table public.manga;
  end if;
end $$;

insert into public.genres(name,slug) values
('Action','action'),('Adventure','adventure'),('Comedy','comedy'),('Drama','drama'),('Fantasy','fantasy'),('Horror','horror'),('Mystery','mystery'),('Romance','romance'),('School Life','school-life'),('Sci-Fi','sci-fi'),('Slice of Life','slice-of-life'),('Sports','sports'),('Supernatural','supernatural'),('Thriller','thriller')
on conflict(name) do nothing;

-- Optional demo catalog: run seed.sql after schema.sql. Remove sample rows before production if desired.
