-- 🛡️ Sentinel Security Hardening
-- Date: 2026-02-16
-- Description: Migrates public inspection access from direct table SELECT to a secure RPC pattern.
-- This prevents Mass Listing Leaks and enforces a strict output schema for anonymous users.

BEGIN;

-- 1. Revoke direct access to service_inspections for anon role (Defense in Depth)
-- Even if RLS exists, revoking SELECT ensures no mistakes in policy definition can expose data to anon.
REVOKE SELECT ON public.service_inspections FROM anon;

-- 2. Create Security Definer RPC for Public Reports
-- This function runs with owner privileges (SECURITY DEFINER) but explicitly controls
-- what data is returned to the anonymous user.
CREATE OR REPLACE FUNCTION public.get_public_inspection(p_id UUID)
RETURNS JSONB AS $$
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
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- 3. Grant execute access to anon role
GRANT EXECUTE ON FUNCTION public.get_public_inspection(UUID) TO anon;

-- 4. Audit Log
COMMENT ON FUNCTION public.get_public_inspection(UUID) IS 'Securely fetches public inspection data for anonymous users via UUID.';

COMMIT;
