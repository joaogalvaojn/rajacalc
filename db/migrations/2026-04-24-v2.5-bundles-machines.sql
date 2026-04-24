-- v2.5 — Limites de Caixa, Cores e Multi-Select Card Types nas Máquinas
-- Correr no Supabase Studio > SQL Editor (uma vez, em produção e staging)
-- Idempotente: usa IF NOT EXISTS em todas as ops.

BEGIN;

-- 1. machines: 6 colunas para min/max das dimensões interiores da CAIXA (saída)
ALTER TABLE machines ADD COLUMN IF NOT EXISTS min_box_l_mm INTEGER NOT NULL DEFAULT 0;
ALTER TABLE machines ADD COLUMN IF NOT EXISTS max_box_l_mm INTEGER NOT NULL DEFAULT 0;
ALTER TABLE machines ADD COLUMN IF NOT EXISTS min_box_w_mm INTEGER NOT NULL DEFAULT 0;
ALTER TABLE machines ADD COLUMN IF NOT EXISTS max_box_w_mm INTEGER NOT NULL DEFAULT 0;
ALTER TABLE machines ADD COLUMN IF NOT EXISTS min_box_h_mm INTEGER NOT NULL DEFAULT 0;
ALTER TABLE machines ADD COLUMN IF NOT EXISTS max_box_h_mm INTEGER NOT NULL DEFAULT 0;

-- 2. machines: capacidade de cores (0 = sem limite)
ALTER TABLE machines ADD COLUMN IF NOT EXISTS max_colors INTEGER NOT NULL DEFAULT 0;

-- 3. junction: machine_card_types (multi-select, vazio = aceita tudo)
CREATE TABLE IF NOT EXISTS machine_card_types (
  machine_id   TEXT NOT NULL REFERENCES machines(id) ON DELETE CASCADE,
  card_type_id TEXT NOT NULL REFERENCES card_types(id) ON DELETE CASCADE,
  PRIMARY KEY (machine_id, card_type_id)
);

COMMIT;

-- Verificação rápida (correr fora do BEGIN, opcional):
-- SELECT column_name FROM information_schema.columns WHERE table_name='machines' AND column_name LIKE '%box%' OR column_name='max_colors';
-- SELECT * FROM machine_card_types LIMIT 5;
