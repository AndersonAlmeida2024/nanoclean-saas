-- DEPENDS_ON: 20260202_003_v3_security_hardening.sql
-- SAFE_TO_REAPPLY: YES
-- BREAKING_CHANGE: YES (Switching from Table RLS to RPC for inspections)
-- VERSION: v4_security_hardening_inspections
-- ============================================================================
-- BLOCK 6: REFORÇO DE SEGURANÇA PARA LAUDOS (RPC-ONLY PARA ANON)
-- ============================================================================

-- 1. Remover acesso direto anônimo à tabela de inspeções (Defensivo)
-- Nota: Caso não exista política, o RLS por padrão bloqueia se habilitado,
-- mas revogar o SELECT é uma camada extra de segurança.
REVOKE SELECT ON public.service_inspections FROM anon;

-- 2. Criar Função de Acesso Controlado (RPC) para Laudos
-- Esta função é SECURITY DEFINER para rodar como sistema, permitindo que o ANON
-- acesse apenas os dados de UMA inspeção específica via ID, sem expor a tabela toda.
CREATE OR REPLACE FUNCTION public.get_public_inspection(p_inspection_id UUID)
RETURNS JSONB AS $$
DECLARE
  v_result JSONB;
BEGIN
  SELECT jsonb_build_object(
    'id', si.id,
    'appointment_id', si.appointment_id,
    'company_id', si.company_id,
    'items', si.items,
    'photos_before', si.photos_before,
    'photos_after', si.photos_after,
    'customer_signature', si.customer_signature,
    'created_at', si.created_at,
    'service_type', a.service_type,
    'scheduled_date', a.scheduled_date,
    'scheduled_time', a.scheduled_time,
    'client_name', c.name
  ) INTO v_result
  FROM public.service_inspections si
  JOIN public.appointments a ON si.appointment_id = a.id
  JOIN public.clients c ON a.client_id = c.id
  WHERE si.id = p_inspection_id;

  RETURN v_result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- 3. Permitir que ANON execute apenas esta função específica
GRANT EXECUTE ON FUNCTION public.get_public_inspection(UUID) TO anon;

-- UPDATE DECISION_LOG.md: Decisão 7 - Acesso Público a Laudos via RPC para evitar Mass Listing Leaks.
