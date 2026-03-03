-- Migration: Hardening SECURITY DEFINER functions
-- Date: 2026-03-03
-- Description: Adds 'SET search_path = public' to SECURITY DEFINER functions to prevent search-path hijacking vulnerabilities.
-- Standardizing with 'SET search_path = public' as per security best practices for PostgreSQL SECURITY DEFINER functions.

DO $$
BEGIN
    -- Standard RPC functions
    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'get_current_user_company_id' AND nspname = 'public') THEN
        ALTER FUNCTION public.get_current_user_company_id() SET search_path = public;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'get_active_company_id' AND nspname = 'public') THEN
        ALTER FUNCTION public.get_active_company_id() SET search_path = public;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'is_platform_admin' AND nspname = 'public') THEN
        ALTER FUNCTION public.is_platform_admin() SET search_path = public;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'get_public_appointment' AND nspname = 'public') THEN
        ALTER FUNCTION public.get_public_appointment(UUID) SET search_path = public;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'handle_new_user' AND nspname = 'public') THEN
        ALTER FUNCTION public.handle_new_user() SET search_path = public;
    END IF;

    -- Administrative and Auth functions
    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'accept_company_invite' AND nspname = 'public') THEN
        ALTER FUNCTION public.accept_company_invite(TEXT) SET search_path = public;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'admin_list_companies' AND nspname = 'public') THEN
        ALTER FUNCTION public.admin_list_companies() SET search_path = public;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'admin_set_company_status' AND nspname = 'public') THEN
        ALTER FUNCTION public.admin_set_company_status(UUID, TEXT) SET search_path = public;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'admin_provision_company' AND nspname = 'public') THEN
        ALTER FUNCTION public.admin_provision_company(TEXT, TEXT, TEXT) SET search_path = public;
    END IF;

    -- Multi-tenant and Membership functions
    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'switch_company' AND nspname = 'public') THEN
        ALTER FUNCTION public.switch_company(UUID) SET search_path = public;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'create_branch' AND nspname = 'public') THEN
        ALTER FUNCTION public.create_branch(TEXT, TEXT) SET search_path = public;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'invite_member' AND nspname = 'public') THEN
        ALTER FUNCTION public.invite_member(TEXT, UUID, TEXT) SET search_path = public;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'accept_invite' AND nspname = 'public') THEN
        ALTER FUNCTION public.accept_invite(TEXT) SET search_path = public;
    END IF;

    -- Business logic functions
    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'calculate_commission_on_complete' AND nspname = 'public') THEN
        ALTER FUNCTION public.calculate_commission_on_complete() SET search_path = public;
    END IF;

    -- Reporting and public access functions
    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'get_inactive_clients' AND nspname = 'public') THEN
        ALTER FUNCTION public.get_inactive_clients(INT) SET search_path = public;
    END IF;

    IF EXISTS (SELECT 1 FROM pg_proc JOIN pg_namespace ON pg_proc.pronamespace = pg_namespace.oid WHERE proname = 'get_public_inspection' AND nspname = 'public') THEN
        ALTER FUNCTION public.get_public_inspection(UUID) SET search_path = public;
    END IF;

END $$;
