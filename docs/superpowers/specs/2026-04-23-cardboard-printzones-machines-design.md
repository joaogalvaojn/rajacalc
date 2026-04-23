# RajaPACK Calculator v2.4 — Compensação, Print Zones e Limites de Máquina

**Data:** 2026-04-23
**Versão alvo:** v2.4.0
**Ficheiro alvo:** `RajaPACK_Calculator_v2.3.0_1.html` → `RajaPACK_Calculator_v2.4.0_1.html`

## 1. Contexto e objetivo

Esta release introduz três correções/melhorias acumuladas no calculator:

1. **Separar "compensação" de "espessura"** na tabela de cartões — a variável `e` nas fórmulas FEFCO passa a representar compensação (não espessura literal), o que reflecte melhor o que o número significa na prática.
2. **Visualizar áreas de impressão** no SheetSVG (a chapa plana), com um placeholder "□ LOGO" sobre os painéis afectados pelo print location seleccionado.
3. **Validar a chapa contra os limites físicos da máquina** — adicionar largura/comprimento mínimo e máximo a cada máquina e filtrar o dropdown da calculadora para apenas mostrar máquinas compatíveis com a chapa actual.

Todas as alterações são aditivas e backward-compatible com dados existentes (defaults seguros + backfill).

## 2. Schema (Supabase)

### 2.1 `card_types` — nova coluna `compensation_mm`

```sql
ALTER TABLE card_types
  ADD COLUMN compensation_mm NUMERIC NOT NULL DEFAULT 0;

-- backfill: nas linhas existentes, copiar thickness_mm para compensation_mm
-- para preservar o comportamento actual da app
UPDATE card_types
SET compensation_mm = thickness_mm
WHERE compensation_mm = 0;
```

`thickness_mm` mantém-se na DB e na UI (passa a ser display informativo).

**⚠️ Ordem de migração crítica:** o `ALTER TABLE` e o `UPDATE ... SET compensation_mm = thickness_mm` têm de correr juntos (mesmo deploy SQL). Se o `UPDATE` for esquecido, todas as linhas existentes ficam com `compensation_mm = 0` e o pricing usará `e = 0` nas fórmulas, dando chapas erradas. O fallback `?? r.thickness_mm` no mapper (secção 4.1) só protege contra DB pré-`ALTER` (campo ausente do JSON), não contra `UPDATE` esquecido.

### 2.2 `machines` — 4 colunas de limite

```sql
ALTER TABLE machines ADD COLUMN min_width_mm  INTEGER NOT NULL DEFAULT 0;
ALTER TABLE machines ADD COLUMN max_width_mm  INTEGER NOT NULL DEFAULT 0;
ALTER TABLE machines ADD COLUMN min_length_mm INTEGER NOT NULL DEFAULT 0;
ALTER TABLE machines ADD COLUMN max_length_mm INTEGER NOT NULL DEFAULT 0;
```

Convenção: **`0` = sem limite** (semântica simples; evita NULLs e mantém retrocompat — todas as máquinas existentes ficam "ilimitadas" até o admin preencher).

### 2.3 `fefco_models` — nova coluna `print_zones`

```sql
ALTER TABLE fefco_models ADD COLUMN print_zones JSONB NULL;
```

Convenção: **`NULL` = overlay desligado** para esse modelo (não é erro; útil para divisórias e peças sem face de impressão).

## 3. Modelo de dados — `print_zones`

### 3.1 Schema JSON

```json
{
  "<print_code>": [{"l": <lIdx>, "w": <wIdx>}, ...],
  ...
}
```

- **Chave**: código da tabela `print_locations` em string (`"12"`, `"13"`, `"21"`, ...).
- **Valor**: array de coordenadas de painel `{l, w}` onde:
  - `l` = índice em `panels_l` (0-based, 0 = painel mais à esquerda da chapa)
  - `w` = índice em `panels_w` (0-based, 0 = painel mais acima da chapa)

### 3.2 Wildcard

Para "Full Size" (código 21) e similares, em vez de listar todos os painéis:

```json
{ "21": "*" }
```

`"*"` expande em runtime para todos os painéis **body** do modelo, excluindo os painéis identificados como cola/aba (nomes: `"Glue"`, `"G"`, `"Pat"`, `"Flap"`, `"Aba"`).

### 3.3 `print_zones` para os 13 FEFCOs default

