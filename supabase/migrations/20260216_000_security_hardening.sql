-- Migration: Secure Public Reports (RPC Hardening)
-- Author: Sentinel 🛡️
-- Date: 2026-02-16
-- Description: Revokes direct anonymous access to service_inspections and implements a secure RPC function.

BEGIN;

-- 1. Create the secure RPC function
-- This is SECURITY DEFINER to bypass RLS, but it's restricted by the specific ID.
CREATE OR REPLACE FUNCTION public.get_public_inspection(p_inspection_id UUID)
RETURNS JSONB AS $$
DECLARE
  v_result JSONB;
BEGIN
  -- SET search_path = public; -- Hardening to prevent search-path hijacking

  SELECT jsonb_build_object(
    'id', si.id,
    'appointment_id', si.appointment_id,
    'items', si.items,
    'photos_before', si.photos_before,
    'photos_after', si.photos_after,
    'customer_signature', si.customer_signature,
    'created_at', si.created_at,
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
  WHERE si.id = p_inspection_id;

  RETURN v_result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- 2. Revoke direct SELECT access for the 'anon' role (Defense in Depth)
-- First check if the policy exists before dropping (although we'll also revoke table level)
REVOKE SELECT ON public.service_inspections FROM anon;

-- 3. Grant EXECUTE only on this specific function to 'anon'
GRANT EXECUTE ON FUNCTION public.get_public_inspection(UUID) TO anon;

COMMIT;
