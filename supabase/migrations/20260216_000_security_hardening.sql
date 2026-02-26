-- ============================================================================
-- 🛡️ SECURITY HARDENING: Search Path & Secure Public Sharing
-- ============================================================================

-- 1. SEARCH PATH HIJACKING PROTECTION (PostgreSQL Best Practice)
-- All SECURITY DEFINER functions must have an explicit search_path.
ALTER FUNCTION public.handle_new_user() SET search_path = public;
ALTER FUNCTION public.get_current_user_company_id() SET search_path = public;
ALTER FUNCTION public.get_active_company_id() SET search_path = public;
ALTER FUNCTION public.get_public_appointment(UUID) SET search_path = public;
ALTER FUNCTION public.is_platform_admin() SET search_path = public;
ALTER FUNCTION public.create_branch(TEXT, TEXT) SET search_path = public;
ALTER FUNCTION public.invite_member(TEXT, UUID, TEXT) SET search_path = public;
ALTER FUNCTION public.accept_invite(UUID) SET search_path = public;
ALTER FUNCTION public.switch_company(UUID) SET search_path = public;

-- 2. SECURE PUBLIC SHARING FOR INSPECTIONS (Privacy-First)
-- Add public_token to service_inspections for secure, non-guessable links.
ALTER TABLE public.service_inspections
ADD COLUMN IF NOT EXISTS public_token UUID DEFAULT gen_random_uuid() UNIQUE;

-- 3. RPC FOR PUBLIC ACCESS (Replacing direct table SELECT)
CREATE OR REPLACE FUNCTION public.get_public_inspection(p_token UUID)
RETURNS JSONB AS $$
DECLARE
    result JSONB;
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
    ) INTO result
    FROM public.service_inspections si
    JOIN public.appointments a ON si.appointment_id = a.id
    JOIN public.clients c ON a.client_id = c.id
    WHERE si.public_token = p_token;

    RETURN result;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public;

-- 4. HARDENING PERMISSIONS
-- Grant access to RPC but revoke direct SELECT from anon role.
GRANT EXECUTE ON FUNCTION public.get_public_inspection(UUID) TO anon;
REVOKE SELECT ON public.service_inspections FROM anon;
