# RajaPACK Calculator v2.4 — Plano de Implementação

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implementar 3 alterações ao RajaPACK Calculator v2.3 (compensação separada da espessura, visualização de print zones no SheetSVG, limites min/max de chapa por máquina) e libertar como v2.4.

**Architecture:** Aplicação single-file React (CDN + Babel-standalone) sobre Supabase REST. Alterações aditivas e backward-compatible: SQL ALTER TABLE com defaults seguros + novas colunas em `D_CT`/`D_MC`/`D_FM`. Sem build, sem testes automatizados — verificação é manual no browser.

**Tech Stack:** HTML/JSX inline + React 18 (CDN) + Babel-standalone + Supabase REST (fetch directo, sem SDK). Editor: VS Code com Live Server. SQL: Supabase Studio.

**Spec:** `docs/superpowers/specs/2026-04-23-cardboard-printzones-machines-design.md`

**Nota sobre testes:** Este projecto **não tem framework de testes**. A skill writing-plans assume TDD com testes automatizados — aqui adapta-se substituindo "Run test" por "Smoke-test no browser" conforme descrito em cada tarefa, seguindo o plano da secção 7 do spec. Cada tarefa termina com um commit; estados intermédios entre commits **devem manter o app funcional**.

---

## File Structure

**Created:**
- `db/migrations/2026-04-23-v2.4-compensation-print-machines.sql` — SQL para correr no Supabase Studio
- `RajaPACK_Calculator_v2.4.0_1.html` — cópia da v2.3 com edições incrementais

**Modified:**
- `RajaPACK_Calculator_v2.4.0_1.html` (em todas as tarefas após Task 2)

**Untouched (mantido para rollback):**
- `RajaPACK_Calculator_v2.3.0_1.html`

---

## Task 1: Criar ficheiro de migração SQL

**Files:**
- Create: `db/migrations/2026-04-23-v2.4-compensation-print-machines.sql`

- [ ] **Step 1: Criar o ficheiro com o SQL completo das 3 migrações**

Conteúdo exacto:

```sql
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
```

- [ ] **Step 2: Commit**

```bash
git add db/migrations/2026-04-23-v2.4-compensation-print-machines.sql
git commit -m "db: migration SQL v2.4 (compensação, print_zones, limites de máquina)"
```

---

## Task 2: Aplicar migrações no Supabase (manual)

**Files:** N/A (acção fora do repo)

- [ ] **Step 1: Abrir Supabase Studio**

Navegar para o projecto `qhovtbluajvgpbwtkvqs` (URL hardcoded no HTML), abrir SQL Editor.

- [ ] **Step 2: Colar e correr o SQL de `db/migrations/2026-04-23-v2.4-compensation-print-machines.sql`**

Verificar que o resultado mostra "Success" e nenhum erro.

- [ ] **Step 3: Verificar colunas via Table Editor**

- `card_types` → deve ter coluna `compensation_mm`. Selecionar 1 linha e confirmar que valor = `thickness_mm`.
- `machines` → deve ter `min_width_mm`, `max_width_mm`, `min_length_mm`, `max_length_mm` (todas a 0).
- `fefco_models` → deve ter `print_zones` (todas a NULL).

- [ ] **Step 4: Confirmar (sem commit — não há alteração de ficheiros)**

---

## Task 3: Criar v2.4.0_1.html como cópia de v2.3

**Files:**
- Create: `RajaPACK_Calculator_v2.4.0_1.html` (cópia byte-a-byte de `RajaPACK_Calculator_v2.3.0_1.html`)

- [ ] **Step 1: Copiar o ficheiro**

```bash
cp RajaPACK_Calculator_v2.3.0_1.html RajaPACK_Calculator_v2.4.0_1.html
```

- [ ] **Step 2: Verificar que abre no browser sem erros**

Abrir `RajaPACK_Calculator_v2.4.0_1.html` no browser. Login com utilizador admin existente. Calculadora deve funcionar exatamente como a v2.3.

- [ ] **Step 3: Commit**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "chore: copia v2.3 → v2.4.0_1.html (base para release)"
```

---

## Task 4: Bump BUILD_VERSION para v2.4.0

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (linha 40)

- [ ] **Step 1: Editar BUILD_VERSION**

Find:
```js
const BUILD_VERSION = "v2.3.0-240325";
```

Replace com:
```js
const BUILD_VERSION = "v2.4.0-260423";
```

- [ ] **Step 2: Verificar no browser**

Recarregar `RajaPACK_Calculator_v2.4.0_1.html`. Topo direito da topbar deve mostrar `v2.4.0-260423`.

- [ ] **Step 3: Commit**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "chore: bump BUILD_VERSION → v2.4.0-260423"
```

---

## Task 5: Adicionar `compensationMm` aos defaults `D_CT`

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (linha 147 — array `D_CT`)

- [ ] **Step 1: Substituir o array `D_CT` por versão com `compensationMm` em cada cartão**

Find (linha 147):
```js
const D_CT=[{cardTypeId:"1",name:"Micro s/ Kraft",flute:"E",thicknessMm:1.5,pricePerM2:0.45,flapOffsetMm:0,active:true},{cardTypeId:"10",name:"Fino s/ Kraft",flute:"B",thicknessMm:3,pricePerM2:0.48,flapOffsetMm:0,active:true},{cardTypeId:"15",name:"Fino 2 Krafts",flute:"B",thicknessMm:3,pricePerM2:0.62,flapOffsetMm:0,active:true},{cardTypeId:"30",name:"Largo s/ Kraft",flute:"C",thicknessMm:4,pricePerM2:0.54,flapOffsetMm:0,active:true},{cardTypeId:"35",name:"Largo 2 Krafts",flute:"C",thicknessMm:4,pricePerM2:0.70,flapOffsetMm:0,active:true},{cardTypeId:"70",name:"Duplo s/ Kraft",flute:"BC",thicknessMm:7,pricePerM2:0.72,flapOffsetMm:0,active:true},{cardTypeId:"75",name:"Duplo 2 Krafts",flute:"BC",thicknessMm:7,pricePerM2:0.95,flapOffsetMm:0,active:true},{cardTypeId:"85",name:"Duplo Branco",flute:"BC",thicknessMm:7,pricePerM2:1.05,flapOffsetMm:0,active:true},{cardTypeId:"95",name:"Triplo 2 Krafts",flute:"ABC",thicknessMm:10,pricePerM2:1.25,flapOffsetMm:0,active:true}];
```

Replace com (cada cartão ganha `compensationMm` igual ao `thicknessMm`):
```js
const D_CT=[{cardTypeId:"1",name:"Micro s/ Kraft",flute:"E",thicknessMm:1.5,compensationMm:1.5,pricePerM2:0.45,flapOffsetMm:0,active:true},{cardTypeId:"10",name:"Fino s/ Kraft",flute:"B",thicknessMm:3,compensationMm:3,pricePerM2:0.48,flapOffsetMm:0,active:true},{cardTypeId:"15",name:"Fino 2 Krafts",flute:"B",thicknessMm:3,compensationMm:3,pricePerM2:0.62,flapOffsetMm:0,active:true},{cardTypeId:"30",name:"Largo s/ Kraft",flute:"C",thicknessMm:4,compensationMm:4,pricePerM2:0.54,flapOffsetMm:0,active:true},{cardTypeId:"35",name:"Largo 2 Krafts",flute:"C",thicknessMm:4,compensationMm:4,pricePerM2:0.70,flapOffsetMm:0,active:true},{cardTypeId:"70",name:"Duplo s/ Kraft",flute:"BC",thicknessMm:7,compensationMm:7,pricePerM2:0.72,flapOffsetMm:0,active:true},{cardTypeId:"75",name:"Duplo 2 Krafts",flute:"BC",thicknessMm:7,compensationMm:7,pricePerM2:0.95,flapOffsetMm:0,active:true},{cardTypeId:"85",name:"Duplo Branco",flute:"BC",thicknessMm:7,compensationMm:7,pricePerM2:1.05,flapOffsetMm:0,active:true},{cardTypeId:"95",name:"Triplo 2 Krafts",flute:"ABC",thicknessMm:10,compensationMm:10,pricePerM2:1.25,flapOffsetMm:0,active:true}];
```

