-- ============================================================================
-- Migration: Security Hardening (PostgreSQL search_path & Public Access)
-- Description: Hardening SECURITY DEFINER functions to prevent search-path hijacking
--              and securing public access to inspection reports via RPC.
-- Author: Sentinel 🛡️
-- ============================================================================

BEGIN;

-- 1. Core Security Functions (search_path hardening)
ALTER FUNCTION public.get_current_user_company_id() SET search_path = public;
ALTER FUNCTION public.get_active_company_id() SET search_path = public;
ALTER FUNCTION public.is_platform_admin() SET search_path = public;

-- 2. Public Access Functions
ALTER FUNCTION public.get_public_appointment(UUID) SET search_path = public;

-- 3. Platform Administration Functions
ALTER FUNCTION public.admin_list_companies() SET search_path = public;
ALTER FUNCTION public.admin_set_company_status(UUID, TEXT) SET search_path = public;
ALTER FUNCTION public.admin_provision_company(TEXT, TEXT, TEXT) SET search_path = public;

-- 4. Multi-tenant Context Functions
ALTER FUNCTION public.switch_company(UUID) SET search_path = public;
ALTER FUNCTION public.create_branch(TEXT, TEXT) SET search_path = public;
ALTER FUNCTION public.invite_member(TEXT, UUID, TEXT) SET search_path = public;
ALTER FUNCTION public.accept_invite(UUID) SET search_path = public;

-- 5. Business Logic & Trigger Functions
ALTER FUNCTION public.calculate_commission_on_complete() SET search_path = public;
ALTER FUNCTION public.get_inactive_clients(INT) SET search_path = public;

-- 6. Secure Public Access for Inspections (Hardening & Privacy)
-- Revogar acesso direto para evitar Mass Listing Leaks
REVOKE SELECT ON public.service_inspections FROM anon;

-- Criar RPC controlado com Privacy-First design
CREATE OR REPLACE FUNCTION public.get_public_inspection(p_token UUID)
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
            'clients', jsonb_build_object('name', c.name)
        )
    ) INTO v_result
    FROM public.service_inspections si
    JOIN public.appointments a ON si.appointment_id = a.id
    JOIN public.clients c ON a.client_id = c.id
    WHERE si.id = p_token;

    RETURN v_result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- Permitir execução anônima apenas via RPC
GRANT EXECUTE ON FUNCTION public.get_public_inspection(UUID) TO anon;

COMMIT;