Estes mappings são **ponto de partida**. O admin deve revê-los na UI durante a fase de aceitação. A estrutura típica de um Americano (FEFCO 200/201/202/203/204) é:

- `panels_l = [Glue(0), W(1), L(2), W(3), L(4)]`
- `panels_w = [TopFlap(0), H(1), BottomFlap(2)]`

| FEFCO | Top (12/22) | Front (13/23) | 2 Sides (14/24) | Top Inside (15/25) | Front+Back (16/26) | Full (21) |
|-------|-------------|---------------|-----------------|---------------------|---------------------|-----------|
| **200** | `[{l:1,w:0},{l:2,w:0},{l:3,w:0},{l:4,w:0}]` | `[{l:2,w:1}]` | `[{l:1,w:1},{l:3,w:1}]` | — | `[{l:2,w:1},{l:4,w:1}]` | `*` |
| **201** | `[{l:1,w:0},{l:2,w:0},{l:3,w:0},{l:4,w:0}]` | `[{l:2,w:1}]` | `[{l:1,w:1},{l:3,w:1}]` | `[{l:1,w:2},{l:2,w:2},{l:3,w:2},{l:4,w:2}]` | `[{l:2,w:1},{l:4,w:1}]` | `*` |
| **202** | abas em `w:0` e `w:2` (4 painéis cada) | `[{l:2,w:1}]` | `[{l:1,w:1},{l:3,w:1}]` | abas em `w:2` | `[{l:2,w:1},{l:4,w:1}]` | `*` |
| **203** | abas em `w:0` e `w:2` | `[{l:2,w:1}]` | `[{l:1,w:1},{l:3,w:1}]` | `w:2` | `[{l:2,w:1},{l:4,w:1}]` | `*` |
| **204** | abas no eixo W | `[{l:2,w:1}]` | `[{l:1,w:1},{l:3,w:1}]` | `w:2` | `[{l:2,w:1},{l:4,w:1}]` | `*` |
| **401** Fundo/Tampa | a definir¹ | a definir¹ | — | — | — | `*` |
| **402** Telescópica | a definir¹ | a definir¹ | a definir¹ | — | — | `*` |
| **409** Cx Planificada | a definir¹ | a definir¹ | a definir¹ | a definir¹ | a definir¹ | `*` |
| **422** Tray | a definir¹ | a definir¹ | a definir¹ | — | — | `*` |
| **427** Mailer box | a definir¹ | a definir¹ | a definir¹ | a definir¹ | a definir¹ | `*` |
| **501** Sleeve | só tem 1 face (`H`) — `[{l:0,w:0}]` | `[{l:0,w:0}]` | `[{l:1,w:0}]` ou `[{l:2,w:0}]` | — | `[{l:0,w:0},{l:2,w:0}]` | `*` |
| **933** Divisória | `print_zones = NULL` (sem face de impressão) | — | — | — | — | — |

¹ Para os FEFCOs marcados como **"a definir"**: na implementação, são inseridos com `print_zones = { "21": "*" }` apenas (Full Size funciona; outros códigos retornam zero overlay = comportamento gracioso, sem erros). O admin afina os outros códigos na UI durante QA, com a ajuda do bloco de help text na admin tab.

## 4. Alterações no código (`RajaPACK_Calculator_v2.4.0_1.html`)

### 4.1 Mappers (snake_case ↔ camelCase)

```js
const mCT = r => ({
  cardTypeId:r.id, name:r.name, flute:r.flute,
  thicknessMm:+r.thickness_mm,
  compensationMm:+(r.compensation_mm ?? r.thickness_mm),  // fallback se DB pré-migração
  pricePerM2:+r.price_per_m2,
  flapOffsetMm:+(r.flap_offset_mm||0),
  active:r.active!==false
});
const uCT = r => ({
  id:r.cardTypeId, name:r.name, flute:r.flute,
  thickness_mm:r.thicknessMm,
  compensation_mm:r.compensationMm,
  price_per_m2:r.pricePerM2,
  flap_offset_mm:r.flapOffsetMm||0,
  active:r.active!==false
});

const mMC = r => ({
  machineId:r.id, name:r.name, flexoSize:r.flexo_size,
  costPerUnit:+r.cost_per_unit, setupCost:+r.setup_cost,
  minWidthMm:+(r.min_width_mm||0),  maxWidthMm:+(r.max_width_mm||0),
  minLengthMm:+(r.min_length_mm||0), maxLengthMm:+(r.max_length_mm||0)
});
const uMC = r => ({
  id:r.machineId, name:r.name, flexo_size:r.flexoSize,
  cost_per_unit:r.costPerUnit, setup_cost:r.setupCost,
  min_width_mm:r.minWidthMm||0,  max_width_mm:r.maxWidthMm||0,
  min_length_mm:r.minLengthMm||0, max_length_mm:r.maxLengthMm||0
});

// fefcoModels mantém o mapping identidade (x=>x); print_zones é tratado em runtime.
```