- [ ] **Step 2: Commit (estado intermédio funcional — `compensationMm` está nos defaults mas ainda não é usado)**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): add compensationMm aos defaults D_CT (igual a thicknessMm)"
```

---

## Task 6: Atualizar mappers `mCT` e `uCT` para `compensation_mm`

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (linhas 155 e 161)

- [ ] **Step 1: Substituir `mCT`**

Find (linha 155):
```js
const mCT=r=>({cardTypeId:r.id,name:r.name,flute:r.flute,thicknessMm:+r.thickness_mm,pricePerM2:+r.price_per_m2,flapOffsetMm:+(r.flap_offset_mm||0),active:r.active!==false});
```

Replace com:
```js
const mCT=r=>({cardTypeId:r.id,name:r.name,flute:r.flute,thicknessMm:+r.thickness_mm,compensationMm:+(r.compensation_mm??r.thickness_mm),pricePerM2:+r.price_per_m2,flapOffsetMm:+(r.flap_offset_mm||0),active:r.active!==false});
```

(Fallback `?? r.thickness_mm` protege contra DB pré-`ALTER` apenas — não substitui o `UPDATE` da migração SQL.)

- [ ] **Step 2: Substituir `uCT`**

Find (linha 161):
```js
const uCT=r=>({id:r.cardTypeId,name:r.name,flute:r.flute,thickness_mm:r.thicknessMm,price_per_m2:r.pricePerM2,flap_offset_mm:r.flapOffsetMm||0,active:r.active!==false});
```

Replace com:
```js
const uCT=r=>({id:r.cardTypeId,name:r.name,flute:r.flute,thickness_mm:r.thicknessMm,compensation_mm:r.compensationMm,price_per_m2:r.pricePerM2,flap_offset_mm:r.flapOffsetMm||0,active:r.active!==false});
```

- [ ] **Step 3: Commit**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): mCT/uCT lêem e escrevem compensation_mm"
```

---

## Task 7: Mudar pricing useMemo para usar `compensationMm`

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (linha 420)

- [ ] **Step 1: Substituir a linha do `comp`**

Find (linha 420, no início da linha — atenção há outro código a seguir na mesma linha):
```js
    const comp=ct.thicknessMm;const fefco=fefcoModels.find(m=>m.id===c.fefcoId)||fefcoModels[0]||D_FM[0];
```

Replace com:
```js
    const comp=ct.compensationMm;const fefco=fefcoModels.find(m=>m.id===c.fefcoId)||fefcoModels[0]||D_FM[0];
```

- [ ] **Step 2: Smoke-test de regressão de preço**

Recarregar `RajaPACK_Calculator_v2.4.0_1.html` no browser, login admin.
- Calcular caixa **300 × 200 × 150**, FEFCO **201**, cartão **75 (Duplo 2 Krafts)**, qty **500**.
- Anotar preço total e unit price.
- Abrir a v2.3 (`RajaPACK_Calculator_v2.3.0_1.html`) noutro tab, fazer o mesmo cálculo.
- **Os dois preços devem ser idênticos** (porque `compensationMm = thicknessMm` em todos os defaults e o backfill SQL fez o mesmo na DB).

Se forem diferentes: rollback (`git reset --hard HEAD~1`) e investigar.

- [ ] **Step 3: Commit**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): pricing usa compensationMm (= e nas fórmulas FEFCO)"
```

---

## Task 8: Adicionar coluna `Compensação` ao admin Cardboard tab + relabel `Thick`

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (linha 616)

- [ ] **Step 1: Substituir a linha do DataTable Cardboard**

Find (linha 616):
```js
          {adminTab==="Cardboard"&&<DataTable rows={cardTypes} setRows={setCardTypes} idKey="cardTypeId" onSaveRow={saveCT} onDeleteRow={delCT} cols={[{key:"cardTypeId",label:"ID",def:""},{key:"name",label:"Name",def:""},{key:"flute",label:"Flute",def:"B"},{key:"thicknessMm",label:"Thick",num:true,def:3},{key:"pricePerM2",label:"Price/m2",num:true,def:0.5,fmt:EUR},{key:"flapOffsetMm",label:"Patilha +/-",num:true,def:0},{key:"active",label:"Ativo",def:true,opts:["true","false"]}]}/>}
```

Replace com (label de `thicknessMm` muda para `Espessura (info)`; nova coluna `compensationMm` logo a seguir):
```js
          {adminTab==="Cardboard"&&<DataTable rows={cardTypes} setRows={setCardTypes} idKey="cardTypeId" onSaveRow={saveCT} onDeleteRow={delCT} cols={[{key:"cardTypeId",label:"ID",def:""},{key:"name",label:"Name",def:""},{key:"flute",label:"Flute",def:"B"},{key:"thicknessMm",label:"Espessura (info)",num:true,def:3},{key:"compensationMm",label:"Compensação (mm)",num:true,def:0},{key:"pricePerM2",label:"Price/m2",num:true,def:0.5,fmt:EUR},{key:"flapOffsetMm",label:"Patilha +/-",num:true,def:0},{key:"active",label:"Ativo",def:true,opts:["true","false"]}]}/>}
```

- [ ] **Step 2: Smoke-test admin Cardboard**

- Login admin, ir ao tab `Cardboard`.
- Verificar que aparecem **9 colunas** (com "Espessura (info)" e "Compensação (mm)" ambas visíveis).
- Verificar que cada cartão tem `compensationMm` = `thicknessMm` (do backfill SQL).
- Editar `compensationMm` de um cartão (ex: aumentar 1mm), sair do campo → status "Guardado!" no topo.
- Recarregar e verificar que a alteração persistiu.

- [ ] **Step 3: Commit**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): admin Cardboard expõe Compensação separada de Espessura (info)"
```

---

## Task 9: Adicionar 4 limites aos defaults `D_MC`

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (linha 149)

- [ ] **Step 1: Substituir o array `D_MC`**

Find (linha 149):
```js
const D_MC=[{machineId:"M1",name:"Flexo Small",flexoSize:"small",costPerUnit:0.03,setupCost:25},{machineId:"M2",name:"Flexo Medium",flexoSize:"medium",costPerUnit:0.04,setupCost:35},{machineId:"M3",name:"Flexo Large",flexoSize:"large",costPerUnit:0.05,setupCost:50}];
```

Replace com:
```js
const D_MC=[{machineId:"M1",name:"Flexo Small",flexoSize:"small",costPerUnit:0.03,setupCost:25,minWidthMm:0,maxWidthMm:0,minLengthMm:0,maxLengthMm:0},{machineId:"M2",name:"Flexo Medium",flexoSize:"medium",costPerUnit:0.04,setupCost:35,minWidthMm:0,maxWidthMm:0,minLengthMm:0,maxLengthMm:0},{machineId:"M3",name:"Flexo Large",flexoSize:"large",costPerUnit:0.05,setupCost:50,minWidthMm:0,maxWidthMm:0,minLengthMm:0,maxLengthMm:0}];
```

- [ ] **Step 2: Commit (defaults têm campos mas ainda não são usados)**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): D_MC defaults ganham 4 limites (todos a 0 = sem limite)"
```

---

## Task 10: Atualizar mappers `mMC` e `uMC` para os 4 limites

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (linhas 157 e 163)

- [ ] **Step 1: Substituir `mMC`**

Find (linha 157):
```js
const mMC=r=>({machineId:r.id,name:r.name,flexoSize:r.flexo_size,costPerUnit:+r.cost_per_unit,setupCost:+r.setup_cost});
```

Replace com:
```js
const mMC=r=>({machineId:r.id,name:r.name,flexoSize:r.flexo_size,costPerUnit:+r.cost_per_unit,setupCost:+r.setup_cost,minWidthMm:+(r.min_width_mm||0),maxWidthMm:+(r.max_width_mm||0),minLengthMm:+(r.min_length_mm||0),maxLengthMm:+(r.max_length_mm||0)});
```

- [ ] **Step 2: Substituir `uMC`**

Find (linha 163):
```js
const uMC=r=>({id:r.machineId,name:r.name,flexo_size:r.flexoSize,cost_per_unit:r.costPerUnit,setup_cost:r.setupCost});
```

Replace com:
```js
const uMC=r=>({id:r.machineId,name:r.name,flexo_size:r.flexoSize,cost_per_unit:r.costPerUnit,setup_cost:r.setupCost,min_width_mm:r.minWidthMm||0,max_width_mm:r.maxWidthMm||0,min_length_mm:r.minLengthMm||0,max_length_mm:r.maxLengthMm||0});
```

- [ ] **Step 3: Commit**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): mMC/uMC lêem e escrevem os 4 limites de chapa"
```

