-- Game Drop database setup. Paste all of this into Supabase > SQL Editor and press Run.
-- Safe to run more than once.

create table if not exists public.games (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  title text not null check (char_length(title) between 1 and 60),
  author text check (char_length(author) <= 40),
  descr text check (char_length(descr) <= 300),
  kind text not null check (kind in ('html', 'link')),
  url text check (url is null or (url ~* '^https://' and char_length(url) <= 2000)),
  file_path text check (char_length(file_path) <= 200),
  made boolean not null default false,
  size integer,
  owner_token text not null check (char_length(owner_token) between 20 and 100)
);

alter table public.games enable row level security;

drop policy if exists "anyone can read games" on public.games;
create policy "anyone can read games" on public.games for select to anon, authenticated using (true);
drop policy if exists "anyone can post games" on public.games;
create policy "anyone can post games" on public.games for insert to anon, authenticated with check (true);

-- Visitors can read every column except the secret remove token.
revoke all on public.games from anon, authenticated;
grant select (id, created_at, title, author, descr, kind, url, file_path, made, size) on public.games to anon, authenticated;
grant insert (title, author, descr, kind, url, file_path, made, size, owner_token) on public.games to anon, authenticated;

-- Only the browser that posted a game knows its token, so only it can remove the game.
create or replace function public.delete_game(game_id uuid, token text)
returns boolean language plpgsql security definer set search_path = public as $$
declare n int;
begin
  delete from public.games where id = game_id and owner_token = token;
  get diagnostics n = row_count;
  return n > 0;
end $$;
revoke all on function public.delete_game(uuid, text) from public;
grant execute on function public.delete_game(uuid, text) to anon, authenticated;

-- Storage for uploaded game files (public to read, anyone can add, nobody can overwrite).
insert into storage.buckets (id, name, public, file_size_limit)
values ('game-files', 'game-files', true, 52428800)
on conflict (id) do update set public = true;

drop policy if exists "anyone can upload game files" on storage.objects;
create policy "anyone can upload game files" on storage.objects for insert to anon, authenticated
  with check (bucket_id = 'game-files');
