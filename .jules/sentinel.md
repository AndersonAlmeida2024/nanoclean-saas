## 2026-02-16 - Hardening de Funções SECURITY DEFINER

**Vulnerabilidade:** Funções SQL definidas com `SECURITY DEFINER` sem um `search_path` explícito são vulneráveis a ataques de sequestro de caminho (search-path hijacking). Se um atacante conseguir criar objetos maliciosos em um esquema com nome idêntico aos usados na função, ele pode executar código com privilégios do criador da função.

**Learning:** Em ambientes multi-tenant como o Supabase, onde usuários podem ter permissões de criação em esquemas específicos (ou via bugs em extensões), a falta de `SET search_path = public` é um risco crítico para funções que operam dados sensíveis ou ignoram RLS (como funções de admin).

**Prevention:** Sempre usar `SET search_path = public` (ou os esquemas necessários de forma explícita) em qualquer função `SECURITY DEFINER`. A melhor forma de aplicar isso em funções existentes sem arriscar regressão lógica é via `ALTER FUNCTION name(...) SET search_path = public;`.
