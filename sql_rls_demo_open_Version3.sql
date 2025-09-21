-- Enable RLS and open demo policies (allow anon read/write). Adjust for production.

alter table public.wells enable row level security;
alter table public.monthly_readings enable row level security;
alter table public.water_quality enable row level security;
alter table public.maintenance_visits enable row level security;
alter table public.service_areas enable row level security;

-- SELECT for all
do $$ begin
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='wells' and policyname='select_all_wells') then
    create policy select_all_wells on public.wells for select using (true);
  end if;
end $$;

do $$ begin
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='monthly_readings' and policyname='select_all_monthly_readings') then
    create policy select_all_monthly_readings on public.monthly_readings for select using (true);
  end if;
end $$;

do $$ begin
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='water_quality' and policyname='select_all_water_quality') then
    create policy select_all_water_quality on public.water_quality for select using (true);
  end if;
end $$;

do $$ begin
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='maintenance_visits' and policyname='select_all_maintenance_visits') then
    create policy select_all_maintenance_visits on public.maintenance_visits for select using (true);
  end if;
end $$;

do $$ begin
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='service_areas' and policyname='select_all_service_areas') then
    create policy select_all_service_areas on public.service_areas for select using (true);
  end if;
end $$;

-- INSERT/UPDATE for all (DEVELOPMENT ONLY)
do $$ begin
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='wells' and policyname='write_all_wells') then
    create policy write_all_wells on public.wells for insert with check (true);
    create policy update_all_wells on public.wells for update using (true) with check (true);
  end if;
end $$;

do $$ begin
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='monthly_readings' and policyname='write_all_monthly_readings') then
    create policy write_all_monthly_readings on public.monthly_readings for insert with check (true);
    create policy update_all_monthly_readings on public.monthly_readings for update using (true) with check (true);
  end if;
end $$;

do $$ begin
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='water_quality' and policyname='write_all_water_quality') then
    create policy write_all_water_quality on public.water_quality for insert with check (true);
    create policy update_all_water_quality on public.water_quality for update using (true) with check (true);
  end if;
end $$;

do $$ begin
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='maintenance_visits' and policyname='write_all_maintenance_visits') then
    create policy write_all_maintenance_visits on public.maintenance_visits for insert with check (true);
    create policy update_all_maintenance_visits on public.maintenance_visits for update using (true) with check (true);
  end if;
end $$;

do $$ begin
  if not exists (select 1 from pg_policies where schemaname='public' and tablename='service_areas' and policyname='write_all_service_areas') then
    create policy write_all_service_areas on public.service_areas for insert with check (true);
    create policy update_all_service_areas on public.service_areas for update using (true) with check (true);
  end if;
end $$;