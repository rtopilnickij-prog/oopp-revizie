DROP INDEX IF EXISTS public.inspections_protocol_number_unique;
CREATE UNIQUE INDEX inspections_owner_protocol_number_unique
ON public.inspections (owner_id, protocol_number)
WHERE protocol_number IS NOT NULL;

ALTER TABLE public.equipment
  DROP CONSTRAINT IF EXISTS equipment_employee_id_fkey,
  ADD CONSTRAINT equipment_employee_id_fkey
    FOREIGN KEY (employee_id) REFERENCES public.employees(id) ON DELETE RESTRICT;

ALTER TABLE public.inspections
  DROP CONSTRAINT IF EXISTS inspections_employee_id_fkey,
  ADD CONSTRAINT inspections_employee_id_fkey
    FOREIGN KEY (employee_id) REFERENCES public.employees(id) ON DELETE RESTRICT;

ALTER TABLE public.inspection_items
  DROP CONSTRAINT IF EXISTS inspection_items_equipment_id_fkey,
  ADD CONSTRAINT inspection_items_equipment_id_fkey
    FOREIGN KEY (equipment_id) REFERENCES public.equipment(id) ON DELETE RESTRICT,
  DROP CONSTRAINT IF EXISTS inspection_items_inspection_id_fkey,
  ADD CONSTRAINT inspection_items_inspection_id_fkey
    FOREIGN KEY (inspection_id) REFERENCES public.inspections(id) ON DELETE RESTRICT;
