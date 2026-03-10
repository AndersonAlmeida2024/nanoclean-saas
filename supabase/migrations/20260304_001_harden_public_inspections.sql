-- SAFE_TO_REAPPLY: YES
-- BREAKING_CHANGE: YES (Switching from Table RLS to RPC for public access)
-- VERSION: v3_security_hardening_inspections
-- ============================================================================
-- BLOCK: REFORÇO DE SEGURANÇA PARA INSPEÇÕES (RPC-ONLY PARA ANON)
-- ============================================================================

-- 1. Garantir que ANON não tenha acesso direto à tabela service_inspections
REVOKE SELECT ON public.service_inspections FROM anon;

-- 2. Criar Função de Acesso Controlado (RPC)
-- Esta função é SECURITY DEFINER para rodar como sistema, mas o ANON só a executa com o ID.
CREATE OR REPLACE FUNCTION public.get_public_inspection(p_id UUID)
RETURNS JSONB AS $$
DECLARE
  v_result JSONB;
BEGIN
  SELECT jsonb_build_object(
    'id', si.id,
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
  WHERE si.id = p_id;

  RETURN v_result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- 3. Permitir que ANON e AUTHENTICATED executem esta função específica
GRANT EXECUTE ON FUNCTION public.get_public_inspection(UUID) TO anon;
GRANT EXECUTE ON FUNCTION public.get_public_inspection(UUID) TO authenticated;