---

## Task 11: Adicionar helper `machineFits` global

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (logo após o último mapper, linha ~166)

- [ ] **Step 1: Adicionar helper logo a seguir aos mappers, antes do comentário `/* DataTable */`**

Find (linha 166):
```js
const uPA=r=>({id:r.palletTypeId,name:r.name,length_mm:r.lengthMm,width_mm:r.widthMm,max_height_mm:r.maxHeightMm,price:r.price||0,active:r.active!==false});

/* DataTable */
```

Replace com:
```js
const uPA=r=>({id:r.palletTypeId,name:r.name,length_mm:r.lengthMm,width_mm:r.widthMm,max_height_mm:r.maxHeightMm,price:r.price||0,active:r.active!==false});

/* Machine compatibility — chapa cabe nos 4 limites em pelo menos uma orientação? 0 = sem limite */
const machineFits=(m,shL,shW)=>{
  const fits=(L,W)=>(m.maxLengthMm===0||L<=m.maxLengthMm)&&(m.minLengthMm===0||L>=m.minLengthMm)&&(m.maxWidthMm===0||W<=m.maxWidthMm)&&(m.minWidthMm===0||W>=m.minWidthMm);
  return fits(shL,shW)||fits(shW,shL);
};

/* DataTable */
```

- [ ] **Step 2: Commit**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): add helper machineFits (testa ambas orientações da chapa)"
```

---

## Task 12: Calcular `availMachines` no pricing useMemo + adicionar ao return

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (dentro do `useMemo` de pricing — linhas 420-483)

- [ ] **Step 1: Inserir `availMachines` logo a seguir ao cálculo de `shL`/`shW`**

Find (linha 422):
```js
    const shL=evalF(fefco.formula_sl,L,W,H,comp,glueFlap),shW=evalF(fefco.formula_sw,L,W,H,comp,glueFlap);
    const m2=(shL*shW)/1e6;
```

Replace com:
```js
    const shL=evalF(fefco.formula_sl,L,W,H,comp,glueFlap),shW=evalF(fefco.formula_sw,L,W,H,comp,glueFlap);
    const m2=(shL*shW)/1e6;
    const availMachines=(shL>0&&shW>0)?machines.filter(m=>machineFits(m,shL,shW)):machines;
```

- [ ] **Step 2: Adicionar `availMachines` ao return final do useMemo**

Find (linha 482):
```js
    return{...main,sheetL:shL,sheetW:shW,comp,m2,minQty,reqQty,totalPrintArea,ct,flatL,flatW,flatH:fH,flatA:fA,flatB:fB,fitL,fitW,layers:ly,perLayer:fitL*fitW,pal,fefco,glueFlap,panelsL:pnL,panelsW:pnW,bpp,optDown,optUp,cDown,cUp};
```

Replace com:
```js
    return{...main,sheetL:shL,sheetW:shW,comp,m2,minQty,reqQty,totalPrintArea,ct,flatL,flatW,flatH:fH,flatA:fA,flatB:fB,fitL,fitW,layers:ly,perLayer:fitL*fitW,pal,fefco,glueFlap,panelsL:pnL,panelsW:pnW,bpp,optDown,optUp,cDown,cUp,availMachines};
```

- [ ] **Step 3: Commit**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): pricing computa e expõe availMachines"
```

---

## Task 13: Wire dropdown de máquinas com filtro + auto-fallback + erro no-machine

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (linha 569 — select da máquina; linha ~576 — banner de erro/alerta na cardSt da Price Breakdown)

- [ ] **Step 1: Substituir o select de Machine para usar `pricing?.availMachines || machines`**

Find (linha 569):
```js
            <div style={{marginBottom:8}}><div style={lbS}>Machine</div><select style={inS} value={c.machineId} onChange={e=>up("machineId",e.target.value)}>{machines.map(m=><option key={m.machineId} value={m.machineId}>{m.name} ({m.flexoSize})</option>)}</select></div>
```

Replace com:
```js
            <div style={{marginBottom:8}}><div style={lbS}>Machine</div><select style={inS} value={c.machineId} onChange={e=>up("machineId",e.target.value)}>{(pricing?.availMachines||machines).map(m=><option key={m.machineId} value={m.machineId}>{m.name} ({m.flexoSize})</option>)}</select>{pricing&&pricing.availMachines&&pricing.availMachines.length>0&&!pricing.availMachines.find(m=>m.machineId===c.machineId)&&<div style={{fontSize:10,color:T.warn,marginTop:4,fontWeight:600}}>⚠ Máquina ajustada automaticamente (não compatível com a chapa)</div>}</div>
```

- [ ] **Step 2: Adicionar auto-fallback via `useEffect`**

Find (linha 309 — fim do useEffect que carrega dados):
```js
      }).catch(()=>{});
  },[session]);

  /* Save all */
```

Replace com:
```js
      }).catch(()=>{});
  },[session]);

  /* Auto-fallback: se a máquina seleccionada não está em availMachines, escolher a primeira disponível */
  useEffect(()=>{
    if(!pricing||!pricing.availMachines||pricing.availMachines.length===0)return;
    if(!pricing.availMachines.find(m=>m.machineId===c.machineId)){
      up("machineId",pricing.availMachines[0].machineId);
    }
  },[pricing?.availMachines,c.machineId]);

  /* Save all */
```

- [ ] **Step 3: Adicionar banner de erro "Nenhuma máquina disponível" quando `availMachines` está vazio**

Find (linha 578):
```js
              {pricing&&<div style={cardSt}><div style={cardHd}><SecTitle text="Price Breakdown"/><span style={{fontSize:20,fontWeight:900,color:T.priD}}>{EUR(pricing.total)}</span></div><div style={{padding:0}}>
                {pricing.qty!==pricing.reqQty&&<div style={{background:"#fffbeb",padding:"8px 14px",borderBottom:"1px solid #fde68a",fontSize:12,color:"#92400e"}}>Pedido: {pricing.reqQty} → Ajustado para <strong>{pricing.qty}</strong> (paletes completas, min {pricing.minQty})</div>}
```

Replace com:
```js
              {pricing&&<div style={cardSt}><div style={cardHd}><SecTitle text="Price Breakdown"/><span style={{fontSize:20,fontWeight:900,color:T.priD}}>{EUR(pricing.total)}</span></div><div style={{padding:0}}>
                {pricing.availMachines&&pricing.availMachines.length===0&&<div style={{background:"#fef2f2",padding:"10px 14px",borderBottom:"1px solid #fecaca",fontSize:13,color:T.err,fontWeight:600}}>⛔ Nenhuma máquina disponível para chapa de {pricing.sheetL}×{pricing.sheetW} mm</div>}
                {pricing.qty!==pricing.reqQty&&<div style={{background:"#fffbeb",padding:"8px 14px",borderBottom:"1px solid #fde68a",fontSize:12,color:"#92400e"}}>Pedido: {pricing.reqQty} → Ajustado para <strong>{pricing.qty}</strong> (paletes completas, min {pricing.minQty})</div>}
```

(Nota: o banner é informativo — o pricing continua a calcular usando a primeira máquina default. Se o cliente quiser bloquear o cálculo completamente nesse caso, é alteração futura — não está no spec.)

- [ ] **Step 4: Smoke-test com limites na máquina M1**