### 4.2 Defaults (`D_CT`, `D_MC`, `D_FM`)

- **`D_CT`**: cada cartão ganha `compensationMm` igual ao `thicknessMm` actual (preserva comportamento). Ex: `{cardTypeId:"75", ..., thicknessMm:7, compensationMm:7, ...}`.
- **`D_MC`**: as 3 máquinas default ganham os 4 limites a `0`.
- **`D_FM`**: cada um dos 13 FEFCOs ganha `print_zones` conforme tabela 3.3.

### 4.3 Pricing useMemo — alteração mínima

```js
// antes:
const comp = ct.thicknessMm;
// depois:
const comp = ct.compensationMm;
```

Tudo o resto do `useMemo` mantém-se. `e` continua a ser o 4º parâmetro nas fórmulas FEFCO, só muda a fonte do valor (compensação em vez de espessura).

### 4.4 Filtragem de máquinas

Helper novo:

```js
const machineFits = (m, shL, shW) => {
  const fitsAxis = (L, W) =>
    (m.maxLengthMm===0 || L <= m.maxLengthMm) &&
    (m.minLengthMm===0 || L >= m.minLengthMm) &&
    (m.maxWidthMm===0  || W <= m.maxWidthMm)  &&
    (m.minWidthMm===0  || W >= m.minWidthMm);
  return fitsAxis(shL, shW) || fitsAxis(shW, shL);  // testa ambas as orientações
};
```

Dentro do `useMemo` de pricing, depois de calcular `shL`/`shW`:

```js
const availMachines = (shL > 0 && shW > 0)
  ? machines.filter(m => machineFits(m, shL, shW))
  : machines;
```

**Importante:** `availMachines` precisa de ser adicionado ao objecto retornado pelo `useMemo` de pricing — o return actual é `return { ...main, sheetL:shL, sheetW:shW, ..., bpp, optDown, optUp, cDown, cUp }`. Adicionar `availMachines` a essa lista.

No painel esquerdo, o `<select>` de Machine itera `pricing.availMachines`. Se a máquina actualmente seleccionada (`c.machineId`) não estiver na lista filtrada:
- **Auto-fallback** para `availMachines[0]`.
- Mostrar badge laranja "Máquina ajustada automaticamente" junto ao select.

Se `availMachines.length === 0`:
- Banner vermelho na price breakdown: **"Nenhuma máquina disponível para chapa de XxY mm"**.
- `pricing` retorna `null` (sem preço calculado).

### 4.5 SheetSVG — overlay de print zones

Novo helper:

```js
const BODY_PANEL_NAMES = new Set(); // pré-calculado por modelo (exclui Glue/G/Pat/Flap/Aba)
const NON_BODY = new Set(["Glue","G","Pat","Flap","Aba"]);

function parsePrintZones(rawJson, code, panelsL, panelsW) {
  if (rawJson == null) return [];
  let zones;
  try {
    const obj = typeof rawJson === "string" ? JSON.parse(rawJson) : rawJson;
    const v = obj[String(code)];
    if (!v) return [];
    if (v === "*") {
      // expandir em todos os painéis body
      zones = [];
      panelsL.forEach((pl, li) => {
        if (NON_BODY.has(pl.n)) return;
        panelsW.forEach((pw, wi) => {
          if (NON_BODY.has(pw.n)) return;
          zones.push({ l: li, w: wi });
        });
      });
    } else if (Array.isArray(v)) {
      zones = v.filter(z =>
        Number.isInteger(z.l) && Number.isInteger(z.w) &&
        z.l >= 0 && z.l < panelsL.length &&
        z.w >= 0 && z.w < panelsW.length
      );
    } else {
      zones = [];
    }
  } catch (e) {
    console.warn("print_zones parse error", e);
    return [];
  }
  return zones;
}
```

