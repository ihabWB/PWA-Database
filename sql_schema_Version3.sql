-- Fresh schema for Wells DB (Supabase / PostgreSQL)
-- Note: monthly_abstraction_m3 is EDITABLE and auto-filled by trigger when null.

create extension if not exists pgcrypto;

-- 1) Wells
create table if not exists public.wells (
  well_id uuid primary key default gen_random_uuid(),
  well_code text not null unique,
  well_name text,
  governorate text,
  district text,
  village text,
  x double precision,
  y double precision,
  z double precision,
  owner_service_provider text,
  well_type text check (well_type in ('Production','Monitoring','Agricultural','Domestic','Industrial')),
  drilling_year integer check (drilling_year between 1900 and 2100),
  well_depth_m numeric,
  casing_depth_m numeric,
  pump_type text,
  pump_capacity_m3_per_hr numeric,
  design_capacity_m3_per_year numeric,
  current_status text check (current_status in ('Active','Inactive','Under Repair','Abandoned')),
  remarks text,
  created_at timestamptz not null default now()
);

create index if not exists idx_wells_code on public.wells (well_code);
create index if not exists idx_wells_location on public.wells (governorate, district, village);

-- 2) Monthly Readings
create table if not exists public.monthly_readings (
  reading_id uuid primary key default gen_random_uuid(),
  well_id uuid not null references public.wells(well_id) on delete cascade,
  reading_date date not null,
  month smallint generated always as (extract(month from reading_date)::smallint) stored,
  year integer generated always as (extract(year from reading_date)::int) stored,
  meter_last_m3 numeric not null,
  meter_current_m3 numeric not null,
  monthly_abstraction_m3 numeric, -- editable
  static_water_level_m numeric,
  dynamic_water_level_m numeric,
  pumping_hours numeric,
  notes text,
  created_at timestamptz not null default now(),
  constraint chk_meter_progress check (meter_current_m3 >= meter_last_m3)
);

create or replace function public.fn_set_monthly_abstraction_default()
returns trigger
language plpgsql
as $$
begin
  if new.monthly_abstraction_m3 is null then
    new.monthly_abstraction_m3 := (coalesce(new.meter_current_m3,0) - coalesce(new.meter_last_m3,0));
  end if;
  return new;
end;
$$;

drop trigger if exists trg_set_monthly_abstraction_default on public.monthly_readings;
create trigger trg_set_monthly_abstraction_default
before insert or update on public.monthly_readings
for each row
execute function public.fn_set_monthly_abstraction_default();

create unique index if not exists uq_reading_per_well_month on public.monthly_readings (well_id, year, month);
create index if not exists idx_monthly_readings_well_date on public.monthly_readings (well_id, reading_date);

-- 3) Water Quality
create table if not exists public.water_quality (
  quality_id uuid primary key default gen_random_uuid(),
  well_id uuid not null references public.wells(well_id) on delete cascade,
  sample_date date not null,
  month smallint generated always as (extract(month from sample_date)::smallint) stored,
  year integer generated always as (extract(year from sample_date)::int) stored,
  parameter_name text not null,
  parameter_value numeric,
  unit text,
  sampling_agency text,
  technician text,
  remarks text,
  created_at timestamptz not null default now()
);
create unique index if not exists uq_quality_one_parameter_per_day on public.water_quality (well_id, sample_date, parameter_name);
create index if not exists idx_water_quality_well_date on public.water_quality (well_id, sample_date);

-- 4) Maintenance Visits
create table if not exists public.maintenance_visits (
  visit_id uuid primary key default gen_random_uuid(),
  well_id uuid not null references public.wells(well_id) on delete cascade,
  visit_date date not null,
  technician_team text,
  activity text,
  notes text,
  cost numeric,
  created_at timestamptz not null default now()
);
create index if not exists idx_maintenance_visits_well_date on public.maintenance_visits (well_id, visit_date);

-- 5) Service Areas
create table if not exists public.service_areas (
  servicearea_id uuid primary key default gen_random_uuid(),
  well_id uuid not null references public.wells(well_id) on delete cascade,
  community_facility text,
  population_served integer,
  water_demand_m3_per_month numeric,
  created_at timestamptz not null default now()
);
create index if not exists idx_service_areas_well on public.service_areas (well_id);

-- View: last reading per well
create or replace view public.v_well_last_reading as
select distinct on (mr.well_id)
  mr.well_id,
  mr.reading_id,
  mr.reading_date,
  mr.month,
  mr.year,
  mr.meter_last_m3,
  mr.meter_current_m3,
  mr.monthly_abstraction_m3,
  mr.static_water_level_m,
  mr.dynamic_water_level_m,
  mr.pumping_hours
from public.monthly_readings mr
order by mr.well_id, mr.reading_date desc, mr.created_at desc;