- Recarregar app, login admin.
- Ir a Admin → Machines, definir em **M1**: `maxWidthMm = 600`, `maxLengthMm = 800`. Sair do campo (autosave).
- Voltar à calculadora. Caixa pequena (`100×80×60`, FEFCO 201) → M1 deve aparecer no dropdown.
- Aumentar para `500×400×300` → chapa fica grande (~1700×1050) → M1 deve **desaparecer** do dropdown e (se M1 estava selecionada) fallback para M2 com badge laranja.
- Definir limites pequenos em todas as máquinas (`maxWidthMm = 100, maxLengthMm = 100` em M1/M2/M3) → ver banner vermelho "Nenhuma máquina disponível...".
- Repor limites a 0 em todas (sem limite).

- [ ] **Step 5: Commit**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): dropdown máquinas filtrado + auto-fallback + erro no-machine"
```

---

## Task 14: Adicionar 4 colunas ao admin Machines tab

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (linha 618)

- [ ] **Step 1: Substituir a linha do DataTable Machines**

Find (linha 618):
```js
          {adminTab==="Machines"&&<DataTable rows={machines} setRows={setMachines} idKey="machineId" onSaveRow={saveMC} onDeleteRow={delMC} cols={[{key:"machineId",label:"ID",def:""},{key:"name",label:"Name",def:""},{key:"flexoSize",label:"Size",def:"small",opts:["small","medium","large"]},{key:"costPerUnit",label:"Cost/u",num:true,def:0.03,fmt:EUR4},{key:"setupCost",label:"Setup",num:true,def:25,fmt:EUR}]}/>}
```

Replace com (4 colunas novas no fim, antes do fecho):
```js
          {adminTab==="Machines"&&<div><DataTable rows={machines} setRows={setMachines} idKey="machineId" onSaveRow={saveMC} onDeleteRow={delMC} cols={[{key:"machineId",label:"ID",def:""},{key:"name",label:"Name",def:""},{key:"flexoSize",label:"Size",def:"small",opts:["small","medium","large"]},{key:"costPerUnit",label:"Cost/u",num:true,def:0.03,fmt:EUR4},{key:"setupCost",label:"Setup",num:true,def:25,fmt:EUR},{key:"minWidthMm",label:"W min",num:true,def:0},{key:"maxWidthMm",label:"W max",num:true,def:0},{key:"minLengthMm",label:"L min",num:true,def:0},{key:"maxLengthMm",label:"L max",num:true,def:0}]}/><div style={{marginTop:8,fontSize:11,color:T.t3}}>0 = sem limite</div></div>}
```

- [ ] **Step 2: Smoke-test**

- Admin → Machines → ver as 4 novas colunas (W min, W max, L min, L max) e a nota "0 = sem limite".
- Editar um valor, sair do campo, recarregar — persiste.

- [ ] **Step 3: Commit**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): admin Machines expõe 4 limites de chapa (com nota 0=sem limite)"
```

---

## Task 15: Adicionar `print_zones` aos defaults `D_FM`

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (linhas 56-69 — array `D_FM`)

- [ ] **Step 1: Substituir o array `D_FM` inteiro**

Find (linhas 56-69 — começa em `const D_FM=[`):
```js
const D_FM=[
  {id:"200",name:"200 Semi-Americano",glue:60,active:true,formula_sl:"L+W+L+W+g",formula_sw:"H+Math.round(W/2+e/2)",panels_l:'[{"expr":"g","n":"Glue"},{"expr":"W","n":"W"},{"expr":"L","n":"L"},{"expr":"W","n":"W"},{"expr":"L","n":"L"}]',panels_w:'[{"expr":"Math.round(W/2+e/2)","n":"Flap"},{"expr":"H","n":"H"}]'},
  {id:"201",name:"201 Americano (RSC)",glue:60,active:true,formula_sl:"L+W+L+W+g",formula_sw:"H+W+e",panels_l:'[{"expr":"g","n":"Glue"},{"expr":"W","n":"W"},{"expr":"L","n":"L"},{"expr":"W","n":"W"},{"expr":"L","n":"L"}]',panels_w:'[{"expr":"Math.round(W/2+e/2)","n":"Flap"},{"expr":"H","n":"H"},{"expr":"Math.round(W/2+e/2)","n":"Flap"}]'},
  {id:"202",name:"202 Abas iguais",glue:60,active:true,formula_sl:"L+W+L+W+g",formula_sw:"H+2*(W+H/2)",panels_l:'[{"expr":"g","n":"Glue"},{"expr":"W","n":"W"},{"expr":"L","n":"L"},{"expr":"W","n":"W"},{"expr":"L","n":"L"}]',panels_w:'[{"expr":"Math.round(W+H/2)","n":"Aba"},{"expr":"H","n":"H"},{"expr":"Math.round(W+H/2)","n":"Aba"}]'},
  {id:"203",name:"203 Abas a sobrepor",glue:60,active:true,formula_sl:"L+W+L+W+g",formula_sw:"H+2*W",panels_l:'[{"expr":"g","n":"Glue"},{"expr":"W","n":"W"},{"expr":"L","n":"L"},{"expr":"W","n":"W"},{"expr":"L","n":"L"}]',panels_w:'[{"expr":"W","n":"Aba"},{"expr":"H","n":"H"},{"expr":"W","n":"Aba"}]'},
  {id:"204",name:"204 Abas por comp.",glue:60,active:true,formula_sl:"L+W+L+W+g",formula_sw:"H+L+e",panels_l:'[{"expr":"g","n":"Glue"},{"expr":"W","n":"W"},{"expr":"L","n":"L"},{"expr":"W","n":"W"},{"expr":"L","n":"L"}]',panels_w:'[{"expr":"Math.round(L/2+e/2)","n":"Flap"},{"expr":"H","n":"H"},{"expr":"Math.round(L/2+e/2)","n":"Flap"}]'},
  {id:"401",name:"401 Fundo/Tampa",glue:0,active:true,formula_sl:"L+H+H+Math.round(0.7*W)",formula_sw:"W+H+W+e",panels_l:'[{"expr":"L","n":"L"},{"expr":"H","n":"H"},{"expr":"H","n":"H"},{"expr":"Math.round(0.7*W)","n":".7W"}]',panels_w:'[{"expr":"W","n":"W"},{"expr":"H","n":"H"},{"expr":"W","n":"W"},{"expr":"e","n":"e"}]'},
  {id:"402",name:"402 Telescopica",glue:0,active:true,formula_sl:"Math.round(L/2+e/2)+H+L+H+Math.round(L/2+e/2)",formula_sw:"Math.round(W/2+e/2)+H+W+H+Math.round(W/2+e/2)",panels_l:'[{"expr":"Math.round(L/2+e/2)","n":"L/2"},{"expr":"H","n":"H"},{"expr":"L","n":"L"},{"expr":"H","n":"H"},{"expr":"Math.round(L/2+e/2)","n":"L/2"}]',panels_w:'[{"expr":"Math.round(W/2+e/2)","n":"W/2"},{"expr":"H","n":"H"},{"expr":"W","n":"W"},{"expr":"H","n":"H"},{"expr":"Math.round(W/2+e/2)","n":"W/2"}]'},
  {id:"409",name:"409 Cx Planificada",glue:0,active:true,formula_sl:"W+H+W+H+H",formula_sw:"L+2*H",panels_l:'[{"expr":"W","n":"W"},{"expr":"H","n":"H"},{"expr":"W","n":"W"},{"expr":"H","n":"H"},{"expr":"H","n":"H"}]',panels_w:'[{"expr":"H","n":"H"},{"expr":"L","n":"L"},{"expr":"H","n":"H"}]'},
  {id:"427",name:"427 Mailer box",glue:0,active:true,formula_sl:"H+W+H+(W+2*e)+(H-2*e)",formula_sw:"2*e+(H-e)+2*e+(H+e)+L+(H+e)+2*e+(H-e)+2*e",panels_l:'[{"expr":"H","n":"H"},{"expr":"W","n":"W"},{"expr":"H","n":"H"},{"expr":"W+2*e","n":"W+"},{"expr":"H-2*e","n":"H"}]',panels_w:'[{"expr":"2*e","n":"2e"},{"expr":"H-e","n":"H"},{"expr":"2*e","n":"2e"},{"expr":"H+e","n":"H+"},{"expr":"L","n":"L"},{"expr":"H+e","n":"H+"},{"expr":"2*e","n":"2e"},{"expr":"H-e","n":"H"},{"expr":"2*e","n":"2e"}]'},
  {id:"422",name:"422 Tray",glue:0,active:true,formula_sl:"2*e+(H-2*e)+2*e+H+L+H+2*e+(H-2*e)+2*e",formula_sw:"H+W+H",panels_l:'[{"expr":"2*e","n":"2e"},{"expr":"H-2*e","n":"H"},{"expr":"2*e","n":"2e"},{"expr":"H","n":"H"},{"expr":"L","n":"L"},{"expr":"H","n":"H"},{"expr":"2*e","n":"2e"},{"expr":"H-2*e","n":"H"},{"expr":"2*e","n":"2e"}]',panels_w:'[{"expr":"H","n":"H"},{"expr":"W","n":"W"},{"expr":"H","n":"H"}]'},
  {id:"501",name:"501 Sleeve",glue:40,active:true,formula_sl:"L+W+L+W+g",formula_sw:"H",panels_l:'[{"expr":"L","n":"L"},{"expr":"W","n":"W"},{"expr":"L","n":"L"},{"expr":"W","n":"W"},{"expr":"g","n":"G"}]',panels_w:'[{"expr":"H","n":"H"}]'},
  {id:"933",name:"933 Divisoria",glue:0,active:true,formula_sl:"Math.max(L,W)",formula_sw:"H",panels_l:'[{"expr":"Math.max(L,W)","n":"L/W"}]',panels_w:'[{"expr":"H","n":"H"}]'},
];
```

