ALTER TABLE public.inspection_items
  ADD CONSTRAINT inspection_items_unique_equipment_per_inspection
  UNIQUE (inspection_id, equipment_id);

ALTER TABLE public.employees
  ADD CONSTRAINT employees_name_not_blank
  CHECK (length(btrim(name)) > 0);

ALTER TABLE public.equipment
  ADD CONSTRAINT equipment_manufacturer_not_blank
  CHECK (length(btrim(manufacturer)) > 0),
  ADD CONSTRAINT equipment_model_not_blank
  CHECK (length(btrim(model)) > 0),
  ADD CONSTRAINT equipment_manufacture_year_valid
  CHECK (manufacture_year IS NULL OR manufacture_year BETWEEN 1900 AND extract(year FROM current_date)::integer),
  ADD CONSTRAINT equipment_manufacture_date_year_consistent
  CHECK (manufacture_date IS NULL OR manufacture_year IS NULL OR extract(year FROM manufacture_date)::integer = manufacture_year);
