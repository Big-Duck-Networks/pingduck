-- Dev-only bootstrap for running PingDuck's Supabase migrations on DuckStack.
-- DuckStack is closed by default, whereas Supabase grants default privileges in
-- `public` to `anon`, `authenticated`, and `service_role`. Applying this first
-- (outside `supabase/migrations/` so `supabase db push` on prod never sees an
-- out-of-order file) lets PingDuck's existing migrations and REVOKE statements
-- behave identically on DuckStack.
--
-- Before production cutover, replace this with an explicit-grants migration
-- (DuckStack roadmap decision D4).
grant usage on schema public to anon, authenticated, service_role;
alter default privileges in schema public grant all on tables    to anon, authenticated, service_role;
alter default privileges in schema public grant all on functions to anon, authenticated, service_role;
alter default privileges in schema public grant all on sequences to anon, authenticated, service_role;
