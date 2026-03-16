## 2026-02-16 - RPC Hardening for Public Reports
**Vulnerability:** IDOR and Mass Listing risk in public report pages due to direct table SELECT access for anonymous users.
**Learning:** Even with UUIDs, allowing 'anon' role direct SELECT permissions on business tables exposes the schema and allows potential data harvesting.
**Prevention:** Always use SECURITY DEFINER RPC functions with 'SET search_path = public' to expose specific data to anonymous users, and explicitly revoke direct SELECT permissions on the underlying tables.
