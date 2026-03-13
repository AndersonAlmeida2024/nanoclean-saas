# 🛡️ Sentinel's Journal - Critical Security Learnings

## 2026-02-16 - RPC Pattern for Public Data and Search Path Hardening
**Vulnerability:** IDOR/Mass Listing on public reports and Search Path Hijacking in SECURITY DEFINER functions.
**Learning:** Direct table access for anonymous users via PostgREST, even with RLS, can expose more metadata than intended and is susceptible to IDOR if filters are not perfectly tuned. Additionally, multiple SECURITY DEFINER functions lacked explicit `search_path` settings, a common but critical oversight in Supabase/PostgreSQL environments.
**Prevention:**
1. Always use `SECURITY DEFINER` RPC functions for public-facing data (anon role), revoking direct table `SELECT` permissions.
2. Every `SECURITY DEFINER` function MUST include `SET search_path = public` (or other intended schemas) to prevent hijacking.
3. Explicitly define returned JSON structure in RPCs to maintain a "Privacy-First" data layer.
