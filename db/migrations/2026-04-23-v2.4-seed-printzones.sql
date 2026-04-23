-- v2.4 — Seed print_zones para FEFCOs default (200-204, 401, 402, 409, 422, 427, 501)
-- Correr DEPOIS da primeira migração (que cria a coluna).
-- Só preenche linhas com print_zones IS NULL (não sobrescreve valores manualmente editados).
-- FEFCO 933 (Divisória) fica NULL propositadamente — não tem face de impressão.

BEGIN;

-- FEFCO 200 (Semi-Americano) — sem 15/25 (só tem 2 painéis_w)
UPDATE fefco_models SET print_zones = '{
  "12":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],
  "13":[{"l":2,"w":1}],
  "14":[{"l":1,"w":1},{"l":3,"w":1}],
  "16":[{"l":2,"w":1},{"l":4,"w":1}],
  "21":"*",
  "22":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],
  "23":[{"l":2,"w":1}],
  "24":[{"l":1,"w":1},{"l":3,"w":1}],
  "26":[{"l":2,"w":1},{"l":4,"w":1}]
}'::jsonb WHERE id = '200' AND print_zones IS NULL;

-- FEFCO 201 (Americano RSC) — 11 codes
UPDATE fefco_models SET print_zones = '{
  "12":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],
  "13":[{"l":2,"w":1}],
  "14":[{"l":1,"w":1},{"l":3,"w":1}],
  "15":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],
  "16":[{"l":2,"w":1},{"l":4,"w":1}],
  "21":"*",
  "22":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],
  "23":[{"l":2,"w":1}],
  "24":[{"l":1,"w":1},{"l":3,"w":1}],
  "25":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],
  "26":[{"l":2,"w":1},{"l":4,"w":1}]
}'::jsonb WHERE id = '201' AND print_zones IS NULL;

-- FEFCO 202 (Abas iguais) — mesma estrutura que 201
UPDATE fefco_models SET print_zones = '{
  "12":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],
  "13":[{"l":2,"w":1}],
  "14":[{"l":1,"w":1},{"l":3,"w":1}],
  "15":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],
  "16":[{"l":2,"w":1},{"l":4,"w":1}],
  "21":"*",
  "22":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],
  "23":[{"l":2,"w":1}],
  "24":[{"l":1,"w":1},{"l":3,"w":1}],
  "25":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],
  "26":[{"l":2,"w":1},{"l":4,"w":1}]
}'::jsonb WHERE id = '202' AND print_zones IS NULL;

-- FEFCO 203 (Abas a sobrepor)
UPDATE fefco_models SET print_zones = '{
  "12":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],
  "13":[{"l":2,"w":1}],
  "14":[{"l":1,"w":1},{"l":3,"w":1}],
  "15":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],
  "16":[{"l":2,"w":1},{"l":4,"w":1}],
  "21":"*",
  "22":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],
  "23":[{"l":2,"w":1}],
  "24":[{"l":1,"w":1},{"l":3,"w":1}],
  "25":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],
  "26":[{"l":2,"w":1},{"l":4,"w":1}]
}'::jsonb WHERE id = '203' AND print_zones IS NULL;

-- FEFCO 204 (Abas por comp.)
UPDATE fefco_models SET print_zones = '{
  "12":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],
  "13":[{"l":2,"w":1}],
  "14":[{"l":1,"w":1},{"l":3,"w":1}],
  "15":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],
  "16":[{"l":2,"w":1},{"l":4,"w":1}],
  "21":"*",
  "22":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],
  "23":[{"l":2,"w":1}],
  "24":[{"l":1,"w":1},{"l":3,"w":1}],
  "25":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],
  "26":[{"l":2,"w":1},{"l":4,"w":1}]
}'::jsonb WHERE id = '204' AND print_zones IS NULL;

-- FEFCOs com mappings customizados/incompletos — só Full Size (admin afina depois via UI)
UPDATE fefco_models SET print_zones = '{"21":"*"}'::jsonb
  WHERE id IN ('401','402','409','422','427') AND print_zones IS NULL;

-- FEFCO 501 (Sleeve) — só tem 1 linha de painéis_w (H), 5 painéis_l (L,W,L,W,G)
UPDATE fefco_models SET print_zones = '{
  "13":[{"l":0,"w":0}],
  "14":[{"l":1,"w":0}],
  "16":[{"l":0,"w":0},{"l":2,"w":0}],
  "21":"*",
  "23":[{"l":0,"w":0}],
  "24":[{"l":1,"w":0}],
  "26":[{"l":0,"w":0},{"l":2,"w":0}]
}'::jsonb WHERE id = '501' AND print_zones IS NULL;

-- FEFCO 933 (Divisória): fica NULL (sem face de impressão) — não tocar.

COMMIT;

-- Verificação rápida (correr fora do BEGIN, opcional):
-- SELECT id, name, print_zones IS NULL AS sem_zones, jsonb_object_keys(print_zones) AS codigos
-- FROM fefco_models WHERE id IN ('200','201','501','933') ORDER BY id;
