CREATE INDEX employees_owner_id_idx ON public.employees(owner_id);
CREATE INDEX equipment_employee_idx ON public.equipment(employee_id);
CREATE INDEX equipment_owner_id_idx ON public.equipment(owner_id);
CREATE INDEX inspection_items_equipment_id_idx ON public.inspection_items(equipment_id);
CREATE INDEX inspection_items_inspection_idx ON public.inspection_items(inspection_id);
CREATE INDEX inspection_items_owner_id_idx ON public.inspection_items(owner_id);
CREATE INDEX inspections_employee_date_idx ON public.inspections(employee_id, inspection_date DESC);
CREATE INDEX inspections_owner_id_idx ON public.inspections(owner_id);
