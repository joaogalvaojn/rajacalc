-- v2.5 — Transport: pricing tiers por nº de paletes
-- Correr no Supabase Studio > SQL Editor (uma vez, em produção e staging)
--
-- Lógica: ≥22 paletes usa cost_22, ≥12 usa cost_12, senão cost.
-- 0 = fallback ao tier anterior (permite ativar tiers por distrito gradualmente).

BEGIN;

ALTER TABLE transport ADD COLUMN IF NOT EXISTS cost_12 NUMERIC NOT NULL DEFAULT 0;
ALTER TABLE transport ADD COLUMN IF NOT EXISTS cost_22 NUMERIC NOT NULL DEFAULT 0;

COMMIT;