Dentro de `SheetSVG`, depois de desenhar todos os painéis e linhas de corte, novos props `printZones`, `printCode`, `printSize` ('M' | 'L'), e novo loop:

```js
const zones = parsePrintZones(printZones, printCode, panelsL, panelsW);
zones.forEach(z => {
  // calcular posição em coords SVG do painel (z.l, z.w)
  let x0 = ox, y0 = oy;
  for (let i = 0; i < z.l; i++) x0 += Math.max(panelsL[i].s * sc, 1);
  for (let j = 0; j < z.w; j++) y0 += Math.max(panelsW[j].s * sc, 1);
  const pw = Math.max(panelsL[z.l].s * sc, 1);
  const ph = Math.max(panelsW[z.w].s * sc, 1);

  // M = 50% da área total → sqrt(0.5) ≈ 70.71% por lado, centrado
  const isM = printSize === "M";
  const pad = isM ? (1 - Math.sqrt(0.5)) / 2 : 0;  // ≈ 0.1464 → área = 50% do painel
  const px = x0 + pw * pad;
  const py = y0 + ph * pad;
  const rectW = pw * (1 - 2*pad);
  const rectH = ph * (1 - 2*pad);

  if (rectW < 8 || rectH < 8) return; // demasiado pequeno para desenhar

  els.push(<rect key={k()} x={px} y={py} width={rectW} height={rectH}
    fill="rgba(0,118,206,0.08)" stroke={T.pri}
    strokeWidth="1" strokeDasharray="4 3"/>);
  const fs = Math.min(11, Math.min(rectW, rectH) * 0.25);
  if (fs >= 7) {
    els.push(<text key={k()} x={px + rectW/2} y={py + rectH/2 + fs*0.35}
      textAnchor="middle" fill={T.priD} fontSize={fs} fontWeight="700">
      □ LOGO
    </text>);
  }
});
```

`printSize` deriva-se da linha seleccionada da tabela `print_locations`: o campo `size` é `"M"` ou `"L"` (`"M/L"` no código `00` significa "sem impressão" → não desenha overlay).

### 4.6 Admin UI

**Tab Cardboard** — adicionar coluna `compensationMm`:

```js
{key:"compensationMm", label:"Compensação (mm)", num:true, def:0}
```

A coluna `thicknessMm` muda label para `"Espessura (info)"` para clarificar que já não entra na fórmula.

**Tab Machines** — adicionar 4 colunas:

```js
{key:"minWidthMm",  label:"W min",  num:true, def:0},
{key:"maxWidthMm",  label:"W max",  num:true, def:0},
{key:"minLengthMm", label:"L min",  num:true, def:0},
{key:"maxLengthMm", label:"L max",  num:true, def:0},
```

Nota debaixo do tab: *"0 = sem limite"*.

**Tab FEFCO Models** — adicionar coluna `print_zones`:

```js
{key:"print_zones", label:"Print Zones (JSON)"}
```

Bloco de ajuda alargado debaixo da tabela (substitui o existente sobre fórmulas, ou complementa-o):

```
Print Zones (JSON) — define onde aparecem as áreas de impressão na chapa.

Formato: { "<código_print_location>": [{"l":<idx>, "w":<idx>}, ...] }
  • <código> = código da tabela Print Locations (ex: "13" = Front)
  • l = índice do painel em panels_l (0 = primeiro à esquerda)
  • w = índice do painel em panels_w (0 = topo)
  • Cada {l,w} marca um rectângulo onde aparece o "□ LOGO"

Wildcard:
  • "*" no valor → todos os painéis body do modelo
    Ex: { "21": "*" }   // Full Size pinta toda a caixa
  • Excluí Glue/G/Pat/Flap/Aba (painéis de cola e abas)

Valor especial:
  • print_zones = NULL  → desliga completamente o overlay para este modelo
    (não é erro; útil para divisórias e peças sem face de impressão)

Exemplo (FEFCO 201, Americano RSC):
{
  "12": [{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],
  "13": [{"l":2,"w":1}],
  "14": [{"l":1,"w":1},{"l":3,"w":1}],
  "16": [{"l":2,"w":1},{"l":4,"w":1}],
  "21": "*"
}
```