Replace com (cada linha ganha `print_zones`; FEFCO 933 fica `null`):
```js
const D_FM=[
  {id:"200",name:"200 Semi-Americano",glue:60,active:true,formula_sl:"L+W+L+W+g",formula_sw:"H+Math.round(W/2+e/2)",panels_l:'[{"expr":"g","n":"Glue"},{"expr":"W","n":"W"},{"expr":"L","n":"L"},{"expr":"W","n":"W"},{"expr":"L","n":"L"}]',panels_w:'[{"expr":"Math.round(W/2+e/2)","n":"Flap"},{"expr":"H","n":"H"}]',print_zones:'{"12":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],"13":[{"l":2,"w":1}],"14":[{"l":1,"w":1},{"l":3,"w":1}],"16":[{"l":2,"w":1},{"l":4,"w":1}],"21":"*","22":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],"23":[{"l":2,"w":1}],"24":[{"l":1,"w":1},{"l":3,"w":1}],"26":[{"l":2,"w":1},{"l":4,"w":1}]}'},
  {id:"201",name:"201 Americano (RSC)",glue:60,active:true,formula_sl:"L+W+L+W+g",formula_sw:"H+W+e",panels_l:'[{"expr":"g","n":"Glue"},{"expr":"W","n":"W"},{"expr":"L","n":"L"},{"expr":"W","n":"W"},{"expr":"L","n":"L"}]',panels_w:'[{"expr":"Math.round(W/2+e/2)","n":"Flap"},{"expr":"H","n":"H"},{"expr":"Math.round(W/2+e/2)","n":"Flap"}]',print_zones:'{"12":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],"13":[{"l":2,"w":1}],"14":[{"l":1,"w":1},{"l":3,"w":1}],"15":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],"16":[{"l":2,"w":1},{"l":4,"w":1}],"21":"*","22":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],"23":[{"l":2,"w":1}],"24":[{"l":1,"w":1},{"l":3,"w":1}],"25":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],"26":[{"l":2,"w":1},{"l":4,"w":1}]}'},
  {id:"202",name:"202 Abas iguais",glue:60,active:true,formula_sl:"L+W+L+W+g",formula_sw:"H+2*(W+H/2)",panels_l:'[{"expr":"g","n":"Glue"},{"expr":"W","n":"W"},{"expr":"L","n":"L"},{"expr":"W","n":"W"},{"expr":"L","n":"L"}]',panels_w:'[{"expr":"Math.round(W+H/2)","n":"Aba"},{"expr":"H","n":"H"},{"expr":"Math.round(W+H/2)","n":"Aba"}]',print_zones:'{"12":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],"13":[{"l":2,"w":1}],"14":[{"l":1,"w":1},{"l":3,"w":1}],"15":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],"16":[{"l":2,"w":1},{"l":4,"w":1}],"21":"*","22":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],"23":[{"l":2,"w":1}],"24":[{"l":1,"w":1},{"l":3,"w":1}],"25":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],"26":[{"l":2,"w":1},{"l":4,"w":1}]}'},
  {id:"203",name:"203 Abas a sobrepor",glue:60,active:true,formula_sl:"L+W+L+W+g",formula_sw:"H+2*W",panels_l:'[{"expr":"g","n":"Glue"},{"expr":"W","n":"W"},{"expr":"L","n":"L"},{"expr":"W","n":"W"},{"expr":"L","n":"L"}]',panels_w:'[{"expr":"W","n":"Aba"},{"expr":"H","n":"H"},{"expr":"W","n":"Aba"}]',print_zones:'{"12":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],"13":[{"l":2,"w":1}],"14":[{"l":1,"w":1},{"l":3,"w":1}],"15":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],"16":[{"l":2,"w":1},{"l":4,"w":1}],"21":"*","22":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],"23":[{"l":2,"w":1}],"24":[{"l":1,"w":1},{"l":3,"w":1}],"25":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],"26":[{"l":2,"w":1},{"l":4,"w":1}]}'},
  {id:"204",name:"204 Abas por comp.",glue:60,active:true,formula_sl:"L+W+L+W+g",formula_sw:"H+L+e",panels_l:'[{"expr":"g","n":"Glue"},{"expr":"W","n":"W"},{"expr":"L","n":"L"},{"expr":"W","n":"W"},{"expr":"L","n":"L"}]',panels_w:'[{"expr":"Math.round(L/2+e/2)","n":"Flap"},{"expr":"H","n":"H"},{"expr":"Math.round(L/2+e/2)","n":"Flap"}]',print_zones:'{"12":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],"13":[{"l":2,"w":1}],"14":[{"l":1,"w":1},{"l":3,"w":1}],"15":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],"16":[{"l":2,"w":1},{"l":4,"w":1}],"21":"*","22":[{"l":1,"w":0},{"l":2,"w":0},{"l":3,"w":0},{"l":4,"w":0}],"23":[{"l":2,"w":1}],"24":[{"l":1,"w":1},{"l":3,"w":1}],"25":[{"l":1,"w":2},{"l":2,"w":2},{"l":3,"w":2},{"l":4,"w":2}],"26":[{"l":2,"w":1},{"l":4,"w":1}]}'},
  {id:"401",name:"401 Fundo/Tampa",glue:0,active:true,formula_sl:"L+H+H+Math.round(0.7*W)",formula_sw:"W+H+W+e",panels_l:'[{"expr":"L","n":"L"},{"expr":"H","n":"H"},{"expr":"H","n":"H"},{"expr":"Math.round(0.7*W)","n":".7W"}]',panels_w:'[{"expr":"W","n":"W"},{"expr":"H","n":"H"},{"expr":"W","n":"W"},{"expr":"e","n":"e"}]',print_zones:'{"21":"*"}'},
  {id:"402",name:"402 Telescopica",glue:0,active:true,formula_sl:"Math.round(L/2+e/2)+H+L+H+Math.round(L/2+e/2)",formula_sw:"Math.round(W/2+e/2)+H+W+H+Math.round(W/2+e/2)",panels_l:'[{"expr":"Math.round(L/2+e/2)","n":"L/2"},{"expr":"H","n":"H"},{"expr":"L","n":"L"},{"expr":"H","n":"H"},{"expr":"Math.round(L/2+e/2)","n":"L/2"}]',panels_w:'[{"expr":"Math.round(W/2+e/2)","n":"W/2"},{"expr":"H","n":"H"},{"expr":"W","n":"W"},{"expr":"H","n":"H"},{"expr":"Math.round(W/2+e/2)","n":"W/2"}]',print_zones:'{"21":"*"}'},
  {id:"409",name:"409 Cx Planificada",glue:0,active:true,formula_sl:"W+H+W+H+H",formula_sw:"L+2*H",panels_l:'[{"expr":"W","n":"W"},{"expr":"H","n":"H"},{"expr":"W","n":"W"},{"expr":"H","n":"H"},{"expr":"H","n":"H"}]',panels_w:'[{"expr":"H","n":"H"},{"expr":"L","n":"L"},{"expr":"H","n":"H"}]',print_zones:'{"21":"*"}'},
  {id:"427",name:"427 Mailer box",glue:0,active:true,formula_sl:"H+W+H+(W+2*e)+(H-2*e)",formula_sw:"2*e+(H-e)+2*e+(H+e)+L+(H+e)+2*e+(H-e)+2*e",panels_l:'[{"expr":"H","n":"H"},{"expr":"W","n":"W"},{"expr":"H","n":"H"},{"expr":"W+2*e","n":"W+"},{"expr":"H-2*e","n":"H"}]',panels_w:'[{"expr":"2*e","n":"2e"},{"expr":"H-e","n":"H"},{"expr":"2*e","n":"2e"},{"expr":"H+e","n":"H+"},{"expr":"L","n":"L"},{"expr":"H+e","n":"H+"},{"expr":"2*e","n":"2e"},{"expr":"H-e","n":"H"},{"expr":"2*e","n":"2e"}]',print_zones:'{"21":"*"}'},
  {id:"422",name:"422 Tray",glue:0,active:true,formula_sl:"2*e+(H-2*e)+2*e+H+L+H+2*e+(H-2*e)+2*e",formula_sw:"H+W+H",panels_l:'[{"expr":"2*e","n":"2e"},{"expr":"H-2*e","n":"H"},{"expr":"2*e","n":"2e"},{"expr":"H","n":"H"},{"expr":"L","n":"L"},{"expr":"H","n":"H"},{"expr":"2*e","n":"2e"},{"expr":"H-2*e","n":"H"},{"expr":"2*e","n":"2e"}]',panels_w:'[{"expr":"H","n":"H"},{"expr":"W","n":"W"},{"expr":"H","n":"H"}]',print_zones:'{"21":"*"}'},
  {id:"501",name:"501 Sleeve",glue:40,active:true,formula_sl:"L+W+L+W+g",formula_sw:"H",panels_l:'[{"expr":"L","n":"L"},{"expr":"W","n":"W"},{"expr":"L","n":"L"},{"expr":"W","n":"W"},{"expr":"g","n":"G"}]',panels_w:'[{"expr":"H","n":"H"}]',print_zones:'{"13":[{"l":0,"w":0}],"14":[{"l":1,"w":0}],"16":[{"l":0,"w":0},{"l":2,"w":0}],"21":"*","23":[{"l":0,"w":0}],"24":[{"l":1,"w":0}],"26":[{"l":0,"w":0},{"l":2,"w":0}]}'},
  {id:"933",name:"933 Divisoria",glue:0,active:true,formula_sl:"Math.max(L,W)",formula_sw:"H",panels_l:'[{"expr":"Math.max(L,W)","n":"L/W"}]',panels_w:'[{"expr":"H","n":"H"}]',print_zones:null},
];
```

