-- Execute no SQL Editor do Supabase após criar o projeto.
-- Em seguida, crie a conta do administrador em Authentication e associe o UUID abaixo.
create table if not exists public.ecorota_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  role text not null check (role in ('admin','collector','resident')) default 'resident',
  created_at timestamptz not null default now()
);
create table if not exists public.ecorota_points (
  id uuid primary key default gen_random_uuid(), name text not null, type text not null,
  address text not null, contact text not null, phone text,
  created_by uuid not null references auth.users(id), created_at timestamptz not null default now()
);
create table if not exists public.ecorota_availability (
  id uuid primary key default gen_random_uuid(), point_id uuid not null references public.ecorota_points(id) on delete cascade,
  materials text[] not null default '{}', days text[] not null default '{}', hours text not null,
  note text, created_by uuid not null references auth.users(id), created_at timestamptz not null default now()
);
create table if not exists public.ecorota_routes (
  id uuid primary key default gen_random_uuid(), availability_id uuid not null references public.ecorota_availability(id) on delete cascade,
  point_id uuid not null references public.ecorota_points(id) on delete cascade,
  planned_date date not null, status text not null default 'Pendente' check (status in ('Pendente','Validada')),
  validated_by uuid references auth.users(id), validated_at timestamptz,
  created_by uuid not null references auth.users(id), created_at timestamptz not null default now()
);

create or replace function public.ecorota_role()
returns text language sql stable security definer set search_path = public
as $$ select role from public.ecorota_profiles where user_id = auth.uid() $$;
revoke all on function public.ecorota_role() from public;
grant execute on function public.ecorota_role() to authenticated;

alter table public.ecorota_profiles enable row level security;
alter table public.ecorota_points enable row level security;
alter table public.ecorota_availability enable row level security;
alter table public.ecorota_routes enable row level security;

grant select on public.ecorota_profiles to authenticated;
grant select, insert, update, delete on public.ecorota_points to authenticated;
grant select, insert, update, delete on public.ecorota_availability to authenticated;
grant select, insert, update, delete on public.ecorota_routes to authenticated;

create policy "read own profile or admin" on public.ecorota_profiles for select to authenticated
using (user_id = auth.uid() or public.ecorota_role() = 'admin');
create policy "admin manages points" on public.ecorota_points for all to authenticated
using (public.ecorota_role() = 'admin') with check (public.ecorota_role() = 'admin');
create policy "authenticated read points" on public.ecorota_points for select to authenticated using (true);
create policy "admin manages availability" on public.ecorota_availability for all to authenticated
using (public.ecorota_role() = 'admin') with check (public.ecorota_role() = 'admin');
create policy "authenticated read availability" on public.ecorota_availability for select to authenticated using (true);
create policy "admin manages routes" on public.ecorota_routes for all to authenticated
using (public.ecorota_role() = 'admin') with check (public.ecorota_role() = 'admin');
create policy "authenticated read routes" on public.ecorota_routes for select to authenticated using (true);
create policy "collector validates pending route" on public.ecorota_routes for update to authenticated
using (public.ecorota_role() = 'collector' and status = 'Pendente')
with check (public.ecorota_role() = 'collector' and status = 'Validada' and validated_by = auth.uid());

-- Após criar a primeira conta em Authentication, conceda o papel admin:
-- insert into public.ecorota_profiles (user_id, display_name, role)
-- values ('UUID_DA_CONTA', 'Administrador EcoRota', 'admin');
-- Não habilite cadastro público de usuários. Convide/crie contas somente no painel seguro do Supabase.
