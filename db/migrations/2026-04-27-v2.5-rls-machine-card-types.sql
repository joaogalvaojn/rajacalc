-- v2.5 — RLS policies para machine_card_types
-- Correr no Supabase Studio > SQL Editor
-- Opção A é a mais segura (recomendada). Se preferires simples, usa Opção B.

-- ============== Opção A (RECOMENDADA): RLS com policies por role ==============
-- Read: todos os autenticados podem ler (necessário para o filter de máquinas funcionar)
-- Write: apenas raja / jnadmin / superadmin

ALTER TABLE machine_card_types ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "mct_read_authenticated" ON machine_card_types;
CREATE POLICY "mct_read_authenticated"
  ON machine_card_types FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "mct_write_admin" ON machine_card_types;
CREATE POLICY "mct_write_admin"
  ON machine_card_types FOR ALL
  TO authenticated
  USING (EXISTS (
    SELECT 1 FROM user_roles
    WHERE user_id = auth.uid()
      AND role IN ('raja','jnadmin','superadmin')
  ))
  WITH CHECK (EXISTS (
    SELECT 1 FROM user_roles
    WHERE user_id = auth.uid()
      AND role IN ('raja','jnadmin','superadmin')
  ));

-- ============== Opção B (atalho): desligar RLS ==============
-- Se a Opção A não funcionar (ex: user_roles com schema diferente), descomenta:
-- ALTER TABLE machine_card_types DISABLE ROW LEVEL SECURITY;
