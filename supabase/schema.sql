-- GlassBlock: database structure snapshot, taken Dec 14, 2026 from the Supabase project "My Apps".
-- Structure only: no data and no secret values. Run on a new, empty Supabase project.

set check_function_bodies = off;

create extension if not exists pg_cron;

create extension if not exists pg_net;

create extension if not exists pg_stat_statements;

create extension if not exists pgcrypto;

create extension if not exists supabase_vault;

create extension if not exists "uuid-ossp";

create table public.glass_blocks (
  id uuid not null,
  created_at timestamp with time zone not null,
  user_id uuid not null,
  tagged_by text not null,
  lat double precision not null,
  lng double precision not null,
  block_type text,
  colour text,
  building_type text,
  notes text,
  photo_path text
);

create table public.glass_profiles (
  user_id uuid not null,
  name text not null,
  colour text not null,
  avatar_path text,
  updated_at timestamp with time zone not null
);

CREATE OR REPLACE FUNCTION public.rls_auto_enable()
 RETURNS event_trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'pg_catalog'
AS $function$
DECLARE
  cmd record;
  tbl name;
BEGIN
  FOR cmd IN
    SELECT *
    FROM pg_event_trigger_ddl_commands()
    WHERE command_tag IN ('CREATE TABLE', 'CREATE TABLE AS', 'SELECT INTO')
      AND object_type IN ('table','partitioned table')
  LOOP
     IF cmd.schema_name IS NOT NULL AND cmd.schema_name IN ('public') AND cmd.schema_name NOT IN ('pg_catalog','information_schema') AND cmd.schema_name NOT LIKE 'pg_toast%' AND cmd.schema_name NOT LIKE 'pg_temp%' THEN
      BEGIN
        SELECT c.relname INTO tbl FROM pg_catalog.pg_class c WHERE c.oid = cmd.objid;
        EXECUTE format('alter table if exists %I.%I enable row level security', cmd.schema_name, tbl);
        RAISE LOG 'rls_auto_enable: enabled RLS on %', cmd.object_identity;
      EXCEPTION
        WHEN OTHERS THEN
          RAISE LOG 'rls_auto_enable: failed to enable RLS on %', cmd.object_identity;
      END;
     ELSE
        RAISE LOG 'rls_auto_enable: skip % (either system schema or not in enforced list: %.)', cmd.object_identity, cmd.schema_name;
     END IF;
  END LOOP;
END;
$function$
;

alter table public.glass_blocks alter column created_at set default now();

alter table public.glass_blocks alter column id set default gen_random_uuid();

alter table public.glass_blocks alter column user_id set default auth.uid();

alter table public.glass_profiles alter column colour set default '#62d6c8'::text;

alter table public.glass_profiles alter column updated_at set default now();

alter table public.glass_profiles alter column user_id set default auth.uid();

alter table public.glass_blocks add constraint glass_blocks_pkey PRIMARY KEY (id);

alter table public.glass_profiles add constraint glass_profiles_colour_check CHECK ((colour ~ '^#[0-9a-fA-F]{6}$'::text));

alter table public.glass_profiles add constraint glass_profiles_pkey PRIMARY KEY (user_id);

alter table public.glass_profiles add constraint glass_profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES auth.users(id) ON DELETE CASCADE;

alter table public.glass_blocks enable row level security;

alter table public.glass_profiles enable row level security;

create policy "Signed-in users can add" on public.glass_blocks as permissive for insert to authenticated with check (true);

create policy "Signed-in users can delete" on public.glass_blocks as permissive for delete to authenticated using (true);

create policy "Signed-in users can edit" on public.glass_blocks as permissive for update to authenticated using (true);

create policy "Signed-in users can view" on public.glass_blocks as permissive for select to authenticated using (true);

create policy "Signed-in users can view profiles" on public.glass_profiles as permissive for select to authenticated using (true);

create policy "Users add their own profile" on public.glass_profiles as permissive for insert to authenticated with check ((user_id = auth.uid()));

create policy "Users edit their own profile" on public.glass_profiles as permissive for update to authenticated using ((user_id = auth.uid())) with check ((user_id = auth.uid()));

create policy "glassblock photos: signed-in manage" on storage.objects as permissive for all to authenticated using ((bucket_id = 'glassblock-photos'::text)) with check ((bucket_id = 'glassblock-photos'::text));

revoke all on table public.glass_blocks from anon, authenticated;

revoke all on table public.glass_profiles from anon, authenticated;

grant maintain, references, trigger, truncate on table public.glass_blocks to anon;

grant delete, insert, maintain, references, select, trigger, truncate, update on table public.glass_blocks to authenticated;

grant maintain, references, trigger, truncate on table public.glass_blocks to service_role;

grant maintain, references, trigger, truncate on table public.glass_profiles to anon;

grant insert, maintain, references, select, trigger, truncate, update on table public.glass_profiles to authenticated;

grant maintain, references, trigger, truncate on table public.glass_profiles to service_role;

revoke all on function public.rls_auto_enable() from public, anon, authenticated, service_role;
grant execute on function public.rls_auto_enable() to public;

insert into storage.buckets (id, name, public) values ('glassblock-photos', 'glassblock-photos', 'f') on conflict (id) do nothing;
