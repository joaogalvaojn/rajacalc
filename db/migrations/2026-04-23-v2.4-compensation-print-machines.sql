-- v2.4 — Compensação, Print Zones, Limites de Máquina
-- Correr no Supabase Studio > SQL Editor (uma vez, em produção e staging)

BEGIN;

-- 1. card_types: adicionar compensation_mm e backfill com thickness_mm
ALTER TABLE card_types
  ADD COLUMN IF NOT EXISTS compensation_mm NUMERIC NOT NULL DEFAULT 0;

UPDATE card_types
SET compensation_mm = thickness_mm
WHERE compensation_mm = 0;

-- 2. machines: 4 limites; 0 = sem limite
ALTER TABLE machines ADD COLUMN IF NOT EXISTS min_width_mm  INTEGER NOT NULL DEFAULT 0;
ALTER TABLE machines ADD COLUMN IF NOT EXISTS max_width_mm  INTEGER NOT NULL DEFAULT 0;
ALTER TABLE machines ADD COLUMN IF NOT EXISTS min_length_mm INTEGER NOT NULL DEFAULT 0;
ALTER TABLE machines ADD COLUMN IF NOT EXISTS max_length_mm INTEGER NOT NULL DEFAULT 0;

-- 3. fefco_models: print_zones JSONB; NULL = overlay desligado
ALTER TABLE fefco_models ADD COLUMN IF NOT EXISTS print_zones JSONB NULL;

COMMIT;