- [ ] **Step 2: Commit (estado intermédio — defaults têm `print_zones` mas SheetSVG ainda não usa)**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): D_FM defaults ganham print_zones (Americanos completos, restantes só Full Size)"
```

---

## Task 16: Adicionar `NON_BODY` constant e helper `parsePrintZones`

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (logo após o `evalPanels` na secção "FEFCO FORMULA ENGINE", linha ~53)

- [ ] **Step 1: Inserir constante e helper logo a seguir a `evalPanels`**

Find (linha 53):
```js
const evalPanels=(json,L,W,H,e,g)=>{
  try{
    const arr=typeof json==="string"?JSON.parse(json):json;
    return arr.map(p=>({s:evalF(p.expr||p.s||"0",L,W,H,e,g),n:p.n||""}));
  }catch(err){return[{s:0,n:"?"}];}
};

/* ============ DEFAULT FEFCO MODELS (fallback if DB empty) ============ */
```

Replace com:
```js
const evalPanels=(json,L,W,H,e,g)=>{
  try{
    const arr=typeof json==="string"?JSON.parse(json):json;
    return arr.map(p=>({s:evalF(p.expr||p.s||"0",L,W,H,e,g),n:p.n||""}));
  }catch(err){return[{s:0,n:"?"}];}
};

/* ============ PRINT ZONES ============ */
/* Painéis que NÃO são "body" (excluídos quando print_zones usa wildcard "*") */
const NON_BODY=new Set(["Glue","G","Pat","Flap","Aba"]);
/* Devolve array de {l, w} para o print code dado, ou [] se nenhum/erro */
const parsePrintZones=(rawJson,code,panelsL,panelsW)=>{
  if(rawJson==null)return[];
  let obj;
  try{obj=typeof rawJson==="string"?JSON.parse(rawJson):rawJson;}
  catch(e){console.warn("print_zones parse error",e);return[];}
  const v=obj?.[String(code)];
  if(!v)return[];
  if(v==="*"){
    const out=[];
    panelsL.forEach((pl,li)=>{
      if(NON_BODY.has(pl.n))return;
      panelsW.forEach((pw,wi)=>{
        if(NON_BODY.has(pw.n))return;
        out.push({l:li,w:wi});
      });
    });
    return out;
  }
  if(!Array.isArray(v))return[];
  return v.filter(z=>Number.isInteger(z.l)&&Number.isInteger(z.w)&&z.l>=0&&z.l<panelsL.length&&z.w>=0&&z.w<panelsW.length);
};

/* ============ DEFAULT FEFCO MODELS (fallback if DB empty) ============ */
```

- [ ] **Step 2: Commit**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): add NON_BODY + parsePrintZones helper"
```

---

## Task 17: Atualizar `SheetSVG` para aceitar e desenhar print zones

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (linhas 89-109 — função `SheetSVG`)

- [ ] **Step 1: Adicionar props `printZones` e `printSize`; desenhar overlay no fim**

Find (linha 89 — assinatura da função):
```js
function SheetSVG({sheetL:sL,sheetW:sW,panelsL,panelsW,printCode,modelId}){
```

Replace com:
```js
function SheetSVG({sheetL:sL,sheetW:sW,panelsL,panelsW,printCode,modelId,printZones,printSize}){
```

- [ ] **Step 2: Inserir loop de overlay logo antes do return final do SheetSVG**

Find (linha 107):
```js
  cx=ox;for(let li=0;li<panelsL.length;li++){const lpw=Math.max(panelsL[li].s*sc,1);els.push(<text key={k()} x={cx+lpw/2} y={oy+pxH+14} textAnchor="middle" fill={T.t2} fontSize="8" fontWeight="600">{panelsL[li].n}</text>);els.push(<text key={k()} x={cx+lpw/2} y={oy+pxH+23} textAnchor="middle" fill={T.t3} fontSize="7">{Math.round(panelsL[li].s)}</text>);cx+=lpw;}
  return <svg viewBox={"0 0 "+svgW+" "+svgH} style={{width:"100%",maxHeight:340}}>{els}</svg>;
}
```

