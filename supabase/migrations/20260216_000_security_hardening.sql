-- Migration: 20260216_000_security_hardening
-- Description: Fix IDOR in service inspections by using a token-based RPC and revoking direct table access.

BEGIN;

-- 1. SECURE PUBLIC INSPECTIONS (RPC Pattern)
-------------------------------------------------------------------------------

-- Revogar acesso direto do ANON à tabela (Defensivo)
REVOKE SELECT ON public.service_inspections FROM anon;

-- Criar Função de Acesso Controlado (RPC)
-- Esta função valida o acesso via public_token do agendamento e retorna apenas campos seguros.
CREATE OR REPLACE FUNCTION public.get_public_inspection(p_token UUID)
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
      'clients', jsonb_build_object('name', c.name)
    )
  ) INTO v_result
  FROM public.service_inspections si
  JOIN public.appointments a ON si.appointment_id = a.id
  JOIN public.clients c ON a.client_id = c.id
  WHERE a.public_token = p_token;

  RETURN v_result;
END;
$$;

-- Permitir que ANON execute a nova função
GRANT EXECUTE ON FUNCTION public.get_public_inspection(UUID) TO anon;

COMMIT;
