# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo actually is

The README describes a generic "Olá, Mundo!" starter (`index.html` + `src/css/style.css` + `src/js/app.js`) — that scaffolding is **not** the real application and is unrelated to the work happening here.

The real application is a single self-contained file: **`RajaPACK_Calculator_v2.3.0_1.html`** — a corrugated-cardboard box price calculator for RajaPACK, distributed as one HTML file that runs anywhere a browser can open it.

## Run / develop

There is no build system, no package manager, no test suite. To work on the calculator:

- Open `RajaPACK_Calculator_v2.3.0_1.html` directly in a browser (or via VS Code Live Server for auto-reload).
- All edits happen in that single file.
- Versioning is manual: bump `BUILD_VERSION` (around line 40) when shipping. The filename itself is also versioned (`v2.3.0_1`); a new release typically means a new filename.

## Architecture of the calculator

Single-file React app. Everything — React 18, ReactDOM, Babel-standalone — is loaded from CDN. JSX is compiled in the browser via `<script type="text/babel">`. There is no bundler, no JSX precompile step, no module system; the whole app is one `App` component plus helpers in one `<script>` block.

### Backend: Supabase (REST + Auth)

- `SUPABASE_URL` and `SUPABASE_KEY` (anon) are hardcoded near the top of the file. The anon key is intended to be public; row-level security in Supabase enforces access.
- All DB access is hand-written `fetch()` calls — there is no `@supabase/supabase-js` client. The thin wrappers are `sbAuth`, `sbFrom(table).{select,upsert,del}`, and `sbRpc(tk, fn)`.
- Tables read/written: `card_types`, `transport`, `machines`, `print_locations`, `globals`, `pallets`, `fefco_models`, `user_roles`. RPC: `get_user_list`.
- Each table has a paired mapper/unmapper (`mCT`/`uCT`, `mTR`/`uTR`, …) that converts between the DB's snake_case row shape and the in-app camelCase shape. **When adding a column, update both directions.**
- Saves are autosaved per-row on field blur via the `autoSave`/`autoDelete` helpers; status is shown in the topbar (`saveStatus`).

### Auth & roles

Roles live in the `user_roles` table and are: `user`, `jn`, `jnadmin`, `raja`, `superadmin`. Gating in `App`:

- `isAdmin` = `raja | jnadmin | superadmin` → can see Admin Panel and write to admin tables.
- `isSuperAdmin` = `superadmin` → can see/edit the Anthropic API key in Globals.
- `canManageUsers` = `superadmin` → can access user management page.

Default tables (`D_CT`, `D_TR`, `D_MC`, `D_PL`, `D_GL`, `D_PA`, `D_FM`) are used as fallbacks when DB rows are absent — useful for offline/initial load.

### FEFCO formula engine

FEFCO box models are data-driven. Each row in `fefco_models` carries:

- `formula_sl`, `formula_sw` — JS expressions for the flat sheet length and width.
- `panels_l`, `panels_w` — JSON arrays of `{expr, n}` describing each panel slice in the L and W directions.

Variables available in formulas: **`L`** (length), **`W`** (width), **`H`** (height), **`e`** (cardboard thickness), **`g`** (glue flap = `fefco.glue + cardType.flapOffsetMm`). Allowed functions: `Math.round`, `Math.max`, `Math.min`, `Math.floor`.

Evaluation goes through `evalF` / `evalPanels`, which build a `new Function("L","W","H","e","g", "return …")`. **This means any text in those columns is executed in the browser**, so the FEFCO Models admin tab is effectively a code editor. Anyone allowed to edit `fefco_models` can run arbitrary JS in users' browsers — keep that table's RLS write access locked to admin roles.

### Pricing pipeline

`pricing` is a single big `useMemo` (around line 416). It chains: pick card type and FEFCO → compute sheet dimensions and m² → compute boxes-per-pallet (testing both orientations) → derive minimum quantity (max of `globals.minOrderM2`-based and one full pallet) → round requested quantity up to full pallets → call `calcForQty(qty)` for the main quote and once each for `optDown`/`optUp` (the next-cheaper and next-larger full-pallet quantities, rendered as clickable suggestions). Truck-stacking decision: two pallets stack if `2 * (palBaseH + layers*flatH) <= globals.maxTruckHeightMm`.

### Visualization

Two custom SVG components, both pure functions of the pricing output:

- `SheetSVG` — draws the flat blueprint of the box from `panelsL` × `panelsW`.
- `PalletSVG` — top + side view of the pallet stack. If `aiLayout` is set, it uses the AI-supplied bin-packing instead of the naive grid.

### AI pallet optimization

`optimizePallet` calls `https://api.anthropic.com/v1/messages` directly from the browser using `globals.aiApiKey` (stored in the `globals` Supabase row, visible only to superadmin). Uses the `anthropic-dangerous-direct-browser-access: true` header. The response is JSON-parsed, validated for in-bounds + non-overlap, and stored as `aiLayout`. Browser-direct calls expose the key to anyone who can read the `globals` row, so RLS on that table matters.

## Conventions

- Language: UI strings are English as of v2.5 (previously pt-PT). Code comments may remain in Portuguese where they exist; new comments should be in English. A PT/EN toggle is planned for v2.6.
- Styles: inline JS objects (`inS`, `lbS`, `btnS`, `cardSt`, …) keyed off the theme object `T`. There is no CSS file for the calculator — don't add one, extend the inline style helpers.
- The code is intentionally dense (short variable names, one-line components). Match the surrounding style rather than reformatting.