Replace com:
```js
  cx=ox;for(let li=0;li<panelsL.length;li++){const lpw=Math.max(panelsL[li].s*sc,1);els.push(<text key={k()} x={cx+lpw/2} y={oy+pxH+14} textAnchor="middle" fill={T.t2} fontSize="8" fontWeight="600">{panelsL[li].n}</text>);els.push(<text key={k()} x={cx+lpw/2} y={oy+pxH+23} textAnchor="middle" fill={T.t3} fontSize="7">{Math.round(panelsL[li].s)}</text>);cx+=lpw;}
  /* Print zone overlay — placeholder "□ LOGO" sobre painéis afectados */
  if(printZones&&printCode&&printCode!=="00"){
    const zones=parsePrintZones(printZones,printCode,panelsL,panelsW);
    const isM=printSize==="M";
    const pad=isM?(1-Math.sqrt(0.5))/2:0; /* M = 50% da área total → ~70.7% por lado */
    zones.forEach(z=>{
      let x0=ox,y0=oy;
      for(let i=0;i<z.l;i++)x0+=Math.max(panelsL[i].s*sc,1);
      for(let j=0;j<z.w;j++)y0+=Math.max(panelsW[j].s*sc,1);
      const pw=Math.max(panelsL[z.l].s*sc,1);
      const ph=Math.max(panelsW[z.w].s*sc,1);
      const px=x0+pw*pad,py=y0+ph*pad;
      const rectW=pw*(1-2*pad),rectH=ph*(1-2*pad);
      if(rectW<8||rectH<8)return;
      els.push(<rect key={k()} x={px} y={py} width={rectW} height={rectH} fill="rgba(0,118,206,0.08)" stroke={T.pri} strokeWidth="1" strokeDasharray="4 3"/>);
      const fs=Math.min(11,Math.min(rectW,rectH)*0.25);
      if(fs>=7){
        els.push(<text key={k()} x={px+rectW/2} y={py+rectH/2+fs*0.35} textAnchor="middle" fill={T.priD} fontSize={fs} fontWeight="700">□ LOGO</text>);
      }
    });
  }
  return <svg viewBox={"0 0 "+svgW+" "+svgH} style={{width:"100%",maxHeight:340}}>{els}</svg>;
}
```

- [ ] **Step 3: Commit (overlay desenha mas ainda não está wired no callsite)**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): SheetSVG aceita printZones/printSize e desenha overlay □ LOGO"
```

---

## Task 18: Wire props do SheetSVG no callsite (App)

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (linha 576 — uso do `<SheetSVG ...>` dentro do App)

- [ ] **Step 1: Substituir o JSX do SheetSVG no App**

Find (linha 576 — está dentro de uma linha grande; procurar o `<SheetSVG`):
```js
            {pricing&&<div style={cardSt}><div style={cardHd}><SecTitle text={"Sheet: FEFCO "+selFefco.id}/><div style={{display:"flex",gap:6,alignItems:"center",flexWrap:"wrap"}}><Badge text={pricing.sheetL+" x "+pricing.sheetW+" mm"} color="pri"/><Badge text={pricing.m2.toFixed(4)+" m2/sheet"} color="pri"/><Badge text={"Min: "+pricing.minQty+" pcs"} color="warn"/></div></div><div style={{...cardBd,background:"#fafcff"}}><SheetSVG sheetL={pricing.sheetL} sheetW={pricing.sheetW} panelsL={pricing.panelsL} panelsW={pricing.panelsW} printCode={c.printLocCode} modelId={selFefco.id}/></div></div>}
```

Replace com (passa `printZones` do FEFCO model e `printSize` da print location):
```js
            {pricing&&<div style={cardSt}><div style={cardHd}><SecTitle text={"Sheet: FEFCO "+selFefco.id}/><div style={{display:"flex",gap:6,alignItems:"center",flexWrap:"wrap"}}><Badge text={pricing.sheetL+" x "+pricing.sheetW+" mm"} color="pri"/><Badge text={pricing.m2.toFixed(4)+" m2/sheet"} color="pri"/><Badge text={"Min: "+pricing.minQty+" pcs"} color="warn"/></div></div><div style={{...cardBd,background:"#fafcff"}}><SheetSVG sheetL={pricing.sheetL} sheetW={pricing.sheetW} panelsL={pricing.panelsL} panelsW={pricing.panelsW} printCode={c.printLocCode} modelId={selFefco.id} printZones={selFefco.print_zones} printSize={(printLocs.find(p=>p.code===c.printLocCode)||{}).size}/></div></div>}
```

- [ ] **Step 2: Smoke-test print zones**

- Recarregar app, login admin.
- FEFCO **201**, dimensões **300×200×150**, qty **500**, cartão **75**.
- **Print location 13 (M, Front)** → deve aparecer "□ LOGO" pequeno (~70% do painel central L) na chapa.
- **Print location 23 (L, Front)** → "□ LOGO" no mesmo painel mas a ocupar quase tudo.
- **Print location 14 (M, 2 Sides)** → 2 placeholders nos painéis W (laterais).
- **Print location 16 (M, Front+Back)** → 2 placeholders nos painéis L (frente e trás).
- **Print location 21 (L, Full Size)** → placeholder em **todos** os painéis body (4 colunas × 1 linha H).
- **Print location 00 (Without Printing)** → **nenhum** overlay.
- Mudar para FEFCO **933 (Divisória)** → nenhum overlay (porque `print_zones=null`), zero erros na consola.
- Mudar para FEFCO **427 (Mailer box)** → só Full Size (21) tem placeholders; outros códigos não desenham nada (porque só `{"21":"*"}` está definido).

- [ ] **Step 3: Commit**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): App passa printZones e printSize ao SheetSVG"
```

---

## Task 19: Adicionar coluna `print_zones` ao admin FEFCO Models tab + help text

**Files:**
- Modify: `RajaPACK_Calculator_v2.4.0_1.html` (linhas 620-637 — bloco do tab "FEFCO Models")

- [ ] **Step 1: Adicionar a coluna ao DataTable e expandir o bloco de ajuda**

Find (linhas 620-637):
```js
          {adminTab==="FEFCO Models"&&<div>
            <DataTable rows={fefcoModels} setRows={setFefcoModels} idKey="id" onSaveRow={saveFM} onDeleteRow={delFM} cols={[
              {key:"id",label:"ID",def:""},
              {key:"name",label:"Nome",def:""},
              {key:"glue",label:"Patilha",num:true,def:60},
              {key:"active",label:"Ativo",def:true,opts:["true","false"]},
              {key:"formula_sl",label:"Formula SL"},
              {key:"formula_sw",label:"Formula SW"},
              {key:"panels_l",label:"Paineis L (JSON)"},
              {key:"panels_w",label:"Paineis W (JSON)"},
            ]}/>
            <div style={{marginTop:12,padding:14,background:"#eef4ff",borderRadius:4,fontSize:11,color:T.t3}}>
              <strong>Variaveis disponiveis nas formulas:</strong> L (comprimento), W (largura), H (altura), e (espessura cartao), g (patilha = base + offset cartao)<br/>
              <strong>Funcoes:</strong> Math.round(), Math.max(), Math.min(), Math.floor()<br/>
              <strong>Exemplos formula:</strong> <code>L+W+L+W+g</code> &nbsp; <code>H+Math.round(W/2+e/2)</code><br/>
              <strong>Paineis JSON:</strong> <code>[{"{"}\"expr\":\"g\",\"n\":\"Glue\"{"}"},{"{"}\"expr\":\"W\",\"n\":\"W\"{"}"},{"{"}\"expr\":\"L\",\"n\":\"L\"{"}"}]</code>
            </div>
          </div>}
```

