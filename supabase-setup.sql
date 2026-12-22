-- Настройка Supabase для сертификатов «Модного вестника».
-- Вставьте весь файл в Supabase: SQL Editor → New query → Run.
-- В последней строке замените две почты на настоящие (мамину и вашу).

create table if not exists public.certificates (
  code text primary key check (code ~ '^[0-9]{4}$'),
  doc jsonb not null,
  issued_at bigint not null default (extract(epoch from now()) * 1000)::bigint,
  created_by uuid default auth.uid(),
  created_at timestamptz not null default now()
);

create table if not exists public.allowed_emails (
  email text primary key
);

alter table public.certificates enable row level security;
alter table public.allowed_emails enable row level security;

-- Проверка: есть ли почта вошедшего человека в списке разрешённых.
create or replace function public.is_allowed()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.allowed_emails
    where lower(email) = lower(coalesce(auth.jwt() ->> 'email', ''))
  );
$$;

revoke all on function public.is_allowed() from public;
grant execute on function public.is_allowed() to authenticated;

-- Права для вошедших пользователей (правила ниже всё равно пускают только разрешённые почты).
grant usage on schema public to authenticated;
grant select, insert, update, delete on public.certificates to authenticated;

drop policy if exists "certificates read" on public.certificates;
drop policy if exists "certificates insert" on public.certificates;
drop policy if exists "certificates update" on public.certificates;
drop policy if exists "certificates delete" on public.certificates;

create policy "certificates read" on public.certificates
  for select to authenticated using (public.is_allowed());
create policy "certificates insert" on public.certificates
  for insert to authenticated with check (public.is_allowed());
create policy "certificates update" on public.certificates
  for update to authenticated using (public.is_allowed()) with check (public.is_allowed());
create policy "certificates delete" on public.certificates
  for delete to authenticated using (public.is_allowed());

-- Кому разрешено выпускать и проверять сертификаты:
insert into public.allowed_emails (email) values
  ('ПОЧТА_МАМЫ@example.com'),
  ('ВАША_ПОЧТА@example.com')
on conflict do nothing;
