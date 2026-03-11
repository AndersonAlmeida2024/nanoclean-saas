-- Migration: Harden Public Inspections Access
-- Description: Switches from direct table access to a SECURITY DEFINER RPC to prevent IDOR and Mass Listing.
-- Date: 2026-03-04

BEGIN;

-- 1. Create the Secure RPC Function
CREATE OR REPLACE FUNCTION public.get_public_inspection(p_id UUID)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_result JSONB;
BEGIN
  SELECT jsonb_build_object(
    'id', si.id,
    'created_at', si.created_at,
    'items', si.items,
    'photos_before', si.photos_before,
    'photos_after', si.photos_after,
    'customer_signature', si.customer_signature,
    'appointments', jsonb_build_object(
      'service_type', a.service_type,
      'scheduled_date', a.scheduled_date,
      'scheduled_time', a.scheduled_time,
      'clients', jsonb_build_object(
        'name', c.name
      )
    )
  ) INTO v_result
  FROM public.service_inspections si
  JOIN public.appointments a ON si.appointment_id = a.id
  JOIN public.clients c ON a.client_id = c.id
  WHERE si.id = p_id;

  RETURN v_result;
END;
$$;

-- 2. Revoke Direct Table Access from Anonymous Users (Defensive)
REVOKE SELECT ON public.service_inspections FROM anon;

-- 3. Grant Execute Permission on the RPC to Anonymous Users
GRANT EXECUTE ON FUNCTION public.get_public_inspection(UUID) TO anon;

COMMIT;
