## 2026-03-04 - [IDOR and Mass Listing Prevention via RPC]
**Vulnerability:** Public inspection reports were exposed via direct `SELECT` on the `service_inspections` table, allowing anonymous users to potentially iterate over UUIDs (IDOR) or perform Mass Listing.
**Learning:** Even with RLS, allowing direct `SELECT` to the `anon` role on tables with UUID primary keys is risky if the application logic doesn't strictly enforce a "knowledge of token" check. RPCs with `SECURITY DEFINER` provide a cleaner "Security by Design" pattern for public data sharing.
**Prevention:** Always use `SECURITY DEFINER` RPC functions to expose public data and explicitly `REVOKE SELECT` on the underlying tables for the `anon` role. Ensure `search_path` is set for security.
