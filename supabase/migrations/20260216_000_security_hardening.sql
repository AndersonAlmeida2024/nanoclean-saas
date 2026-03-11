-- ============================================================================
-- Migration: Security Hardening (PostgreSQL search_path)
-- Description: Hardening SECURITY DEFINER functions to prevent search-path hijacking.
-- This method (ALTER FUNCTION) is safe and prevents logic regressions.
-- Author: Sentinel 🛡️
-- ============================================================================

-- 1. Core Security Functions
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
