-- v2.5 — Remove role 'raja' do conjunto admin (frontend já foi actualizado)
-- Correr no Supabase Studio > SQL Editor

-- ============== Passo 1: identificar policies que ainda referenciam 'raja' ==============
-- Lista todas as policies cujo expression menciona 'raja'.
-- Útil para saberes quais é que precisam de ser refeitas.

SELECT schemaname, tablename, policyname, cmd, roles, qual, with_check
FROM pg_policies
WHERE qual::text ILIKE '%raja%' OR with_check::text ILIKE '%raja%'
ORDER BY tablename, policyname;

-- ============== Passo 2: para cada policy listada acima ==============
-- Substituir 'raja' do array de roles. Template:
--
-- DROP POLICY "<policy_name>" ON <table>;
-- CREATE POLICY "<policy_name>"
--   ON <table> FOR <ALL|SELECT|INSERT|UPDATE|DELETE>
--   TO authenticated
--   USING (EXISTS (
--     SELECT 1 FROM user_roles
--     WHERE user_id = auth.uid()
--       AND role IN ('jnadmin','superadmin')   -- <-- raja removido
--   ))
--   WITH CHECK (EXISTS (...));                 -- (só se a original tinha)
--
-- Tabelas comuns no projecto:
--   card_types, machines, transport, print_locations, globals, pallets, fefco_models
-- Cada uma costuma ter 1-2 policies (uma SELECT, outra ALL/INSERT/UPDATE/DELETE).

-- ============== Passo 3: utilizadores existentes com role 'raja' ==============
-- Saber quem tem role raja (decidir reatribuir para 'jn' / 'user'):
SELECT u.email, ur.role, ur.display_name
FROM user_roles ur
JOIN auth.users u ON u.id = ur.user_id
WHERE ur.role = 'raja';

-- Para reatribuir todos os 'raja' → 'jn' (perdem acesso a admin panel):
-- UPDATE user_roles SET role = 'jn' WHERE role = 'raja';
