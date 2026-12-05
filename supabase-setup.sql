-- Jagora Finance: setup Supabase (satu organisasi, login hanya lewat undangan)
-- Jalankan SEKALI di Supabase Dashboard -> SQL Editor -> New query -> Run.
-- Aman dijalankan ulang: semua objek dibuat dengan "if not exists" / "or replace".

-- 1. Anggota organisasi --------------------------------------------------------
create table if not exists public.org_members (
  user_id    uuid primary key references auth.users (id) on delete cascade,
  email      text,
  role       text not null default 'member' check (role in ('owner', 'admin', 'member', 'viewer')),
  created_at timestamptz not null default now()
);

-- 2. Workspace (seluruh data pembukuan disimpan sebagai satu dokumen JSON) ------
create table if not exists public.workspaces (
  id         text primary key default 'main' check (id = 'main'),
  data       jsonb not null,
  revision   integer not null default 1,
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users (id)
);

-- 3. Helper: apakah user yang sedang login adalah anggota? ---------------------
create or replace function public.is_org_member(min_role text default 'viewer')
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.org_members m
    where m.user_id = auth.uid()
      and case min_role
            when 'viewer' then true
            when 'member' then m.role in ('owner', 'admin', 'member')
            when 'admin'  then m.role in ('owner', 'admin')
            else m.role = 'owner'
          end
  );
$$;

-- 4. Row Level Security ---------------------------------------------------------
alter table public.org_members enable row level security;
alter table public.workspaces  enable row level security;

drop policy if exists "anggota melihat daftar anggota" on public.org_members;
create policy "anggota melihat daftar anggota" on public.org_members
  for select to authenticated using (public.is_org_member('viewer'));

drop policy if exists "anggota membaca workspace" on public.workspaces;
create policy "anggota membaca workspace" on public.workspaces
  for select to authenticated using (public.is_org_member('viewer'));

drop policy if exists "anggota menulis workspace" on public.workspaces;
create policy "anggota menulis workspace" on public.workspaces
  for insert to authenticated with check (public.is_org_member('member'));

drop policy if exists "anggota mengubah workspace" on public.workspaces;
create policy "anggota mengubah workspace" on public.workspaces
  for update to authenticated using (public.is_org_member('member')) with check (public.is_org_member('member'));
-- Tidak ada policy DELETE: workspace tidak bisa dihapus dari aplikasi.

-- 5. Simpan dengan pengecekan revisi (mencegah saling timpa antar perangkat) -----
create or replace function public.save_workspace(p_data jsonb, p_expected_revision integer)
returns integer
language plpgsql
security invoker
set search_path = public
as $$
declare
  new_rev integer;
begin
  if not public.is_org_member('member') then
    raise exception 'not_member';
  end if;

  if p_expected_revision = 0 then
    insert into public.workspaces (id, data, revision, updated_at, updated_by)
    values ('main', p_data, 1, now(), auth.uid())
    on conflict (id) do nothing
    returning revision into new_rev;
  else
    update public.workspaces
       set data = p_data, revision = revision + 1, updated_at = now(), updated_by = auth.uid()
     where id = 'main' and revision = p_expected_revision
    returning revision into new_rev;
  end if;

  if new_rev is null then
    raise exception 'revision_conflict';
  end if;
  return new_rev;
end;
$$;

revoke all on function public.save_workspace(jsonb, integer) from public, anon;
grant execute on function public.save_workspace(jsonb, integer) to authenticated;

-- 6. User yang diundang otomatis jadi anggota (user pertama = owner) -----------
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.org_members (user_id, email, role)
  values (
    new.id,
    new.email,
    case when exists (select 1 from public.org_members) then 'member' else 'owner' end
  )
  on conflict (user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- 7. User yang sudah ada sebelum skrip ini dijalankan ---------------------------
insert into public.org_members (user_id, email, role)
select u.id, u.email,
       case when row_number() over (order by u.created_at) = 1
                 and not exists (select 1 from public.org_members) then 'owner' else 'member' end
from auth.users u
on conflict (user_id) do nothing;
