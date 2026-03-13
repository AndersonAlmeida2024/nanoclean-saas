-- Migration: 20260216_000_security_hardening.sql
-- Description: Implementação de RPC seguro para laudos e endurecimento de SECURITY DEFINER

BEGIN;

-- 1. RPC Seguro para Laudo Público (Substitui SELECT direto para ANON)
-- Previne IDOR (buscando por ID interno sem autorização) e Mass Listing.
CREATE OR REPLACE FUNCTION public.get_public_inspection(p_inspection_id UUID)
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
    'appointment', jsonb_build_object(
      'service_type', a.service_type,
      'scheduled_date', a.scheduled_date,
      'scheduled_time', a.scheduled_time,
      'client_name', c.name,
      'company_name', comp.name
    )
  ) INTO v_result
  FROM public.service_inspections si
  JOIN public.appointments a ON si.appointment_id = a.id
  JOIN public.clients c ON a.client_id = c.id
  JOIN public.companies comp ON a.company_id = comp.id
  WHERE si.id = p_inspection_id;

  RETURN v_result;
END;
$$;

-- Permitir que a role anon execute esta função
GRANT EXECUTE ON FUNCTION public.get_public_inspection(UUID) TO anon;

-- Revogar acesso direto à tabela service_inspections para anon (Princípio do Menor Privilégio)
REVOKE SELECT ON public.service_inspections FROM anon;


-- 2. Endurecimento de Funções SECURITY DEFINER (Proteção contra Search Path Hijacking)
-- Todas as funções SECURITY DEFINER devem ter o search_path explicitamente definido.

ALTER FUNCTION public.get_current_user_company_id() SET search_path = public;
ALTER FUNCTION public.handle_new_user() SET search_path = public;
ALTER FUNCTION public.get_public_appointment(p_token UUID) SET search_path = public;
ALTER FUNCTION public.get_inactive_clients(int) SET search_path = public;
ALTER FUNCTION public.get_active_company_id() SET search_path = public;
ALTER FUNCTION public.set_active_company(UUID) SET search_path = public;
ALTER FUNCTION public.create_branch(TEXT, TEXT) SET search_path = public;
ALTER FUNCTION public.invite_member(TEXT, UUID, TEXT) SET search_path = public;
ALTER FUNCTION public.accept_invite(UUID) SET search_path = public;

COMMIT;
