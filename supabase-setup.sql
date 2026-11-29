create table if not exists public.teacher_journals (
  user_id uuid primary key references auth.users (id) on delete cascade,
  data jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.teacher_journals enable row level security;

drop policy if exists "Users manage their own teaching journal" on public.teacher_journals;
create policy "Users manage their own teaching journal"
  on public.teacher_journals
  for all
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

grant select, insert, update, delete on public.teacher_journals to authenticated;

create or replace function public.update_teacher_journal_timestamp()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = pg_catalog.now();
  return new;
end;
$$;

drop trigger if exists update_teacher_journal_timestamp on public.teacher_journals;
create trigger update_teacher_journal_timestamp
  before update on public.teacher_journals
  for each row
  execute function public.update_teacher_journal_timestamp();
