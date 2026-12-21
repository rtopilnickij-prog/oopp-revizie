ALTER TABLE public.inspections
  ADD CONSTRAINT inspections_protocol_number_format
  CHECK (protocol_number IS NULL OR protocol_number ~ '^OOPP-[0-9]{6}-[0-9]{4}$');
