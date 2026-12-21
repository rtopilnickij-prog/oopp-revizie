-- Reconstructed baseline schema for a clean Supabase project.
CREATE TABLE public.employees (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  name text NOT NULL,
  company text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.equipment (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  employee_id uuid NOT NULL REFERENCES public.employees(id) ON DELETE CASCADE,
  manufacturer text NOT NULL,
  model text NOT NULL,
  standard text,
  serial_number text,
  manufacture_year integer,
  first_use_year integer,
  created_at timestamptz NOT NULL DEFAULT now(),
  manufacture_date date
);

CREATE TABLE public.inspections (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  employee_id uuid NOT NULL REFERENCES public.employees(id) ON DELETE CASCADE,
  inspection_date date NOT NULL,
  created_at timestamptz NOT NULL DEFAULT now(),
  location text,
  signature_data text,
  protocol_number text
);

CREATE TABLE public.inspection_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  owner_id uuid NOT NULL DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  inspection_id uuid NOT NULL REFERENCES public.inspections(id) ON DELETE CASCADE,
  equipment_id uuid NOT NULL REFERENCES public.equipment(id) ON DELETE CASCADE,
  result text NOT NULL DEFAULT 'NEOVERENÉ'
    CHECK (result IN ('VYHOVUJE','NEVYHOVUJE','NEOVERENÉ')),
  note text,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.settings (
  owner_id uuid PRIMARY KEY DEFAULT auth.uid() REFERENCES auth.users(id) ON DELETE CASCADE,
  inspector text,
  address text,
  contact text,
  ico text,
  cert text,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE public.inspector_settings (
  owner_id uuid PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name text,
  address text,
  ico text,
  certificate text,
  valid_until date,
  updated_at timestamptz NOT NULL DEFAULT now()
);

CREATE OR REPLACE FUNCTION public.set_oopp_owner()
RETURNS trigger
LANGUAGE plpgsql
SET search_path = pg_catalog
AS $$
BEGIN
  NEW.owner_id := auth.uid();
  RETURN NEW;
END;
$$;

CREATE TRIGGER employees_owner
BEFORE INSERT ON public.employees
FOR EACH ROW EXECUTE FUNCTION public.set_oopp_owner();

CREATE TRIGGER equipment_owner
BEFORE INSERT ON public.equipment
FOR EACH ROW EXECUTE FUNCTION public.set_oopp_owner();

CREATE TRIGGER inspections_owner
BEFORE INSERT ON public.inspections
FOR EACH ROW EXECUTE FUNCTION public.set_oopp_owner();

CREATE TRIGGER inspection_items_owner
BEFORE INSERT ON public.inspection_items
FOR EACH ROW EXECUTE FUNCTION public.set_oopp_owner();

ALTER TABLE public.employees ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.equipment ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inspections ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inspection_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.inspector_settings ENABLE ROW LEVEL SECURITY;

CREATE POLICY "owner employees" ON public.employees
FOR ALL TO authenticated
USING (owner_id = (SELECT auth.uid()))
WITH CHECK (owner_id = (SELECT auth.uid()));

CREATE POLICY "owner equipment" ON public.equipment
FOR ALL TO authenticated
USING (owner_id = (SELECT auth.uid()))
WITH CHECK (owner_id = (SELECT auth.uid()));

CREATE POLICY "owner inspections" ON public.inspections
FOR ALL TO authenticated
USING (owner_id = (SELECT auth.uid()))
WITH CHECK (owner_id = (SELECT auth.uid()));

CREATE POLICY "owner inspection items" ON public.inspection_items
FOR ALL TO authenticated
USING (owner_id = (SELECT auth.uid()))
WITH CHECK (owner_id = (SELECT auth.uid()));

CREATE POLICY "owner settings" ON public.settings
FOR ALL TO authenticated
USING (owner_id = (SELECT auth.uid()))
WITH CHECK (owner_id = (SELECT auth.uid()));

CREATE POLICY "oopp_owner_inspector_settings" ON public.inspector_settings
FOR ALL TO authenticated
USING (owner_id = (SELECT auth.uid()))
WITH CHECK (owner_id = (SELECT auth.uid()));

GRANT SELECT, INSERT, UPDATE, DELETE ON
  public.employees, public.equipment, public.inspections,
  public.inspection_items, public.settings, public.inspector_settings
TO authenticated;
