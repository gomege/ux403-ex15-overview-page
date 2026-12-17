# UX403 Exercise 15: Create an Overview Page

## Objective

An **Overview Page** shows recent sales data about products. A global filter selects by product category and product type, each with a value help. Two cards show the data:

- a **table card** *Recent Sales* with sales order, product and gross amount
- a **stack card** *Sales Orders*, whose quick view cards show the details of one sales order item

Everything is based on one CDS view on `SEPM_I_SalesOrderItem`. It carries the line items, the selection fields, the header info and a field group `DETAILED`, and it is published as an OData V2 service.

**State of this repository: starter setup (06.12.2026).** The repository structure, conventions and backend source are prepared. The backend objects and the Fiori Elements app do not exist yet. See [Status](#status).

---

## Relation to the other UX403 repositories

- Exercises 05 to 13: `fiorielements-sadl` (sales order example, `SEPM_I_SalesOrder`).
- Exercise 14: `ux403-ex14-object-page-chart` (chart on an Object Page).
- From Exercise 14 on, **each exercise has its own repository**, with its own ABAP package and its own app.

This repository is **independent**: no shared Git history, no submodule, no shared ABAP package. Useful conventions were **copied** (see [Conventions carried over](#conventions-carried-over)).

---

## System landscape

```text
 Office Windows PC                                   Mac (home)
 ┌──────────────────────────────────────┐   ┌──────────────────────────────┐
 │ ADT: CDS view, metadata extension    │   │ VS Code + Claude Code        │
 │ /IWFND/MAINT_SERVICE                 │   │ fiorielements-FE/            │
 │ VS Code: Fiori generator, live       │   │ mock data only               │
 │ preview, deploy ── company sandbox   │   │                              │
 │ abapGit (in the sandbox) ─┐          │   │                              │
 └───────────────────────────┼──────────┘   └──────────────┬───────────────┘
                             ▼                             │ git push/pull
                ┌──────────────────── GitHub ──────────────▼──┐
                │  src/ (abapGit)          fiorielements-FE/  │
                └─────────────────────────────────────────────┘
```

- **The company sandbox is the source of truth for `src/`.** Objects are created in ADT and serialized by abapGit. Never edit `src/` by hand.
- **Git is the source of truth for everything else** (`README.md`, `.abapgit.xml`, `fiorielements-FE/`).
- The **office PC** reaches the sandbox directly: the app is generated, previewed live and deployed there.
- The **Mac** reaches only GitHub. There the app runs with **mock data** only.
- IDES is not used for this exercise.

---

## Names

`##` from the course is replaced by `00`, as in the previous exercises.

| Item | Name | Note |
|---|---|---|
| ABAP package | `ZCODE_GIT_UX403_EX15_OVP` | linked to this repository with abapGit |
| CDS view | `ZCDS_UX403_OVP_00` | SQL view `ZCDSUX403OVP00` (as in the course), `@OData.publish: true` |
| Metadata extension | `ZCDS_UX403_OVP_00_UI` | all `@UI.*` annotations |
| OData service | `ZCDS_UX403_OVP_00_CDS` | generated on activation |
| Entity type (filter entity) | `ZCDS_UX403_OVP_00Type` | generated |
| Fiori Elements app | folder `fiorielements-FE/`, app ID `ztrainovp.salesoverview` | namespace `ztrainovp`, module `salesoverview`; fixed once generated |
| Deployment | BSP `ZUX403_OVP`, package `$ZCODE_UX403_UI` | local package, never the abapGit package |

---

## Before Scaffolding

### In the company sandbox (office PC)

- [ ] **EPM demo data exists.** Data Preview (F8) on `SEPM_I_SalesOrderItem` returns rows (it did for Ex14).
- [ ] **Names are free.** No `ZCDS_UX403_OVP_00`, SQL view `ZCDSUX403OVP00` or package `ZCODE_GIT_UX403_EX15_OVP` exists yet.
- [ ] **Gateway system alias** for the service registration (same as for `ZCDS_UX403_CHART_00_CDS`).
- [ ] **SAPUI5 version** of the sandbox (1.136.23 for Ex14; check whether it is unchanged).
- [ ] **Local package `$ZCODE_UX403_UI`** exists (created for the Ex14 deployment).

### On the office PC

- [ ] Repository cloned, local Claude Code files restored, claude-git-guard installed.
- [ ] Node.js 22.13 or newer; Fiori MCP and UI5 MCP servers registered for this folder (local scope is per folder).

---

## Pieces Needed

| Layer | Piece | Where |
|---|---|---|
| Backend | CDS view with value-help associations and `@OData.publish: true` | sandbox → `src/` |
| Backend | Metadata extension: line items, selection fields, header info, field group `DETAILED`, field group facet | sandbox → `src/` |
| Backend | OData service `ZCDS_UX403_OVP_00_CDS`, registered as **local object** | sandbox only (not in Git) |
| Front end | Fiori Elements V2 Overview Page with a table card and a stack card | `fiorielements-FE/` |
| Front end | Metadata snapshots (written by the generator), checked for system data | `fiorielements-FE/webapp/localService/` |

---

## Training Deviation

| Official exercise | This repository |
|---|---|
| Course system, SAP BTP trial and SAP Business Application Studio | Company sandbox; app generated with the SAP Fiori application generator in VS Code on the office PC, connected directly (no destination) |
| UI annotations directly in the CDS view | `@UI.*` in a metadata extension (convention since Ex06). `@ObjectModel.foreignKey.association` and `@OData.publish` stay in the view. |
| Source from a template file on the course drive | Taken from the course screenshot (the full template is visible there) |
| `@OData.publish: true` added in a later task | Added from the start, so the view is activated once |
| Service registered in the course package | Registered as **local object**, so system-specific objects stay out of this public repository |
| Module name `overviewpage.student##` | App ID `ztrainovp.salesoverview` |
| Cards added with Guided Development | Fiori MCP server first (if it offers the card types), Guided Development as fallback |

---

# Implementation Steps

## 1. Prepare the sandbox

1. Complete the checklist [Before Scaffolding](#before-scaffolding).
2. Create the package `ZCODE_GIT_UX403_EX15_OVP`, of the same type as `ZCODE_GIT_UX403_EX14_CHART`. Use a neutral description.
3. In abapGit: **New Online** → URL of this repository, branch `main`, package `ZCODE_GIT_UX403_EX15_OVP`.

## 2. CDS view `ZCDS_UX403_OVP_00`

```abap
@AbapCatalog.sqlViewName: 'ZCDSUX403OVP00'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'UX403 Overview Page'
@Metadata.allowExtensions: true
@OData.publish: true

define view ZCDS_UX403_OVP_00
  as select from SEPM_I_SalesOrderItem
{
  key _SalesOrder.SalesOrder,
  key SalesOrderItem,
      _Product.Product,

      @ObjectModel.foreignKey.association: '_ProductCategory'
      _Product.ProductCategory,

      @ObjectModel.foreignKey.association: '_ProductType'
      _Product.ProductType,

      _SalesOrder._Customer.CompanyName,
      GrossAmountInTransacCurrency as GrossAmount,
      TransactionCurrency          as Currency,
      _SalesOrder.CreationDateTime,
      'sap-icon://sales-order'     as SAPIconUrl,

      _Product._ProductType,
      _Product._ProductCategory
}
```

- Same fields as the course template, plus `@Metadata.allowExtensions: true` and `@OData.publish: true`. The two associations are moved to the end; the order has no effect.
- `@ObjectModel.foreignKey.association` is a data annotation and stays in the view. It gives `ProductCategory` and `ProductType` a value help. The associations must be exposed in the projection, as above.
- `SAPIconUrl` is a constant field for the image of the quick view cards (`@UI.headerInfo.imageUrl`).
- `#CHECK` without an access control only gives a warning in ADT.

Activate (Ctrl+F3) and check the Data Preview (F8). Activation generates the service `ZCDS_UX403_OVP_00_CDS`.

## 3. Metadata extension `ZCDS_UX403_OVP_00_UI`

```abap
@Metadata.layer: #CORE
@UI.headerInfo: { typeName:       'Sales Order',
                  typeNamePlural: 'Sales Orders',
                  imageUrl:       'SAPIconUrl',
                  title:          { label: 'Sales Order ID',   value: 'SalesOrder' },
                  description:    { label: 'Sales Order Item', value: 'SalesOrderItem' } }
annotate view ZCDS_UX403_OVP_00 with
{
  @UI.facet: [ { type:            #FIELDGROUP_REFERENCE,
                 targetQualifier: 'DETAILED',
                 isSummary:       true } ]
  @UI.lineItem: [ { position: 10 } ]
  SalesOrder;

  @UI.lineItem:   [ { position: 20 } ]
  @UI.fieldGroup: [ { position: 10, qualifier: 'DETAILED', label: 'Product' } ]
  Product;

  @UI.selectionField: [ { position: 10 } ]
  @UI.fieldGroup:     [ { position: 20, qualifier: 'DETAILED', label: 'Product Category' } ]
  ProductCategory;

  @UI.selectionField: [ { position: 20 } ]
  @UI.fieldGroup:     [ { position: 30, qualifier: 'DETAILED', label: 'Product Type' } ]
  ProductType;

  @UI.fieldGroup: [ { position: 40, qualifier: 'DETAILED', label: 'Company Name' } ]
  CompanyName;

  @UI.lineItem:   [ { position: 30 } ]
  @UI.fieldGroup: [ { position: 50, qualifier: 'DETAILED', label: 'Gross Amount' } ]
  GrossAmount;
}
```

| Course table | Annotation | Used by |
|---|---|---|
| 45 | `@UI.lineItem` 10/20/30 | table card *Recent Sales* |
| 46 | `@UI.selectionField` 10/20 | global filter (with the value helps from step 2) |
| 48 | `@UI.headerInfo` | header of the quick view cards |
| 49 | `@UI.fieldGroup` `DETAILED` | content of the quick view cards |
| 50 | `@UI.facet` `#FIELDGROUP_REFERENCE`, `isSummary: true` | tells the quick view card which field group to show |

Activate. ADT may warn that the facet has no `id`; the course doesn't set one either.

## 4. Register the OData service as a local object

1. `/IWFND/MAINT_SERVICE` → **Add Service** → system alias from the checklist → search `ZCDS_UX403_OVP_00_CDS`.
2. In the package assignment, choose **Local Object** (`$TMP`).

Reason: registration creates system-specific objects (ICF node, service group, authorization defaults). This repository is public, and the registration has to be done once per system anyway.

## 5. Verify the service

In the browser on the office PC:

- `$metadata` of `/sap/opu/odata/sap/ZCDS_UX403_OVP_00_CDS/` contains the entity set `ZCDS_UX403_OVP_00` and the value-help entity sets for product category and product type.
- The annotation document `ZCDS_UX403_OVP_00_CDS_VAN` contains `UI.LineItem`, `UI.SelectionFields`, `UI.HeaderInfo`, `UI.FieldGroup#DETAILED` and a `UI.ReferenceFacet` with `UI.IsSummary`.
- If the old state is returned, clear the caches (`/IWFND/CACHE_CLEANUP`, `/IWBEP/CACHE_CLEANUP`).

## 6. Push the backend with abapGit

Stage and commit, e.g. `Ex15: overview page view and metadata extension`, then push to `main`.

Expected in the staging list: the package, one DDLS, one DDLX, and the generated service objects (`IWSV`, `IWMO`, `IWVB`). **Not expected:** `SICF`, `IWSG`. A `SUSH` file with authorization defaults and no system ID or client was accepted in Ex14; check its content before pushing. If `SICF` or `IWSG` appear, move those objects to `$TMP` first.

## 7. Generate the Fiori Elements app (office PC)

SAP Fiori application generator in VS Code, connected directly to the sandbox (no destination, don't store credentials):

| Generator step | Value |
|---|---|
| Template | Overview Page (OData V2) |
| Data source | Connect to a System → the sandbox system from Ex14 |
| Service | `ZCDS_UX403_OVP_00_CDS` |
| Filter entity | `ZCDS_UX403_OVP_00Type` |
| Module / namespace | `salesoverview` / `ztrainovp` → app ID `ztrainovp.salesoverview` |
| Title / description | `UX403 Overview Page` / `UX403 Overview Page.` |
| SAPUI5 version | as the sandbox |
| Deployment / FLP config | not added |

After generation (same clean-up as Ex14):

- Rename the generated folder to `fiorielements-FE/`.
- Replace host and client with placeholders in `ui5.yaml`, `ui5-mock.yaml`, `ui5-local.yaml`. Make absolute service URLs in `.appGenInfo.json` and the app `README.md` relative. Real values only in the untracked `ui5.personal.yaml`.
- `.vscode/launch.json` contains the real client; `.vscode/` is ignored.
- Add `.nvmrc` (`22`) for the Mac.
- Checks: `run_manifest_validation`, `run_ui5_linter`.

**Test:** the page shows only the filter bar with *Product Category* and *Product Type* and their value helps, but no cards yet (as the course says).

## 8. Card texts in `i18n.properties`

```properties
#XTIT: Title of the table card
card00_title=Recent Sales
#XTIT: Title of the stack card
card02_title=Sales Orders
#XTIT: Subtitle of the stack card
card02_subtitle=Item
```

## 9. Table card `card00`

First check whether the Fiori MCP server offers it (`list_functionality` → `get_functionality_details` → `execute_functionality`). Fallback: **SAP Fiori tools: Open Guided Development** → *Add a table card to an overview page*.

| Field | Value |
|---|---|
| Model | `mainService` |
| Entity set | `ZCDS_UX403_OVP_00` |
| Card ID | `card00` |
| Entity type | `ZCDS_UX403_OVP_00Type` |
| Title | `{{card00_title}}` |

**Test:** *Recent Sales* shows sales order, product and gross amount; the value helps filter the card.

## 10. Stack card `card02`

Same way, guide *Add a stack card to an overview page*:

| Field | Value |
|---|---|
| Model | `mainService` |
| Entity set | `ZCDS_UX403_OVP_00` |
| Card ID | `card02` |
| Title | `{{card02_title}}` |

Then add to `settings` of `card02` in `manifest.json`:

| Property | Value |
|---|---|
| `subTitle` | `{{card02_subtitle}}` |
| `annotationPath` | `com.sap.vocabularies.UI.v1.FieldGroup#DETAILED` |

**Test:** select the right side of the stack card. The object stream opens; each quick view card shows *Sales Order* with icon, item number and the five `DETAILED` fields. Change the filter (e.g. *Computer System Accessories*) and check that the cards change.

## 11. Deploy to the company sandbox

| Item | Value |
|---|---|
| BSP application | `ZUX403_OVP` → `/sap/bc/ui5_ui5/sap/zux403_ovp/` |
| Package | `$ZCODE_UX403_UI` (local, **not** the abapGit package); no transport |
| Config | `ui5-deploy.yaml` (tracked, placeholders); real host and client in the untracked `ui5-deploy.personal.yaml` |

1. Create `ui5-deploy.personal.yaml`: copy `ui5-deploy.yaml` and fill in host and client.
2. In `fiorielements-FE/`: `npm run deploy-test`, check the summary, then `npm run deploy`.
3. Test `/sap/bc/ui5_ui5/sap/zux403_ovp/index.html` in the sandbox.

## Continue on another computer

- **Git** has everything except personal values: clone or `git pull`, then `npm ci` in `fiorielements-FE/` (Node ≥ 22.13, see `.nvmrc`).
- **Recreate the untracked files:** `ui5.personal.yaml` and `ui5-deploy.personal.yaml`.
- **Mock preview** works everywhere: `npm run start-mock`. Live preview and deploy need the office network.

---

## Conventions Carried Over

| From Ex14 (`ux403-ex14-object-page-chart`) | Here |
|---|---|
| SAP system is the source of truth for `src/`; never edit it by hand | same |
| `.abapgit.xml`: starting folder `/src/`, folder logic `PREFIX`, language `E` | copied, name changed |
| `*.pdf`, OS files, `*.personal.yaml`, `.vscode/` ignored | same `.gitignore` |
| Front end in `fiorielements-FE/` | same folder name |
| Placeholders in `ui5*.yaml`, real values in `*.personal.yaml` | same |
| `@UI.*` in metadata extensions, data annotations in the view | same |
| Service registration as local object | same |
| Deployment into the local package `$ZCODE_UX403_UI` | same package, BSP `ZUX403_OVP` |
| README as status record (objective, deviation, steps, lessons, status) | same structure |
| Commit messages prefixed with the exercise, e.g. `Ex15: …` | same |
| No system IDs, clients, user or host names in Git | same |
| Claude Code files (`CLAUDE.md`, `.claude/`, `.mcp.json`) local only | same, protected by local Git hooks |

One exercise per repository, so `main` is enough.

---

## Open Assumptions

- **`@ObjectModel.foreignKey.association` on fields reached by a path** (`_Product.ProductCategory`) with the associations exposed from `_Product` works as in the course. Check the value helps in step 5.
- **Currency of `GrossAmount`** (resolved 07.12.2026: the reference was lost through the alias; `sap:unit` pointed to a non-existent property; fixed with `@Semantics` annotations in the view). The course renames `TransactionCurrency` to `Currency` and shows amounts with a currency. Check that the currency reference survives the alias; if not, add `@Semantics.amount.currencyCode: 'Currency'` to `GrossAmount` in the view.
- **Cards via the Fiori MCP server.** Not yet known whether it supports OVP table and stack cards; Guided Development is the fallback.
- **Mock mode.** Generated mock data should fill both cards (one entity set, no association needed). The value helps may stay empty in mock mode.
- **App experience.** OData V2 Overview Page, as in the course. `@OData.publish` produces OData V2.
- **Manifest version 2.** `ui5lint` asks for `manifest.json` version 2 (`no-outdated-manifest-version`). The app runs on SAPUI5 1.136 with the OData V2 OVP (`sap.ovp`); not yet verified that `sap.ovp` supports manifest version 2. Decision 07.12.2026: keep `_version` `1.73.1`; the linter finding is accepted and ignored.

---

## Course Errata

- The final screenshot shows a third card, *Sales by Customer*, that no task creates. The card IDs `card00` and `card02` suggest it is `card01` from another version of the exercise. Not built here.
- Figure 2 (manifest) shows `objectStreamCardsSettings` for `card02`, but not the `subTitle` and `annotationPath` that Table 55 asks for. The table is followed here.
- Task 8 and 9 say "use only the 5 step from Guided Development"; the meaning is unclear (probably: only the step that adds the card).

---

## Status

**Starter setup (06.12.2026)**

- ✅ repository created; conventions, `.abapgit.xml` and `.gitignore` copied from Ex14
- ✅ Claude Code files protected by local Git hooks
- ✅ backend source prepared (steps 2–3)
**Office PC (07.12.2026)**

- ✅ clone restored on the office PC; local files, guard and MCP servers set up
- ✅ checklist *Before Scaffolding* completed
- ✅ backend objects created and activated (company sandbox)
- ✅ service registered as local object and verified
- ✅ backend pushed with abapGit (`initial abapGit commit`): package, DDLS, DDLX, `IWSV`/`IWMO`/`IWVB`, one `SUSH` (authorization default `S_SERVICE`, no system ID or client); no `SICF`/`IWSG`
- ✅ Fiori Elements app generated and renamed to `fiorielements-FE/`
- ✅ clean-up: placeholders in `ui5.yaml`, `ui5-mock.yaml`, `ui5-local.yaml`; relative service URL in `.appGenInfo.json` and the app `README.md`; real values in the untracked `ui5.personal.yaml` (start with `npm run start-personal`); `.nvmrc` (`22`)
- ✅ generated `webapp/test/` helpers (`flpSandbox.html`, `locate-reuse-libs.js`, `changes_loader.js`, `changes_preview.js`) removed: the `fiori-tools-preview` middleware serves a virtual FLP at the same path (as in Ex14); preview tested live
- [ ] checks: `run_manifest_validation` pending (MCP); `ui5lint` 1 finding left, *manifest must be migrated to Version 2*: accepted, see Open Assumptions
- ✅ fix: the generator had been given `SEPM_I_ProductCategory` as filter entity, so the filter bar was empty; `sap.ovp.globalFilterEntitySet` in `manifest.json` corrected to `ZCDS_UX403_OVP_00` (`.appGenInfo.json` still records the original generator input)
- ✅ step 7 test live (`npm run start-personal`): filter bar with *Product Category* and *Product Type*, value helps with sandbox data (26 categories), no cards yet
- ✅ step 8: card texts `card00_title`, `card02_title`, `card02_subtitle` with `#XTIT` notes added to `i18n.properties`
- ✅ step 9: table card `card00` added by hand to `manifest.json` (`sap.ovp.cards.table`, entity set `ZCDS_UX403_OVP_00`, `UI.LineItem`, title `{{card00_title}}`). The model is `mainModel` (the generator names the model so; the course's `mainService` is the data source). Live: *Recent Sales — 5 of 122*, columns *Sales Order ID*, *Product ID*, *Gross Amount*, as in the course; amounts first without currency (`1K`), fixed in the backend with `@Semantics.amount.currencyCode: 'Currency'` / `@Semantics.currencyCode: true` in `ZCDS_UX403_OVP_00` (now `1K EUR`)
- ✅ step 10: stack card `card02` added by hand (`sap.ovp.cards.stack`, `title` `{{card02_title}}`, `subTitle` `{{card02_subtitle}}`, `annotationPath` `com.sap.vocabularies.UI.v1.FieldGroup#DETAILED`, model `mainModel`). Live: *Sales Orders / Item*, "20 of 122"; object stream with quick view cards *Sales Order: 500000000*, items 10/20/30, Product, Product Category (*Notebooks*), Product Type, Company Name (*SAP*), Gross Amount with currency. Product Type shows `PR ()`: the type has no text in the sandbox
- ✅ mock snapshot `webapp/localService/mainService/metadata.xml` refreshed from the sandbox after the currency fix (only change: `GrossAmount` `sap:unit="Currency"`); `ZCDS_UX403_OVP_00_CDS_VAN.xml` unchanged. `npm run start-mock`: both cards, amounts with (generated) currency
- ✅ table card and stack card added and tested live; filter test (task 10) with *Computer System Accessories*: both cards filtered to 6 items (*Recent Sales* "5 of 6", e.g. `500000005` / `HT-1110`; *Sales Orders* "6 of 6")
- ✅ step 11 prepared: `ui5-deploy.yaml` (placeholders, BSP `ZUX403_OVP`, package `$ZCODE_UX403_UI`, no transport), untracked `ui5-deploy.personal.yaml`, scripts `deploy`, `deploy-test`, `undeploy` as in Ex14; `npm run build` OK
- ✅ deployed 07.12.2026 with `npm run deploy`: BSP `ZUX403_OVP` in `$ZCODE_UX403_UI`, no transport
- ✅ app tested in the sandbox (`/sap/bc/ui5_ui5/sap/zux403_ovp/index.html`): works

---

## Lessons Learned

- **Filter entity in the generator:** the generator's list of filter entities includes the value-help entity sets (e.g. `SEPM_I_ProductCategory`). Pick `ZCDS_UX403_OVP_00Type`; otherwise the OVP filter bar stays empty. Check `sap.ovp.globalFilterEntitySet` in `manifest.json` after generation.
- **npm scripts** run only inside `fiorielements-FE/` (or with `npm --prefix fiorielements-FE run …`); the repository root has no `package.json`.
- **Stale `sap-iapp-state` links** from earlier runs cause *"Could not parse navigation variant from URL"*; open the app without the state parameter.
- **Deploy target from the personal yaml:** `ui5.personal.yaml` has two `url:` entries; the first is the UI5 library source (`https://ui5.sap.com`), the backend comes under `backend:`. Copying the first one into `ui5-deploy.personal.yaml` sent the deploy to ui5.sap.com (403, nothing deployed). Check the target host in the `deploy-test` summary, not only app, package and files.
- **PowerShell may block `npm`** on Windows (added 17.12.2026, found in Ex16) (*npm.ps1 is not digitally signed*, execution policy): call `npm.cmd` instead, e.g. `npm.cmd run start-mock`. Don't loosen the execution policy.

---

## Source

Exercise content based on *UX403, Unit 6, Solution 15: Create an Overview Page*. The course material is not part of this repository.
