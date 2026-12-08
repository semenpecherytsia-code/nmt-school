-- Совиний кошик: гра «Грінч» (Розділ 5) у рейтингу — на сервері це рівень 12.
-- Виконати один раз: Supabase → SQL Editor → New query → вставити весь файл → Run.
-- Потрібен уже виконаний owl-rating.sql.

create or replace function public.owl_round_start(p_email text, p_level integer)
returns bigint language plpgsql security definer set search_path = public as $$
declare e text := lower(trim(coalesce(p_email,''))); rid bigint;
begin
  if p_level is null or p_level < 0 or p_level > 12 then return null; end if;   -- 0–11 рівні, 12 — Грінч
  if not exists (select 1 from public.owl_saves where email = e) then return null; end if;
  -- не більше 120 стартів на годину з однієї пошти
  if (select count(*) from public.owl_attempts where email = e and started_at > now() - interval '1 hour') >= 120 then return null; end if;
  insert into public.owl_attempts(email, level) values (e, p_level) returning id into rid;
  return rid;
end $$;

revoke all on function public.owl_round_start(text, integer) from public;
grant execute on function public.owl_round_start(text, integer) to anon, authenticated;