## 5. Validação ao gravar (admin)

- **`compensation_mm`** — aceita `>= 0`. Vazio → `def = 0` (admin preenche manualmente).
- **Limites de máquina** — aceita `>= 0`. Se `min > max` (e ambos `> 0`), aviso laranja inline mas grava à mesma (decisão do admin).
- **`print_zones`** — `JSON.parse` ao gravar. Se falhar, não grava e mostra erro vermelho debaixo do campo. Aceita `null` literal e string vazia (ambos → `NULL` na DB).

## 6. Versionamento

- `BUILD_VERSION` (linha ~40) bump para `"v2.4.0-260423"` (ou data do release real).
- Filename: `RajaPACK_Calculator_v2.4.0_1.html` (mantém convenção).
- O ficheiro v2.3 fica no repo (não é apagado) — permite rollback rápido.

## 7. Plano de smoke-test (QA manual)

Sem suite automatizada. A validação é manual no browser:

1. Aplicar as 3 migrações SQL na Supabase (staging primeiro se existir).
2. Login como admin → verificar que os novos campos aparecem em Cardboard, Machines, FEFCO Models.
3. Em Cardboard, escolher "Duplo Branco" (BC, espessura 7mm) → confirmar que `compensationMm` está populado a 7 (do backfill).
4. Calcular caixa **300×200×150** com FEFCO 201, cartão 75, qty 500 → preço **deve ser idêntico ao da v2.3** (zero regressão de preço).
5. Em Machines, definir limites na M1 (Flexo Small): max 800×600. Voltar à calculadora, aumentar dimensões da caixa para forçar chapa > 800mm → M1 desaparece do dropdown e (se estava selecionada) mostra badge "Máquina ajustada automaticamente".
6. Fazer chapa enorme que não cabe em nenhuma → ver banner vermelho "Nenhuma máquina disponível".
7. Selecionar print location **13 (Front)** → ver "□ LOGO" no painel L central da chapa.
8. Mudar para print location **21 (Full Size)** → ver "□ LOGO" em todos os painéis body.
9. Mudar para print location **00 (Without Printing)** → nenhum overlay.
10. Mudar para FEFCO **933 (Divisória, `print_zones = null`)** → nenhum overlay, sem erros na consola.
11. Em FEFCO Models, editar `print_zones` de um modelo com JSON inválido → erro inline, não grava.

## 8. Decisões registadas

| # | Decisão | Justificação |
|---|---------|--------------|
| D1 | `compensation_mm` é coluna nova; `thickness_mm` mantém-se como display | Separa dois conceitos que estavam misturados sem partir dados existentes |
| D2 | `0 = sem limite` em `machines` | Mais simples que NULL, evita valores especiais no JS, retrocompatível |
| D3 | `print_zones = NULL` desliga overlay | Degradação graciosa — divisórias e peças sem face de impressão não geram erro |
| D4 | Wildcard `"*"` para "Full Size" | Evita listar dezenas de painéis manualmente; expande em runtime |
| D5 | Filtro de máquinas testa ambas as orientações da chapa | Realista — uma chapa 800×400 cabe numa máquina 600×900 se for rodada |
| D6 | Auto-fallback para `availMachines[0]` quando a selecionada deixa de caber | UX — evita o utilizador ficar bloqueado num estado inválido |
| D7 | M = 50% da área total (≈ 70.71% por lado, sqrt(0.5)) | Interpretação adoptada; representa visualmente que o cliché ocupa metade do painel |
| D8 | Print zones data-driven (sem convenção hardcoded por nome de painel) | Filosofia consistente com o resto do app (FEFCOs já são totalmente data-driven) |
| D9 | Bump de versão minor (2.3 → 2.4) | Adiciona campos com migração de DB — não é só patch |

## 9. Fora de âmbito (não faz parte desta release)

- Auditoria de segurança geral (RLS de `fefco_models`, hardcoded Supabase keys, AI key exposed em browser) — fica para sessão separada.
- Suporte para upload de logo real do cliente (em vez de placeholder "□ LOGO").
- Validação de máquinas vs custo (escolher a máquina **mais barata** entre as compatíveis em vez de manter selecção do utilizador).
- Refactor estrutural do ficheiro único.
- Migração para SDK `@supabase/supabase-js` em vez dos `fetch()` à mão.
