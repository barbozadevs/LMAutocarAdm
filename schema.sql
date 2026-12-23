-- LM AUTOCAR CONTROL CENTER — Supabase PostgreSQL
create extension if not exists pgcrypto;
create table if not exists public.profiles(
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null,
 email text not null,
 role text not null default 'staff' check(role in ('admin','staff')),
 permissions text[] not null default '{}',
 created_at timestamptz not null default now()
);
create table if not exists public.transactions(
 id uuid primary key default gen_random_uuid(),
 description text not null,
 category text not null,
 kind text not null check(kind in ('income','expense')),
 amount numeric(12,2) not null check(amount>=0),
 entry_date date not null default current_date,
 notes text,
 created_by uuid references auth.users(id),
 created_at timestamptz not null default now()
);
create table if not exists public.clients(
 id uuid primary key default gen_random_uuid(),
 name text not null,
 phone text not null,
 email text,
 notes text,
 created_by uuid references auth.users(id),
 created_at timestamptz not null default now()
);
create table if not exists public.services(
 id uuid primary key default gen_random_uuid(),
 title text not null,
 client_name text,
 vehicle text,
 status text not null default 'orcamento',
 price numeric(12,2) not null default 0,
 cost numeric(12,2) not null default 0,
 due_date date,
 description text,
 created_by uuid references auth.users(id),
 created_at timestamptz not null default now()
);
create table if not exists public.messages(
 id uuid primary key default gen_random_uuid(),
 name text not null,
 phone text not null,
 email text,
 vehicle text,
 service text,
 message text,
 read boolean not null default false,
 created_at timestamptz not null default now()
);
create index if not exists messages_created_at_idx on public.messages(created_at desc);
create index if not exists transactions_entry_date_idx on public.transactions(entry_date desc);

create or replace function public.my_role()
returns text language sql stable security definer set search_path=public
as $$ select role from public.profiles where id=auth.uid() $$;
create or replace function public.has_permission(p text)
returns boolean language sql stable security definer set search_path=public
as $$ select coalesce((select role='admin' or p=any(permissions) from public.profiles where id=auth.uid()),false) $$;

alter table public.profiles enable row level security;
alter table public.transactions enable row level security;
alter table public.clients enable row level security;
alter table public.services enable row level security;
alter table public.messages enable row level security;

drop policy if exists "profile self or admin read" on public.profiles;
create policy "profile self or admin read" on public.profiles for select to authenticated using(id=auth.uid() or public.my_role()='admin');
drop policy if exists "admin manages profiles" on public.profiles;
create policy "admin manages profiles" on public.profiles for all to authenticated using(public.my_role()='admin') with check(public.my_role()='admin');

drop policy if exists "finance read" on public.transactions;
create policy "finance read" on public.transactions for select to authenticated using(public.has_permission('view_finance'));
drop policy if exists "finance insert" on public.transactions;
create policy "finance insert" on public.transactions for insert to authenticated with check(public.has_permission('view_finance'));
drop policy if exists "finance update" on public.transactions;
create policy "finance update" on public.transactions for update to authenticated using(public.has_permission('view_finance')) with check(public.has_permission('view_finance'));
drop policy if exists "finance delete admin" on public.transactions;
create policy "finance delete admin" on public.transactions for delete to authenticated using(public.my_role()='admin');

drop policy if exists "clients read" on public.clients;
create policy "clients read" on public.clients for select to authenticated using(public.has_permission('view_clients'));
drop policy if exists "clients insert" on public.clients;
create policy "clients insert" on public.clients for insert to authenticated with check(public.has_permission('view_clients'));
drop policy if exists "clients update" on public.clients;
create policy "clients update" on public.clients for update to authenticated using(public.has_permission('view_clients')) with check(public.has_permission('view_clients'));
drop policy if exists "clients delete admin" on public.clients;
create policy "clients delete admin" on public.clients for delete to authenticated using(public.my_role()='admin');

drop policy if exists "services read" on public.services;
create policy "services read" on public.services for select to authenticated using(public.has_permission('view_services'));
drop policy if exists "services insert" on public.services;
create policy "services insert" on public.services for insert to authenticated with check(public.has_permission('view_services'));
drop policy if exists "services update" on public.services;
create policy "services update" on public.services for update to authenticated using(public.has_permission('view_services')) with check(public.has_permission('view_services'));
drop policy if exists "services delete admin" on public.services;
create policy "services delete admin" on public.services for delete to authenticated using(public.my_role()='admin');

drop policy if exists "messages read" on public.messages;
create policy "messages read" on public.messages for select to authenticated using(public.has_permission('view_messages'));
drop policy if exists "messages update" on public.messages;
create policy "messages update" on public.messages for update to authenticated using(public.has_permission('view_messages')) with check(public.has_permission('view_messages'));
drop policy if exists "public site can send messages" on public.messages;
create policy "public site can send messages" on public.messages for insert to anon,authenticated with check(length(name)>0 and length(phone)>0);

-- IMPORTANTE: depois de criar seu usuário no Authentication, substitua o UUID abaixo
-- pelo UUID real e execute este UPDATE para tornar o primeiro usuário administrador.
-- update public.profiles set role='admin', permissions=array[]::text[] where id='UUID-DO-SEU-USUARIO';
-- O perfil inicial precisa ser criado pelo SQL Editor com UUID/E-mail reais:
-- insert into public.profiles(id,full_name,email,role,permissions)
-- values('UUID-DO-SEU-USUARIO','Administrador LM','SEU-EMAIL','admin','{}')
-- on conflict(id) do update set role='admin';
