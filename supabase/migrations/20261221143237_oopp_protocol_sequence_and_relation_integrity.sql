CREATE OR REPLACE FUNCTION public.next_oopp_protocol_number(p_date date)
RETURNS text
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public, auth
AS $$
DECLARE
  v_owner uuid := auth.uid();
  v_next integer;
BEGIN
  IF v_owner IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;
  IF p_date IS NULL THEN
    RAISE EXCEPTION 'Inspection date is required';
  END IF;

  PERFORM pg_advisory_xact_lock(hashtextextended(v_owner::text, 0));

  SELECT COALESCE(MAX(substring(protocol_number FROM '-([0-9]{4})$')::integer), 0) + 1
    INTO v_next
  FROM public.inspections
  WHERE owner_id = v_owner
    AND protocol_number ~ '-[0-9]{4}$';

  IF v_next > 9999 THEN
    RAISE EXCEPTION 'Maximum protocol number 9999 reached';
  END IF;

  RETURN 'OOPP-' || to_char(p_date, 'DDMMYY') || '-' || lpad(v_next::text, 4, '0');
END;
$$;

REVOKE ALL ON FUNCTION public.next_oopp_protocol_number(date) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.next_oopp_protocol_number(date) TO authenticated;

CREATE OR REPLACE FUNCTION public.validate_oopp_relations()
RETURNS trigger
LANGUAGE plpgsql
SECURITY INVOKER
SET search_path = pg_catalog, public
AS $$
DECLARE
  v_employee_owner uuid;
  v_inspection_owner uuid;
  v_inspection_employee uuid;
  v_equipment_owner uuid;
  v_equipment_employee uuid;
BEGIN
  IF TG_TABLE_NAME = 'employees' THEN
    RETURN NEW;
  ELSIF TG_TABLE_NAME = 'equipment' OR TG_TABLE_NAME = 'inspections' THEN
    SELECT owner_id INTO v_employee_owner
    FROM public.employees
    WHERE id = NEW.employee_id;

    IF v_employee_owner IS NULL OR v_employee_owner <> NEW.owner_id THEN
      RAISE EXCEPTION 'Employee must belong to the same account';
    END IF;
    RETURN NEW;
  ELSIF TG_TABLE_NAME = 'inspection_items' THEN
    SELECT owner_id, employee_id
      INTO v_inspection_owner, v_inspection_employee
    FROM public.inspections
    WHERE id = NEW.inspection_id;

    SELECT owner_id, employee_id
      INTO v_equipment_owner, v_equipment_employee
    FROM public.equipment
    WHERE id = NEW.equipment_id;

    IF v_inspection_owner IS NULL OR v_equipment_owner IS NULL
       OR v_inspection_owner <> NEW.owner_id
       OR v_equipment_owner <> NEW.owner_id
       OR v_inspection_employee <> v_equipment_employee THEN
      RAISE EXCEPTION 'Inspection and equipment must belong to the same account and employee';
    END IF;
    RETURN NEW;
  END IF;
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS equipment_validate_relation ON public.equipment;
CREATE TRIGGER equipment_validate_relation
BEFORE INSERT OR UPDATE OF owner_id, employee_id ON public.equipment
FOR EACH ROW EXECUTE FUNCTION public.validate_oopp_relations();

DROP TRIGGER IF EXISTS inspections_validate_relation ON public.inspections;
CREATE TRIGGER inspections_validate_relation
BEFORE INSERT OR UPDATE OF owner_id, employee_id ON public.inspections
FOR EACH ROW EXECUTE FUNCTION public.validate_oopp_relations();

DROP TRIGGER IF EXISTS inspection_items_validate_relation ON public.inspection_items;
CREATE TRIGGER inspection_items_validate_relation
BEFORE INSERT OR UPDATE OF owner_id, inspection_id, equipment_id ON public.inspection_items
FOR EACH ROW EXECUTE FUNCTION public.validate_oopp_relations();