Replace com:
```js
          {adminTab==="FEFCO Models"&&<div>
            <DataTable rows={fefcoModels} setRows={setFefcoModels} idKey="id" onSaveRow={saveFM} onDeleteRow={delFM} cols={[
              {key:"id",label:"ID",def:""},
              {key:"name",label:"Nome",def:""},
              {key:"glue",label:"Patilha",num:true,def:60},
              {key:"active",label:"Ativo",def:true,opts:["true","false"]},
              {key:"formula_sl",label:"Formula SL"},
              {key:"formula_sw",label:"Formula SW"},
              {key:"panels_l",label:"Paineis L (JSON)"},
              {key:"panels_w",label:"Paineis W (JSON)"},
              {key:"print_zones",label:"Print Zones (JSON)"},
            ]}/>
            <div style={{marginTop:12,padding:14,background:"#eef4ff",borderRadius:4,fontSize:11,color:T.t3}}>
              <strong>Variaveis disponiveis nas formulas:</strong> L (comprimento), W (largura), H (altura), e (compensação cartão), g (patilha = patilha do modelo + patilha do cartão)<br/>
              <strong>Funcoes:</strong> Math.round(), Math.max(), Math.min(), Math.floor()<br/>
              <strong>Exemplos formula:</strong> <code>L+W+L+W+g</code> &nbsp; <code>H+Math.round(W/2+e/2)</code><br/>
              <strong>Paineis JSON:</strong> <code>[{"{"}\"expr\":\"g\",\"n\":\"Glue\"{"}"},{"{"}\"expr\":\"W\",\"n\":\"W\"{"}"},{"{"}\"expr\":\"L\",\"n\":\"L\"{"}"}]</code>
            </div>
            <div style={{marginTop:12,padding:14,background:"#eef4ff",borderRadius:4,fontSize:11,color:T.t3,lineHeight:1.6}}>
              <strong>Print Zones (JSON)</strong> — define onde aparecem as áreas de impressão (placeholder "□ LOGO") na chapa.<br/><br/>
              <strong>Formato:</strong> <code>{"{"}\"&lt;código&gt;\": [{"{"}\"l\":&lt;idx&gt;, \"w\":&lt;idx&gt;{"}"}, ...]{"}"}</code><br/>
              &nbsp;&nbsp;• <code>&lt;código&gt;</code> = código da tabela Print Locations (ex: <code>"13"</code> = Front)<br/>
              &nbsp;&nbsp;• <code>l</code> = índice em <code>panels_l</code> (0 = primeiro painel à esquerda)<br/>
              &nbsp;&nbsp;• <code>w</code> = índice em <code>panels_w</code> (0 = topo)<br/>
              &nbsp;&nbsp;• Cada <code>{"{"}l,w{"}"}</code> marca um rectângulo onde aparece o "□ LOGO"<br/><br/>
              <strong>Wildcard:</strong> <code>"*"</code> no valor → todos os painéis body do modelo. Exclui Glue/G/Pat/Flap/Aba.<br/>
              &nbsp;&nbsp;Ex: <code>{"{"}\"21\": \"*\"{"}"}</code> → Full Size pinta toda a caixa.<br/><br/>
              <strong>NULL:</strong> <code>print_zones = null</code> (ou vazio) → desliga overlay para este modelo. Útil para divisórias.<br/><br/>
              <strong>Exemplo (FEFCO 201, Americano RSC):</strong><br/>
              <code>{"{"}\"12\":[{"{"}\"l\":1,\"w\":0{"}"},{"{"}\"l\":2,\"w\":0{"}"},{"{"}\"l\":3,\"w\":0{"}"},{"{"}\"l\":4,\"w\":0{"}"}],\"13\":[{"{"}\"l\":2,\"w\":1{"}"}],\"14\":[{"{"}\"l\":1,\"w\":1{"}"},{"{"}\"l\":3,\"w\":1{"}"}],\"21\":\"*\"{"}"}</code>
            </div>
          </div>}
```

- [ ] **Step 2: Smoke-test admin FEFCO Models**

- Admin → FEFCO Models → ver coluna nova "Print Zones (JSON)" no fim da tabela.
- Verificar que os 5 Americanos (200-204) têm JSON longos populados; o 933 está vazio/null.
- Editar `print_zones` de um modelo, colar JSON inválido (ex: `{"13":` sem fechar), sair do campo → idealmente devia mostrar erro, mas como é um free-text editado pelo `EditCell` genérico, fica gravado e dá erro silencioso na render (capturado pelo try/catch em `parsePrintZones`). **Aceitável** — o admin vê o overlay desaparecer e percebe que o JSON está mal.
- Corrigir para JSON válido `{"13":[{"l":2,"w":1}],"21":"*"}` → guardar → overlay volta.

- [ ] **Step 3: Commit**

```bash
git add RajaPACK_Calculator_v2.4.0_1.html
git commit -m "feat(v2.4): admin FEFCO Models expõe print_zones com help text completo"
```

---

## Task 20: Smoke-test final de regressão completa

**Files:** N/A (validação manual — sem alterações de código)

- [ ] **Step 1: Correr o plano de smoke-test completo da secção 7 do spec**

Abrir `RajaPACK_Calculator_v2.4.0_1.html`, login admin, e percorrer:

1. ✅ Topbar mostra `v2.4.0-260423`.
2. ✅ Cardboard tab tem coluna "Compensação (mm)" populada (do backfill SQL); "Espessura (info)" relabeled.
3. ✅ **Regressão zero de preço**: caixa **300×200×150**, FEFCO **201**, cartão **75**, qty **500** → preço **idêntico ao da v2.3** (compara com `RajaPACK_Calculator_v2.3.0_1.html` aberto noutro tab).
4. ✅ Limites em M1 (`maxWidthMm=600, maxLengthMm=800`) → caixa grande remove M1 do dropdown; auto-fallback funciona.
5. ✅ Limites pequenos em todas as máquinas → banner vermelho "Nenhuma máquina disponível".
6. ✅ Print location 13 (M, Front) → "□ LOGO" no painel central L (com 70% do tamanho).
7. ✅ Print location 23 (L, Front) → "□ LOGO" no mesmo painel mas full size.
8. ✅ Print location 21 (L, Full Size) → "□ LOGO" em todos os painéis body.
9. ✅ Print location 00 (Without Printing) → nenhum overlay.
10. ✅ FEFCO 933 (Divisória, `print_zones=null`) → nenhum overlay, zero erros na consola.
11. ✅ Editar JSON inválido em print_zones → overlay desaparece silenciosamente (graceful).

- [ ] **Step 2: Limpar config de teste**

Repor limites de M1/M2/M3 a `0` (sem limite) em produção.

- [ ] **Step 3: Marcar release como pronta (sem commit — não há alteração de ficheiros)**

A v2.4.0 está pronta. O `RajaPACK_Calculator_v2.3.0_1.html` mantém-se no repo para rollback rápido se necessário.

---

## Resumo: Sequência de commits esperada

Após executar o plano, `git log --oneline` deve mostrar (do mais recente para o mais antigo):

```
feat(v2.4): admin FEFCO Models expõe print_zones com help text completo
feat(v2.4): App passa printZones e printSize ao SheetSVG
feat(v2.4): SheetSVG aceita printZones/printSize e desenha overlay □ LOGO
feat(v2.4): add NON_BODY + parsePrintZones helper
feat(v2.4): D_FM defaults ganham print_zones (Americanos completos, restantes só Full Size)
feat(v2.4): admin Machines expõe 4 limites de chapa (com nota 0=sem limite)
feat(v2.4): dropdown máquinas filtrado + auto-fallback + erro no-machine
feat(v2.4): pricing computa e expõe availMachines
feat(v2.4): add helper machineFits (testa ambas orientações da chapa)
feat(v2.4): mMC/uMC lêem e escrevem os 4 limites de chapa
feat(v2.4): D_MC defaults ganham 4 limites (todos a 0 = sem limite)
feat(v2.4): admin Cardboard expõe Compensação separada de Espessura (info)
feat(v2.4): pricing usa compensationMm (= e nas fórmulas FEFCO)
feat(v2.4): mCT/uCT lêem e escrevem compensation_mm
feat(v2.4): add compensationMm aos defaults D_CT (igual a thicknessMm)
chore: bump BUILD_VERSION → v2.4.0-260423
chore: copia v2.3 → v2.4.0_1.html (base para release)
db: migration SQL v2.4 (compensação, print_zones, limites de máquina)
```

18 commits implementáveis. Cada um deixa a app num estado funcional ou intermédio seguro (defaults têm campos novos antes da lógica os usar, mantendo retrocompatibilidade).

---

## Deferred (não implementado nesta release)

**Validação inline `min > max` na admin Machines** (Spec secção 5): O spec descreve um "aviso laranja inline" quando o admin define `minWidthMm > maxWidthMm` (ou equivalente). Não foi implementado neste plano porque o `DataTable` é um componente genérico (linha 194+) e adicionar validação cross-field por linha implica alterar a sua API (novo prop `validate`). Como o aviso é não-bloqueante e o cenário é raro (admin tipa-se a si próprio), fica deferido para uma iteração futura. Quando for implementado: adicionar prop `validateRow` ao `DataTable`, chamar antes do `onSaveRow` e renderizar mensagem na própria linha.
