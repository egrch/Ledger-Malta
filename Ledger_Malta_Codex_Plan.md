# Ledger Malta — Codex implementation plan

Prepared: 10 November 2026  
Deliverable: a private, usable Malta sole-trader finance prototype  
Updated: 12 November 2026 — Docker/Compose-only deployment; Material UI, SDLC testing, Git and code review required.
This document is a plan for a later Codex session. It includes ten Mermaid diagrams. Official PDFs and a download manifest accompany it in the project package.

## 1. Brief to give Codex

```text
Build Ledger Malta according to this plan. Start with AGENTS.md and the
ledger-project-admin skill, which selects the specialists for each change. Implement the working prototype,
validate its main interactions, and deliver a private Docker/Compose deployment.

Keep this a Git project with focused commits and CHANGELOG.md. Create and
maintain all eleven required test suites in section 12, updating affected
suites with each change. Have ledger-code-reviewer inspect material code
and tests; resolve blocking findings and report actual validation evidence.
Manage the work through the SDLC stages and quality gates in section 16.

Create an interactive dashboard for income tax, National Insurance (NI),
profit and loss (P&L), and a balance sheet. Include Expenses, Deductions,
Invoices, Balance Sheet, Tax & NI, Tax Forms, and Profile & Account pages.
Use editable fictional records with consistent recalculation.

Derive the balance sheet from a small balanced ledger. Keep cash-planning
profit, accounting profit and taxable profit distinct and reconciled.

Use the official PDFs bundled with this project, their source URLs and
forms_manifest.json. Automatically populate supported forms from saved
profile details and the approved accounts/calculation snapshot. Preview and
export populated drafts; collect only missing inputs. For taxpayer-issued
forms, support upload of the current official copy and verified field maps.
Do not treat a blank-form link as implemented form population. No form has
been completed or filed merely by downloading this package.

All processing and stored timestamps use UTC. The frontend formats timestamp
instants using the user's browser timezone. Preserve invoice, accounting,
birth and tax-period dates as date-only calendar values without timezone
shifts. Follow the detailed time contract in this plan.

Use React, TypeScript and Material UI (@mui/material with Emotion) for every
page. Use one shared theme, ThemeProvider and CssBaseline, with free
Core/Community components by default. Follow docs/MATERIAL_UI.md and load
ledger-material-ui automatically for UI work. Verify MUI styling/SSR in the
actual Next.js/Node container runtime with matching router/cache adapters.

Use a calculation engine independent of the UI and a
repository interface backed by PostgreSQL in the Compose deployment, plus
an optional explicitly selected browser demo adapter. Design PostgreSQL with one separate schema per user.
Deliver the schema migrations and tenant-isolation design with the prototype.
Do not claim PostgreSQL is connected when the app uses browser storage.

Use dated, versioned Malta tax and NI rule sets. Recheck the official sources
for the selected year before implementing them. Clearly label assumptions,
unsupported circumstances, and user overrides. Never apply another year's
rules or a resident tax treatment silently.

Use Docker and Docker Compose as the only deployment path. Deliver one
compose.yaml for the app/API, PostgreSQL, migration/bootstrap job and
backup/test profiles, as specified in section 17. After one-time local
configuration, docker compose up --build -d starts the stack. Default to
loopback-only access and owner authentication; do not expose it publicly
or invite others without explicit approval. Return the working local or
private address, run/backup/restore instructions and actual test results.
```

## 2. Scope and delivery boundary

**First release:** an owner-only Docker/Compose prototype with fictional data, working record editing, linked calculations, a balanced ledger and balance sheet, Profile, automatically populated form drafts and actual PostgreSQL persistence. The single Compose file includes the app/API, database, migration/owner-bootstrap job and backup/test profiles. Server-verified identity and tested user-to-schema isolation are required for this database-backed mode.

**Optional browser demo:** retain a clearly selected demo adapter for isolated fictional scenarios if useful. It is not the default Compose persistence mode, does not prove server/database isolation and must never be an automatic fallback after database failure. Production tax-rule validation and further hardening remain later work.

Form preparation, including conditional VAT drafts, is now in scope. Automatic government submission/payment, a payroll calculation engine, bank integrations, email delivery, receipt OCR and invoice PDF generation remain later extensions. Employer and specialist forms must be identified when applicable, with preparation support stated explicitly.

### Page requirements

| Page / route | Required behavior | Calculation effect |
| --- | --- | --- |
| Dashboard `/` | Income, business expenses, operating profit, tax, NI, profit after estimated tax/NI, balance-sheet summary; monthly chart; scenarios | Cards identify their basis and reconcile to the appropriate accounts/calculation result |
| Expenses `/expenses` | Add/edit/delete; search/filter; incurred date, optional payment date, operating/capital classification, category, business and deductible percentages, payment account | Paid operating costs affect cash P&L; incurred costs/payables or capital assets affect the ledger; tax allowance is separate |
| Deductions `/deductions` | Add, edit, disable, delete additional income-tax adjustments; show amount, year, reason, validation status | Affects taxable income, separately from operating expenses |
| Invoices `/invoices` | Add, edit, void; unique number, client, description, amount, issue date, due date, status; mark paid with payment date | Only paid invoices enter the demo cash-planning income total |
| Balance Sheet `/balance-sheet` | As-of and comparison dates; assets, liabilities, equity; opening balances, owner movements, loans, equipment and adjustments; drill-down and export | Derived from balanced entries, with an exact reconciliation check |
| Tax & NI `/tax-ni` | Separate income/assessment/contribution years; prior-year NI basis; tax-basis bridge; rules and assumptions; payments made | Changes estimated liabilities and remaining planning reserves |
| Tax Forms `/tax-forms` | Applicability questions; versioned templates; automatically populated editable drafts; missing-field review; PDF/online-entry output | Uses an approved accounts/calculation snapshot with traceable field mappings |
| Profile & Account `/account` | Personal, contact, identity, tax, VAT, NI, residency, business, family and filing details as specified below | Feeds calculation eligibility, form selection and automatic population |

Use a persistent desktop sidebar and a compact mobile navigation menu. Show the active page, selected income year, currency EUR, sample-data status, and persistence status. Account identifiers should be fictional in seeded data and masked outside editing.

The dashboard should feel like a finance workspace built from Material UI components: neutral background, readable cards, a restrained indigo accent, clear charts, and amber labels beside estimates needing review. Include useful empty states, inline validation, keyboard access, and visible save feedback. Use the shared theme and component map in `docs/MATERIAL_UI.md` for every route.

### Profile requirements

Use a Profile section with grouped editable fields and a clear save action. Reuse saved values across forms instead of asking the user to retype them.

| Group | Fields / behavior |
| --- | --- |
| Personal | First name, surname, optional other names/title, date of birth, nationality/citizenship |
| Identity | ID card number, issuing country/document type, separate income-tax number/TIN, NI/social-security number; allow a foreign identifier where applicable |
| Contact | House/building number or name, street, locality, postcode, country, email, phone; optional separate business/correspondence address |
| Residency | Malta tax resident / resident abroad / dual or uncertain; countries of tax residence, effective dates, ordinarily resident status, domicile, relevant arrival/departure dates |
| Business and VAT | Trading name, activity/business type, commencement/cessation dates, VAT number, VAT article(s) with effective dates, registration status, VAT periods, EU/non-EU transactions and B2B/B2C activity |
| Tax computation | Income/basis year, assessment year, marital/civil status, joint/separate filing choice, responsible-spouse details when relevant, dependent children/education where relevant, other income and approved deductions/credits |
| NI eligibility | Birth date/cohort, self-occupied status, full-time/part-time activity, other employment, student/pensioner status, prior-year NI basis, contribution weeks, exemptions/concessions with evidence |
| Filing setup | Existing tax registration, employees/PE number if relevant, prior returns, actual payment references, accountant/representative details if used |

A foreign national can be a Malta tax resident: nationality, residence country, tax residency and domicile must be separate fields. Do not force a single “Maltese versus foreign” option to determine tax treatment. Unsupported or uncertain residence/eligibility remains “Needs review”. Do not invent identifier formats or assume the ID-card number always equals the tax number. Preserve leading zeros and letters. Conditional fields should appear only when relevant; fields not used by a supported rule must not change its result silently.

### UTC processing and browser-local display

- Store timestamp instants as UTC ISO 8601 values ending in `Z`; use PostgreSQL `timestamptz` and UTC database/session settings. Audit timestamps, exports, background processing and instant comparisons use UTC.
- Frontend timestamp display uses the browser locale and `Intl.DateTimeFormat().resolvedOptions().timeZone`; show the timezone where a displayed time matters. Never hardcode Malta time in the UI or infer display timezone from nationality/address.
- Calendar-only values use ISO `YYYY-MM-DD` and PostgreSQL `date`: birth date, invoice/recognition/payment dates, balance-sheet posting/as-of dates, VAT periods and tax years. Calculate their periods as calendar values; do not turn them into midnight instants and shift them through a browser timezone.
- A legal deadline with an actual cutoff time needs its authoritative jurisdiction/timezone recorded and conversion to UTC before comparisons. A date-only deadline stays date-only until a verified cutoff exists. Browser display does not redefine tax periods or statutory deadlines.
- Verify DST transitions, users on both sides of UTC, year-end timestamps, and browser timezone changes. A timestamp may display on the previous/next day; its associated date-only ledger posting and tax year must stay unchanged.

## 3. Application architecture

Use Next.js with React/TypeScript, Material UI (`@mui/material`) and Emotion on a production Node.js runtime inside Docker. The app image serves the UI and authenticated same-origin API; PostgreSQL runs in the same Compose project. Keep components, application services, calculations, rule data, and persistence adapters separate. Use the existing repository's test tools where possible.

### Required Material UI foundation

Use one shared typed `createTheme`, root `ThemeProvider` and `CssBaseline`. Centralize palette, typography, spacing, breakpoints, shape and component defaults; compose reusable domain controls from MUI components. Use MUI Drawer/AppBar/List navigation, Cards, TextFields/FormControls, Tables, Dialogs, Alerts and progress states across all routes. Community Charts/Data Grid/Date Pickers are optional; preserve accessible alternatives and exact money/date semantics. Use `sx` for local styles, `styled()` for repeated wrappers and theme components for global defaults. See `docs/MATERIAL_UI.md` for the full component map and acceptance criteria.

As verified on 12 November 2026, [MUI lists v9 as its stable supported major](https://mui.com/material-ui/getting-started/support/). Recheck support/peer dependencies when the later build starts, choose a compatible supported stable release and lock resolved versions. Core/Community packages are MIT; [Pro/Premium components require commercial licensing](https://mui.com/x/introduction/licensing/). Default to free components. Do not introduce paid packages/templates or another component library without applicable user authorization.

Validate MUI/Emotion SSR cache, streaming/style order and hydration in the actual Next.js/Node container before building all pages. Match the official router/cache adapter to the installed Next.js/MUI versions. Test direct reload, client navigation and production build. Keep browser timezone/date-only behavior correct and do not suppress general hydration defects. Record any real runtime blocker rather than silently changing the chosen architecture. This plan update adds no application dependencies or implemented UI.

### Diagram 1 — prototype and live-data architecture

```mermaid
flowchart TB
    UI["React and Material UI pages"] --> APP["Application services"]
    APP --> CALC["Pure calculation engine"]
    RULES["Versioned Malta rules"] --> CALC
    APP --> REPO["Finance repository interface"]
    REPO -. "Explicit demo mode" .-> DEMO["Browser demo adapter"]
    REPO --> API["Authenticated Node API"]
    API --> RESOLVE["User-to-schema resolver"]
    RESOLVE --> PG["PostgreSQL container"]
```

Solid links show the default database-backed Docker release. The dotted link is the optional explicitly selected browser demo mode. Both adapters return the same domain types; UI components must not implement database or tax logic.

| Layer | Responsibility |
| --- | --- |
| UI | Material UI components/shared theme, forms, navigation, chart presentation, loading/error states, accessible dialogs |
| Application services | Validate commands, save records, post/reverse balanced entries, recalculate, assess form applicability, automatically populate drafts and export |
| Calculation engine | Deterministic financial calculations with inputs, outputs, warnings, and rule versions |
| Rule repository | Effective-year tax bands, NI parameters, sources, eligibility notes, review status |
| Finance repository | Profile, business records, year settings, ledger entries/accounts, form drafts and saved snapshots |
| Form registry / mapper | Official templates, applicability rules, field definitions, transformations, rounding, source provenance and output validation |
| Adapters | Authenticated PostgreSQL persistence by default in Compose; explicitly selected browser demo adapter only |

Persist demo data under a versioned workspace key. Validate stored data when loading, handle unavailable storage without losing the current session, and show whether saving succeeded. A confirmed reset restores fictional records only. Keep scenario changes separate from saved records.

Use a server-side PostgreSQL driver over the private Compose network, resolving `db` as the service hostname. Keep SQL credentials and schema resolution on the Node backend. Do not replace PostgreSQL with another database or make managed database/hosting/login services mandatory. Follow `docs/DOCKER_DEPLOYMENT.md`.

## 4. PostgreSQL data design

### Physical separation

| Schema | Contents |
| --- | --- |
| `app` | Identity/schema registry, shared rule versions, blank official form-template/mapping versions, provisioning and migration metadata |
| `u_<opaque_user_uuid>` | That user's profile, business records, ledger, populated form drafts/answers, settings, snapshots and audit events |

Generate schema names from internal UUIDs; never derive them from names, emails, tax numbers, or NI numbers. One user owns one schema in the initial design. Adding accountants or shared business access is a later authorization model.

### Diagram 2 — entities inside one user schema

```mermaid
erDiagram
    PROFILE ||--o{ INVOICE : owns
    PROFILE ||--o{ EXPENSE : owns
    PROFILE ||--o{ TAX_PERIOD : configures
    TAX_PERIOD ||--o{ DEDUCTION : contains
    TAX_PERIOD ||--o{ CALCULATION_SNAPSHOT : records

    PROFILE {
        uuid id PK
        text business_name
        text residency
        text tax_number
        text ni_number
        text ni_birth_cohort
    }
    INVOICE {
        uuid id PK
        uuid profile_id FK
        text invoice_number UK
        bigint amount_cents
        date issue_date
        date due_date
        date paid_date
        text status
    }
    EXPENSE {
        uuid id PK
        uuid profile_id FK
        bigint amount_cents
        date paid_date
        integer business_use_bps
        integer deductible_bps
        text category
    }
    TAX_PERIOD {
        uuid id PK
        uuid profile_id FK
        integer income_year
        integer contribution_year
        bigint prior_year_ni_basis_cents
        text tax_rule_version
        text ni_rule_version
    }
    DEDUCTION {
        uuid id PK
        uuid tax_period_id FK
        bigint amount_cents
        boolean enabled
        text validation_status
    }
    CALCULATION_SNAPSHOT {
        uuid id PK
        uuid tax_period_id FK
        jsonb inputs
        jsonb outputs
        text rule_fingerprint
        timestamptz created_at
    }
```

This diagram shows the principal relationships, not every column. Add the full Profile fields above, client details, descriptions, recognition/incurred dates, payment-account references, operating/capital classifications, settings overrides and timestamps through migrations.

Additional entities for Balance Sheet and Tax Forms:

| Entity | Key fields / relationships |
| --- | --- |
| `ledger_accounts` | ID, code, name, asset/liability/equity/income/expense type, current/non-current classification |
| `journal_entries` | ID, posting date, source type/ID/version, entry kind, description, reversal reference |
| `journal_lines` | Entry FK, account FK, debit cents, credit cents; at least two lines per posted entry |
| `balance_sheet_snapshots` | As-of date, ledger revision, totals, reconciliation status and source snapshot |
| `form_applicability` | Period, questionnaire version, answers, applicable forms/reasons, unresolved conditions |
| `form_drafts` | Template/mapping versions, source snapshot FK, populated field values/provenance, overrides, completeness/review status |
| Shared `form_templates` | Official title/code, applicable years, source URL, checksum, mapping version, supported output type |

Blank generic templates/mappings may be shared; user-uploaded official copies and populated forms remain private to the user's schema/storage. For VAT-enabled records, retain net/VAT/gross amounts, tax-point date, treatment, recoverability, and counterparty country/VAT identifier. Keep extra personal-return inputs separate from business ledger records.

Key constraints and indexes:

- Money uses integer EUR cents, or an explicitly equivalent exact decimal representation. Percentages use basis points, with ranges enforced from 0 to 10,000.
- Invoice numbers are unique within the user's schema. A paid invoice requires a payment date; unpaid, draft, and void invoices have no recognized payment.
- Store dates independently of tax periods. An invoice issued in December and paid in January belongs to January's income in the demo cash model.
- Additional deductions belong to an income year. Prevent duplicates and prohibit claiming a recorded business expense again as an additional deduction.
- Store rule identifiers with each period and immutable snapshot. Snapshots are historical evidence; the current dashboard recalculates from current records.
- Index payment dates, invoice status/number, expense categories, and period relationships. Use foreign keys and validated enums/check constraints.
- Track before/after metadata for live financial edits. Keep identifiers and unnecessary personal details out of logs.
- Reject entries unless total debits equal total credits exactly in cents; write all lines atomically. Use source/version uniqueness to avoid duplicate postings; reverse and replace posted entries when editing.
- Link drafts to immutable inputs and template/mapping versions. Source edits mark affected forms stale; regeneration must preserve or explicitly review manual overrides.
- Timestamp columns use UTC instants; calendar columns use `date`, as specified in the time contract.

Deliver separate control-schema and user-schema migrations, a provisioning routine, and migration-version tracking. Schema creation uses a privileged provisioning role; ordinary requests cannot create or drop schemas.

## 5. User isolation in the live backend

### Diagram 3 — authenticated tenant resolution

```mermaid
sequenceDiagram
    participant B as Browser
    participant A as Node API
    participant R as User registry
    participant P as PostgreSQL
    B->>A: Request with verified session
    A->>A: Validate identity
    A->>R: Resolve internal user and schema
    R-->>A: Server-controlled schema mapping
    alt Authorized user and valid mapping
        A->>P: Begin transaction
        A->>P: Query qualified schema with bound values
        P-->>A: User records
        A->>P: Commit
        A-->>B: Return permitted records
    else Missing identity or invalid mapping
        A-->>B: Reject without reading tenant data
    end
```

Resolve the user from server-verified identity on every request. Ignore user-supplied schema names or owner IDs. Look up the schema in the server-controlled registry, validate its generated format, and quote it as an SQL identifier. Bind record values as parameters; SQL schema identifiers cannot be supplied as ordinary value parameters.

Prefer explicitly schema-qualified queries. If a driver uses `search_path`, make it transaction-local and test pooled connections for leakage. Never trust a connection's previous tenant state.

Separate schemas organize and isolate data logically, but a shared database role with access to every schema remains privileged. Enforce application authorization, use restricted database roles, and prove isolation with integration tests before enabling real multi-user access. Browser demo storage does not meet this requirement.

## 6. Calculation contract

### Reporting basis

Retain a **cash-planning view** using paid invoices and paid operating expenses. Add an accrual accounting view linked to the balance sheet (section 8), with a visible bridge to the selected tax basis. Cash planning alone is not validated statutory accounts. Support full invoice payments initially; partial payments and credit notes are later extensions.

The original numerical fixture remains VAT-free. VAT form preparation needs explicit net/VAT/gross amounts, tax-point dates and reviewed treatments. Post output/recoverable VAT separately and include irrecoverable VAT in the relevant cost/asset. Never derive a VAT return from VAT-free sample totals or silently treat unknown VAT as zero. Automatically derived VAT boxes require tested rules; verified manual amounts may complete fields with their provenance shown.

Monthly/date filters affect period income and P&L. Annual tax and NI estimates remain explicitly annual, using their own income/contribution years. Do not silently prorate annual tax bands when a month is selected.

### Diagram 4 — calculation branches

```mermaid
flowchart TB
    RECORDS["Invoices and expenses"] --> BASIS["Select dates and reporting basis"]
    BASIS --> PROFIT["Income less business costs"]
    PROFIT --> TAXBASE["Add disallowed costs; subtract extra deductions"]
    PROFILE["Residency and tax status"] --> ELIGIBLE{"Tax treatment supported?"}
    ELIGIBLE -->|Yes| TAX["Apply selected annual tax rules"]
    ELIGIBLE -->|No| REVIEW["Show validation required"]
    TAXBASE --> ELIGIBLE
    PRIOR["Prior-year NI basis and eligibility"] --> NI["Apply contribution-year NI rules"]
    PROFIT --> NET["Profit after estimated tax and NI"]
    TAX --> NET
    NI --> NET
```

If tax or NI eligibility is unsupported, its result and the combined after-tax figure must be unavailable, with a reason. Do not turn an unavailable estimate into zero. P&L remains usable.

### Core formulas

```text
business cost       = expense amount × business-use proportion
allowable cost      = business cost × tax-deductible proportion
operating profit    = income received − total business costs
tax add-backs       = total business costs − total allowable costs
taxable income      = max(0, operating profit + add-backs − extra deductions)
estimated tax       = tax function(taxable income, selected annual rule set)
estimated NI        = NI function(prior-year basis, eligibility, contribution year)
profit after tax/NI = operating profit − estimated tax − estimated NI
remaining tax       = max(0, estimated tax − tax already paid)
remaining NI        = max(0, estimated NI − NI already paid)
```

Show overpayments separately. Profit after estimated tax/NI is a planning measure, not a bank balance. NI and personal tax do not reduce operating profit in the P&L presentation. Whether NI can reduce chargeable income is a separate validation item; default to no such reduction in this illustrative model and label that assumption.

The formulas above describe the cash-planning fixture. Accounting profit uses recognized revenue and incurred operating expenses. Capital purchases, loan principal and owner movements are ledger movements; book depreciation and tax capital allowances are separate. Tax Forms must use a reviewed tax-basis reconciliation rather than whichever dashboard view is selected.

Use exact arithmetic, an explicit rounding policy, and a returned breakdown rather than calculating each card independently. Never carry forward a loss, invent a tax credit, or cap a deduction without a rule supporting it.

### Initial official reference values

These are researched starting values for **2026**, not permission to reuse them for another year. Recheck sources when building.

| Standard resident computation | Tax-free threshold | End of 15% band | End of 25% band | Higher band |
| --- | ---: | ---: | ---: | ---: |
| Single | €12,000 | €16,000 | €60,000 | 35% above €60,000 |
| Married | €15,000 | €23,000 | €60,000 | 35% above €60,000 |
| Parent | €13,000 | €17,500 | €60,000 | 35% above €60,000 |

Source: [MTCA — 2026 individual tax rates](https://mtca.gov.mt/personal-tax/tax-rates/tax-ratesindividuals/2026), checked 10 November 2026. Eligibility for each computation requires validation. Enhanced child-related computations, non-resident treatment, remittance-basis cases, and special regimes are outside the initial supported calculator.

The official 2026 Class 2 table uses the preceding year's net profit/income. For the standard self-occupied model, it lists a €36.18 weekly minimum, a 15% band, and weekly caps of €83.89 for people born from 1 January 1962 or €73.56 for the older cohort. Source: [DSS — Class 2 contributions 2026](https://socialsecurity.gov.mt/en/information-and-applications-for-benefits-and-services/social-security-contributions/social-security-contributions-class-2-2026/), checked 10 November 2026.

For the sample model, use contribution year 2026, basis year 2025, and 52 contribution weeks. Calculate the weekly amount from the prior-year basis divided by 52, apply the relevant limits, and round weekly to cents before multiplying by contribution weeks. The divisor, payable-week count, rounding, lower-income treatment, and eligibility must remain explicit validation items. Do not infer exemption automatically from low or zero profit. Mixed employment, part-time concessions, farmers, pensioners, and other exceptions require separate handling.

### Scenarios

Provide additional-income, additional-business-cost, and additional-deduction inputs. Display baseline and scenario results together with a clear scenario label. Scenario costs default to wholly business and wholly allowable, visibly stated. Keep these inputs out of saved invoices and expenses. Resetting a scenario must restore the baseline without changing records. Any edited tax/NI parameters create a custom planning rule set visibly marked as unvalidated.

## 7. Invoice behavior

### Diagram 5 — invoice lifecycle

```mermaid
stateDiagram-v2
    [*] --> Draft
    Draft --> Unpaid: Finalize record
    Draft --> Void: Void
    Unpaid --> Paid: Record full payment and date
    Paid --> Unpaid: Reverse payment with confirmation
    Unpaid --> Void: Void with confirmation
    note right of Unpaid
        Overdue is derived from due date.
        It is not a stored lifecycle state.
    end note
```

Finalizing creates an unpaid record; it does not send an email. Paid invoices enter income using their payment date. Payment reversal removes that recognition and recalculates affected years. Require reversal before voiding a paid invoice, retain the audit history in live mode, and exclude void records from income and outstanding totals.

## 8. Balance Sheet

Show **Assets = Liabilities + Owner's equity** at a selected date, with comparison date and drill-down to entries. P&L covers a period; a balance sheet reports a position at a date. General conceptual reference: [business.gov.au — Balance sheet](https://business.gov.au/finance/financial-tools-and-templates/set-up-a-balance-sheet). The applicable Maltese reporting framework still requires review.

| Group | Initial accounts |
| --- | --- |
| Current assets | Business bank/cash, receivables, stock where relevant, prepayments, recoverable VAT where applicable |
| Non-current assets | Equipment cost less accumulated depreciation |
| Current liabilities | Supplier bills, accruals, short-term loan principal, VAT payable where applicable |
| Non-current liabilities | Longer-term loan principal |
| Owner's equity | Opening capital, contributions, accumulated profit/loss, current accounting profit/loss, less drawings |

Provide forms on this page for opening balances, contributions/drawings, loans, equipment and accounting adjustments. Require posting date, accounts, amount and explanation. Use Expenses for unpaid supplier bills. Manual stock valuations/depreciation adjustments are sufficient for the demo; distinguish them from tax allowances.

### Diagram 6 — postings and reporting bases

```mermaid
flowchart TB
    DOCS["Invoices, bills and payments"] --> POST["Balanced posting service"]
    OWNER["Opening balances, loans and owner movements"] --> POST
    POST --> LEDGER["Dated journal entries"]
    LEDGER --> BS["Balance sheet at selected date"]
    LEDGER --> PL["Accounting profit and loss"]
    DOCS --> CASH["Cash-planning profit and loss"]
    PL --> BRIDGE["Accounting and tax reconciliation"]
    CASH --> BRIDGE
    BRIDGE --> FORMS["Reviewed form inputs"]
```

Initial VAT-free posting rules:

- Recognized invoice: debit receivables, credit revenue. Payment: debit bank, credit receivables. Drafts do not post; payment reversal restores the receivable without deleting earned revenue.
- Supplier operating bill: debit business expense, credit payables; settlement debits payables and credits bank. A private portion funded by the business goes to drawings.
- Equipment: debit asset, credit bank/payables. Depreciation separately debits expense and credits accumulated depreciation.
- Loan proceeds increase bank and loan liability. Repayment principal reduces that liability; interest is a separate expense.
- Owner contributions increase capital; drawings reduce equity. They are not trading revenue or operating expenses.
- Keep personal tax/NI planning reserves separate. Do not automatically book estimated personal liabilities as business liabilities. The initial sole-trader policy treats personal payments from business funds as drawings, requiring accountant review.

Derive current-period earnings from the accounting P&L. Carry opening capital/accumulated profits forward without counting the same profit twice. Reject unbalanced entries/opening balances and show the exact difference. Never automatically plug it into capital or suspense. Export the balance sheet with as-of date, basis, ledger revision and reconciliation status. Scenarios must not alter posted balances.

## 9. Tax Forms — downloads and automatic population

Checked: **10 November 2026**. The project package contains downloaded original PDFs, a `forms_manifest.json` with hashes/source URLs, and field inventories. These files are templates/references, not filled or submitted returns. Form selection depends on filing circumstances; unknown answers remain “Needs review”.

### Applicability

| Form / document | When relevant | System behavior |
| --- | --- | --- |
| Personal Income Tax Return and Self-Assessment | Ordinary annual filing for trading income and the taxpayer's other reportable income | Prefill identity, supported business figures, deductions/credits and payments; collect remaining personal/spouse/other-income inputs [S1, S2] |
| Profit and Loss Account attachment | Annual trading/business income; official guide calls for signed P&L accounts | Automatically populate the downloaded MTCA P&L from reviewed accounts, including stock/category fields where applicable [S2, S3] |
| PT1 provisional-tax / Class 2 advice | Relevant provisional tax and NI obligations | Use actual issued advice/reference; populate relevant SSC/payment fields and reconcile payments. Do not recreate the preprinted provisional-tax benchmark from a forecast [S4, S5] |
| TA22 Part-Time Self-Employed | Only qualifying part-time activity under the final-tax rules | Check eligibility and applicable-year rules; populate draft fields without taxing the same covered income again in the ordinary return [S2, S6] |
| Article 10 VAT return | Article 10 registration for the assigned period | Populate verified output/input VAT boxes from VAT records; flag unsupported treatments [S7] |
| Article 11 VAT declaration | Domestic small-enterprise exemption registration | Populate the declaration's required turnover/details using current rules [S7, S8] |
| Article 12 declaration and notices of payment | Relevant acquisitions/foreign services with Maltese reverse-charge obligations for a person not under Article 10 | Detect relevant records and both declaration/payment requirements; Article 11 and 12 obligations may coexist [S7, S9] |
| Recapitulative Statement / EU sales listing | Reportable intra-EU supplies/services | Use verified transaction rules, customer VAT IDs, countries and amounts [S7] |
| Article 11A SME quarterly declarations | Malta-established trader using the cross-border EU SME exemption | Separate conditional country-turnover/eligibility branch, distinct from domestic Article 11 [S8] |
| Return Attachments, e.g. RA15 MicroInvest | A specific deduction/credit is claimed and conditions/approvals are met | Add only relevant attachments and approval/evidence inputs [S1, S10] |
| Provisional Tax Reduction | A justified reduction application | Separate reviewed draft, using issued benchmark and explanation [S11] |
| AF1 / AF correction | An earlier return or tax statement needs correction | Preserve original filing and calculate old/new/difference amounts; choose the correct correction route [S1] |
| FS4 / FS5 / FS3 / FS7 | Business has employees | Employer obligations and templates; payroll-derived filling needs payroll data. An employer-issued FS3 can instead be an input to the owner's personal return [S12] |
| Initial income-tax / VAT registration | New or changed registration | Checklist and official registration route, separate from recurring returns [S9] |

The current TA22 service describes 10% final tax on qualifying net profit up to €12,000, subject to qualifying main employment/student/pensioner status, Jobsplus registration and other conditions. Check all conditions and the applicable year. TA22-covered income does not by itself determine whether another annual return is required. [S6]

A balance sheet is available as a supporting account; do not label it a universally compulsory annual-return attachment without an applicable instruction. Detect other regimes, such as OSS/IOSS or foreign establishment, when the profile/activity indicates them; unsupported cases need review.

### Official downloads included in the project

| Template | Direct official download | Pack location / condition |
| --- | --- | --- |
| P&L Account | [PDF](https://mtca.gov.mt/docs/default-source/documents/personal-tax/individual/profit-and-loss-mlt-eng.pdf?sfvrsn=e931ac2f_1) | `resources/forms/mtca/profit_and_loss/original.pdf` |
| Provisional Tax Reduction | [PDF](https://mtca.gov.mt/docs/default-source/documents/top-bar/eservices/personal-tax/pt-reduction-form.pdf?sfvrsn=5c79deaf_8) | `resources/forms/mtca/pt_reduction/original.pdf`; conditional |
| AF1 adjustment | [PDF](https://mtca.gov.mt/docs/default-source/documents/personal-tax/self-employed/downloads/af1-adjustment-form.pdf?sfvrsn=d0979ec4_1) | `resources/forms/mtca/af1/original.pdf`; corrections only |
| RA15 MicroInvest | [PDF](https://mtca.gov.mt/docs/default-source/documents/personal-tax/individual/return-attachments/mtca-ra15-mlt-eng.pdf?sfvrsn=6ea70ea5_1) | `resources/forms/mtca/ra15/original.pdf`; approved credit only |
| Responsible Spouse | [PDF](https://mtca.gov.mt/docs/default-source/documents/personal-tax/individual/responsible-spouse-form-mlt-eng.pdf?sfvrsn=b40a8915_1) | `resources/forms/mtca/responsible_spouse/original.pdf`; where relevant |
| FS3 earnings statement | [PDF](https://mtca.gov.mt/docs/default-source/documents/personal-tax/fss-system/online-services---employers/mtca-fs3-mlt-eng.pdf?sfvrsn=f0f3d143_3) | `resources/forms/mtca/fs3/original.pdf`; employer output/input distinction |
| FS4 status declaration | [PDF](https://mtca.gov.mt/docs/default-source/documents/personal-tax/fss-system/online-services---employers/mtca-fs4.pdf?sfvrsn=53f02313_4) | `resources/forms/mtca/fs4/original.pdf`; employee circumstances |
| FS5 monthly advice | [PDF](https://mtca.gov.mt/docs/default-source/documents/personal-tax/fss-system/online-services---employers/mtca-fs5-mlt-eng.pdf?sfvrsn=9e106a87_1) | `resources/forms/mtca/fs5/original.pdf`; employer only |
| FS7 annual reconciliation | [PDF](https://mtca.gov.mt/docs/default-source/documents/personal-tax/fss-system/online-services---employers/mtca-fs7-mlt-eng.pdf?sfvrsn=dac914a4_1) | `resources/forms/mtca/fs7/original.pdf`; verify issued/barcoded requirements |

Also include the official **assessment 2026 / basis 2025 tax-return guide** and **PT/SSC guide** under `resources/guides/mtca/`. Guides are not blank returns. The PT guide contains historical examples; use current rates separately.

### Forms requiring an online or taxpayer-issued version

| Item | Official access | Integration requirement |
| --- | --- | --- |
| Annual personal return | [myTax](https://mytax.mtca.gov.mt/) | A current generic blank PDF was not verified. Acquire the taxpayer-issued copy or map the actual online fields; preserve printed references/barcodes |
| PT1 | [myTax](https://mytax.mtca.gov.mt/) and the taxpayer's issued advice | Use real benchmark/reference and the applicable period; the guide's sample is not an issued advice |
| TA22 | [Official TA22 route](https://mtca.gov.mt/personal-tax/self-employed/part-time-self-employment) | Current official route is online; legacy PDF was not verified. Acquire a current template or implement verified online-field drafts |
| VAT Articles 10/11/12 and listings | [VAT Online Services](https://mtca.gov.mt/1/top-level-menu-bar/eservices/vat/vat-online-services) | Verify current period/article/fields; online-only services cannot be represented as an official downloadable blank PDF |

For Article 12, the authority directs the declaration and notices of payment online. Do not bundle an obsolete sample as a current usable return. [S14]

All nine downloaded form PDFs were inspected and have **no AcroForm fields or page widgets**. They are flat originals. Build and visually test coordinate overlays (or separately validated fillable derivatives) for these files; preserve the source PDFs unchanged. The package includes page text anchors to help mapping. No populated form or working autofill implementation is claimed at this planning stage.

### Automatic population contract

1. Load the pinned template and verify its manifest checksum/year. A changed official PDF needs a new mapping version.
2. Assess applicability from Profile, period and transaction facts. Keep eligibility separate from whether a template is available.
3. Freeze reviewed accounts/calculation inputs and the tax-basis bridge. Do not copy cash-planning or after-tax profit into a statutory profit field without the required reconciliation.
4. Populate verified fields automatically. Reuse first name/surname, address, tax/ID/VAT/NI identifiers only in the fields that require them. Each field stores its source, transformation, rounding and conditional requirement.
5. Show calculated values and missing inputs in one editable review screen. Preserve manual overrides with reasons; unknowns stay blank. Business-only records are not a complete personal return when other income/spouse sections apply.
6. Produce a populated official PDF when a suitable official/user-issued template is available: use AcroForm fields where reliable, or a visually tested coordinate overlay for flat PDFs. Preserve originals, barcodes and declarations. Leave signatures blank. Inspect canonical field values and widget appearances as well as the rendered result.
7. For online-only services, automatically populate the app's matching draft and provide the reviewed field-by-field transfer pack. Native government-portal filling needs an actual supported integration; do not claim an API or cross-origin browser access exists. Submission/payment requires its own explicit user action.
8. Save template/mapping versions, input snapshot, checks and overrides. Source changes mark drafts stale; regeneration must handle overrides explicitly. Template links alone do not satisfy automatic population.

Primary acceptance path: a populated P&L attachment and an annual-return draft (official PDF if acquired; otherwise a labelled online-entry draft) plus the PT1/Class 2 worksheet. Add applicable TA22/VAT drafts with verified fields and complete missing-data flows. Employer/advanced-credit forms need the relevant data and tested mappings before being advertised as supported.

### Diagram 7 — selection, automatic filling and review

```mermaid
flowchart TB
    FACTS["Profile, period and transactions"] --> SELECT["Determine applicable forms"]
    SELECT --> TEMPLATE{"Correct template and mapping?"}
    TEMPLATE -->|No| PENDING["Acquire current form or resolve mapping"]
    TEMPLATE -->|Yes| FILL["Automatically populate snapshot values"]
    FILL --> CHECK{"Required fields and reconciliation complete?"}
    CHECK -->|No| INPUT["Supply missing information"]
    INPUT --> FILL
    CHECK -->|Yes| REVIEW["Review populated draft"]
    REVIEW --> EXPORT["Export PDF or online-entry draft"]
```

### Years, rounding and deadlines

The published 2026 individual guide covers **2025 income / assessment 2026**. Keep that separate from the original 2026-income planning fixture. Load verified 2025 rules before demonstrating that filing cycle; acquire the proper later template for 2026 income rather than reusing a 2026-assessment form. [S2]

Income year, assessment year, NI contribution year, VAT period, template version and UTC timestamps are separate fields. Preserve cents internally; apply each form's field-specific rounding only at the mapping layer. The 2025-basis guide distinguishes income, deduction and tax rounding, so one global rounding operation is insufficient. [S2]

Deadline rules are dated and overridable by official notices. The 3 June 2026 announcement moved that year's individual-return filing/payment deadline to 31 July 2026, overriding the older date printed in the booklet. Do not reuse the extension for another year. Convert verified cutoff instants to UTC; do not invent a midnight cutoff for a date-only notice. [S13]

### Official source register

| ID | Official source |
| --- | --- |
| S1 | [Self-employed tax return cycle, accounts, RAs and corrections](https://mtca.gov.mt/personal-tax/self-employed/tax-return-cycle) |
| S2 | [Tax-return guide: assessment 2026, basis 2025](https://mtca.gov.mt/docs/default-source/documents/personal-tax/individual/tax-return-booklet-individuals/mtca-tax-booklet-2026-eng-17-03.pdf?sfvrsn=5ca02b73_1) |
| S3 | [MTCA Individual downloads and P&L](https://mtca.gov.mt/personal-tax/individual/downloads) |
| S4 | [Provisional Tax and Social Security Contributions guide](https://mtca.gov.mt/docs/default-source/documents/personal-tax/individual/tax-return-cycle/pt-booklet730742a2-5244-4a68-81a5-6af28f61d15f.pdf?sfvrsn=b6a5c20c_1) |
| S5 | [Government Class 2 payment service](https://www.servizz.gov.mt/en/Services/web-02232) |
| S6 | [Government TA22 service and eligibility](https://www.servizz.gov.mt/en/services/web-00412) |
| S7 | [Article 10/11/12 form instructions and EU listings](https://mtca.gov.mt/personal-tax/self-employed/instructions-on-submission-of-forms) — verify current forms; some linked tutorials are old |
| S8 | [SME exemption, including 2025 changes and Articles 11A/11B](https://mtca.gov.mt/business-tax/vat1/vat-information/small-and-medium-enterprises-(smes)) |
| S9 | [Sole-trader income-tax and VAT registration](https://mtca.gov.mt/personal-tax/self-employed/registration) |
| S10 | [Return Attachments](https://mtca.gov.mt/personal-tax/individual/ra-forms) |
| S11 | [Provisional-tax reduction PDF](https://mtca.gov.mt/docs/default-source/documents/top-bar/eservices/personal-tax/pt-reduction-form.pdf?sfvrsn=5c79deaf_8) |
| S12 | [Employer reporting obligations](https://mtca.gov.mt/personal-tax/fss-system/reporting-obligations) |
| S13 | [2026 deadline announcement](https://mtca.gov.mt/news-results-page/2026/06/03/tax-returns-submission-deadline) |
| S14 | [Article 12 online declarations and notices of payment](https://mtca.gov.mt/news-results-page/2019/12/23/online-submission-of-vat-declaration-and-notice-of-payment-of-vat-online---registered-persons-under-article-12) |

Recheck actual templates, portals and legal rules when implementing. “Downloaded” means the source PDF is in the package; it does not mean its fields have been mapped or a form has been filled. `forms_manifest.json` records the actual download and automation-readiness state.

## 10. Assumption and rule registry

Every calculation must identify its rule versions, applicable years, assumptions, and overrides. Distinguish “source checked” from “eligibility validated”; reading an official rate table does not validate a user's tax circumstances.

| Item | Prototype behavior | Validation needed before real reliance |
| --- | --- | --- |
| Accounting basis | Separate cash and accrual views with reconciliation | Statutory accounts, recognition, tax adjustments and reporting framework |
| Balance sheet | Balanced postings and explicit owner movements/opening balances | Valuation, depreciation, stock, accruals and personal tax/NI classification |
| Residency/domicile | Calculate only explicitly supported ordinary resident cases | Remittance basis, foreign income, minimum tax, non-resident rules |
| Tax computation | Standard single/married/parent selection | Eligibility, enhanced family computations, rebates and special regimes |
| Expense allowance | User-entered business and deductible percentages | Category rules, capital allowances, evidence, restricted expenses |
| Additional deductions | Separate annual adjustments, visibly assumed | Eligibility, limits, supporting evidence, duplicate prevention |
| NI | Prior-year basis with explicit cohort and contribution year | Class liability, exemptions, concurrent employment, concessions, weeks and rounding |
| NI tax treatment | No deduction from taxable income in the sample | Applicable treatment for the user's circumstances |
| Years and payments | Separate income, contribution and payment records | Assessment-year labels, provisional payments and filing deadlines |
| VAT | Conditional form preparation and explicit VAT-enabled data; original fixture stays VAT-free | Registration, tax points, rates, recovery, boxes and cross-border rules |
| Forms | Pinned official templates and automatic field mapping | Applicability, rounding, completeness, attachments and submission channel |
| Time | UTC processing/timestamps and browser-local presentation | Verified legal deadline cutoffs; date-only tax periods preserved |

Store each rule's ID, version, effective year, source URL, checked date, review status, and eligibility notes. Keep a user acknowledgment separate from professional validation. Unknown years and unsupported profiles must produce an explanation instead of a plausible-looking number.

## 11. Implementation order

| Step | Work package | Completion evidence |
| --- | --- | --- |
| 1 | Inspect repo and Docker/Compose contract; confirm domain, profile/time and official sources; validate MUI/Emotion/Next.js/Node integration | Scope/private access preserved; compatible locked UI dependencies, direct reload/navigation and production build verified |
| 2 | Implement calculations, posting rules and fixtures | Independent numerical and balancing tests pass |
| 3 | Implement authenticated API/PostgreSQL repositories, schema upgrades, owner bootstrap, seed/reset and all eight MUI routes | Edits survive reload/recreation; isolation, navigation and failure states work |
| 4 | Build Balance Sheet, linked accounting P&L and tax-basis bridge | Ledger balances and report drill-downs reconcile |
| 5 | Integrate downloaded templates/manifest, field mappings and automatic filling | Populated PDFs/drafts preview and export; missing/stale data handled |
| 6 | Add scenarios, filters, Profile validation, UTC/browser display and exports | Basis, dates and source values stay consistent |
| 7 | Deliver one Compose file, production Dockerfile, migration/readiness gates, persistent volumes and backup/restore tooling | Actual PostgreSQL mode and private interfaces verified; restore evidence recorded |
| 8 | Complete required suites, Code Reviewer review and human UAT evidence; run applicable release checks | All eleven categories accounted for; findings resolved; passed/failed/skipped/unrun and actual acceptance reported |
| 9 | Build and run the private Docker/Compose stack | One startup command after setup; working local/private address and owner authentication verified |

The default Compose acceptance path requires actual PostgreSQL and server identity. Missing configuration is an explicit blocker; do not mark the stack complete using browser storage. This current package remains a plan for a later build.

## 12. Test plan

### Required suites to create and maintain

Create all eleven suite categories below during relevant application milestones and keep them updated whenever behavior, rules, mappings, contracts or runtime change. Empty/placeholder/skipped tests do not count as implemented suites. Use fictional fixtures and independently derived expected results. Detailed ownership, execution gates and evidence requirements are in `docs/TEST_STRATEGY.md`.

| Required suite | Ledger Malta coverage |
| --- | --- |
| Unit Testing | Pure tax/NI and exact-money boundaries, ledger validation, form transformations and calendar/instant helpers |
| Integration Testing | Services/repositories/adapters, APIs, PDF pipeline, migrations and actual live-PostgreSQL tenant isolation |
| System Testing | Assembled app in the intended runtime; cross-module record/report/form lifecycles, persistence and recovery |
| Acceptance Testing (UAT) | Human-reviewed sole-trader workflows; accepted/rejected/unresolved evidence separate from legal/tax validation |
| End-to-End (E2E) Testing | Browser journeys across routes, editing/recalculation, payment/reversal, Profile save, draft review/export and reload |
| Regression Testing | Stable critical cases and meaningful cases for fixed defects; use tags/reuse rather than duplicating suites |
| Smoke & Sanity Testing | Fast build/start/routes/assets/private-access checks plus focused verification of a fix |
| Performance Testing | Large fictional datasets, reports/filters/queries/PDFs and concurrency; recorded workloads and measurable budgets |
| Security Testing | Auth/authz, cross-user access/export, schema/SQL injection/leakage, XSS/CSRF where applicable, secrets/PII, imports/exports and dependencies |
| Usability Testing | Realistic tasks, comprehensible finance/residency/form language, keyboard/screen-reader/focus behavior and observed issues |
| Compatibility Testing | Supported browser/device/runtime matrix, mobile/zoom, locale/timezone/DST, date-only values, PDFs and MUI SSR/hydration |

Project Admin identifies impacted suites in change briefs. QA owns the inventory/results; implementation specialists maintain their cases, DevOps wires CI and Code Reviewer checks requirements/test quality. Run fast affected suites per change and broader system/E2E/security/performance/compatibility/usability checks at appropriate release/change gates. Record human UAT rather than inventing acceptance. Update tests and `CHANGELOG.md` with material changes, resolve blocking findings and report passed/failed/skipped/unrun separately. Never run destructive tests against real data or submit tax forms as a test.

### Independent numerical fixture

Use fictional 2026 records: ten fully paid invoices of €4,800; two unpaid invoices of €3,000; €8,000 of fully allowable business expenses; €2,000 of business expenses marked non-deductible; and €2,000 of wholly private expenses. Include an explicitly assumed additional deduction of €1,000, standard single rates, a €24,000 prior-year NI basis, the post-1961 NI cohort, 52 weeks, and zero payments already made.

| Expected result | Amount |
| --- | ---: |
| Income received | €48,000.00 |
| Outstanding invoices | €6,000.00 |
| Full expense outlay | €12,000.00 |
| Business costs in P&L | €10,000.00 |
| Operating profit | €38,000.00 |
| Allowable business costs | €8,000.00 |
| Tax add-backs | €2,000.00 |
| Taxable income | €39,000.00 |
| Income tax under the stated single-rate model | €6,350.00 |
| Weekly NI under the stated rounding assumption | €69.23 |
| Annual NI under the stated model | €3,599.96 |
| Profit after estimated tax and NI | €28,050.04 |

These are acceptance-test values for the specified model, not a personal tax assessment. The engine must reproduce them without encoding the fixture totals as business logic.

### Balance-sheet fixture linked to the original sample

Use the original invoices/expenses, with all income earned in the selected year and the two unpaid invoices recognized as €6,000 receivables. Add opening bank/capital of €10,000, a €5,000 loan received, €2,000 additional owner contribution, €3,000 additional drawings, and €4,000 equipment purchased through the business bank. The €2,000 private expense already in the sample is also paid from that bank and treated as drawings. No depreciation, VAT or personal tax/NI payment is posted in this fixture.

| Expected balance-sheet/accounting result | Amount |
| --- | ---: |
| Closing bank | €46,000.00 |
| Receivables | €6,000.00 |
| Equipment | €4,000.00 |
| Total assets | €56,000.00 |
| Loan liability | €5,000.00 |
| Accounting profit | €44,000.00 |
| Total owner drawings, including private expense | €5,000.00 |
| Closing owner's equity | €51,000.00 |
| Liabilities plus equity | €56,000.00 |
| Balancing difference | €0.00 |

Cash-planning profit remains €38,000; the €6,000 unpaid earned revenue explains the accounting-profit difference. The original tax fixture remains an illustrative cash-based model; the official form path needs its separately reviewed tax-basis bridge.

### Required checks

| Area | Cases / expected behavior |
| --- | --- |
| Tax arithmetic | Zero income; loss; every band boundary and one cent either side; all supported computations; deduction larger than profit |
| NI arithmetic | Different previous-year and current-year profits; both birth cohorts; minimum/cap boundaries; changed week count; unsupported eligibility never becomes zero |
| Record effects | Edits and reversals update cash, accounting, tax and forms without duplicate posting; unpaid invoices excluded from cash but recognized in receivables/accounting profit when earned |
| Balance sheet | Opening balances; contributions/drawings; loan principal versus interest; equipment versus operating cost; as-of/comparison dates; zero balancing difference; stale snapshot handling |
| Form population | Exact pinned template; canonical/widget values and rendered output; unknown fields remain blank; override preservation; stale drafts; omitted signatures; real references preserved |
| Applicability / years | TA22 versus ordinary return; VAT 11+12 overlap; employer conditional forms; 2025 income/assessment 2026 versus 2026 income; unavailable template cannot appear supported |
| Profile | Separate ID/TIN/VAT/NI; leading zeros; foreign national who is Malta resident; dual/uncertain residency; conditional spouse/employee fields; saved details populate matching fields only |
| Form rounding | 2025-basis income €11,155.65 → €11,155; deduction €60.45 → €61; tax €100.50 → €100 and €100.51 → €101; apply only where that version instructs |
| Dates / timezones | Cross-year invoice recognition/payment; month filters; overdue dates; UTC timestamps; browser-local display; DST; date-only values never shift year/day |
| Scenarios | Inputs change displayed estimates immediately; baseline records unchanged; reset restores baseline |
| Validation | Missing client/date; duplicate invoice number; invalid money; percentages outside 0–100%; unsupported tax year/profile; corrupt saved data |
| Persistence | Save and reload every record type; profile persists; storage failure visible; demo reset requires confirmation |
| Navigation and layout | Every requested route; back/forward navigation; desktop and mobile; keyboard dialogs, focus, labels and readable chart alternatives |
| Material UI integration | Shared theme/providers on all eight routes; MUI Drawer/Dialog focus and validation; readable responsive tables; direct reload/navigation retains CSS without general hydration warnings; optional color-scheme initialization; compatible locked dependencies and production build |
| Export | CSV records and JSON calculation snapshot match on-screen totals, year, rule versions and scenario status; spreadsheet formula-like text is escaped |
| Default Compose backend | User A cannot list/read/edit/delete/export user B's data; forged owner/schema input rejected; pooled requests do not leak schema state; failed transaction rolls back |
| Docker deployment | Successful image/build/config validation; one-file clean startup; loopback/private interface and owner login; DB/migration/app readiness; persistence/recreation and backup restore; no secrets in images/browser assets |

Run browser interaction tests when the environment supports them. Otherwise report the unverified UI flows explicitly. Do not describe database isolation as tested when only the browser adapter was exercised.

## 13. Definition of done and handover

- All eight pages work with editable fictional data, including Profile, Balance Sheet and Tax Forms.
- All application UI uses Material UI and the shared theme; MUI/Emotion runtime, responsive, accessibility and hydration checks pass. Free Core/Community components are the default.
- The balance sheet balances exactly and reconciles to the accounting P&L; tax-basis and cash differences are explicit.
- Downloaded official templates, their manifest and versioned mappings are integrated; supported forms are automatically populated, previewable and exportable with missing data flagged.
- UTC and browser-timezone behavior follows the time contract and passes boundary tests.
- Tax, NI and P&L remain distinct; prior-year NI input is independent of the current income year.
- The app exposes sources, rule versions, assumptions and unsupported circumstances beside the relevant results.
- The Compose stack uses actual PostgreSQL with separate user schemas, an authenticated API, migrations and tested isolation; optional demo mode is labeled.
- The main interactions and numerical fixture pass, with a concise record of any checks that could not run.
- All eleven test categories are created/maintained, applicable gates pass, real UAT evidence is recorded and blocking Code Reviewer findings are resolved.
- The source is a Git repository with focused history, a maintained `CHANGELOG.md` and reproducible handoff instructions.
- The deployment is private and owner-only. Never change the audience merely to make deployment succeed.
- Handover includes the working local/private address, source, one-file Docker/Compose commands, setup/upgrade/backup/restore steps, actual test evidence and remaining rule-validation items.

Suggested repository deliverables: application source; versioned rule data; calculation/posting/form tests; interaction tests; migrations and provisioning instructions; official templates and `forms_manifest.json`; per-form mappings; `README.md`; `docs/architecture.md`; `docs/assumptions.md`; and a short validation report.

The application must describe itself as a planning prototype until its legal assumptions, persistence and authorization have been validated. A working private Docker prototype with fictional records is the first milestone; an accountant-reviewed production tax service is later work.


## 14. Project skills and automatic coordination

The project includes ten role skills plus one shared Material UI capability in `.agents/skills/` (eleven skill folders total). The root `AGENTS.md` makes Project Admin the entry point for project requests; it selects the smallest sufficient set of specialists, reads their skills and coordinates the change. Admin also loads `ledger-material-ui` for Frontend, UX/UI and any UI integration/review. Users request the outcome without selecting roles manually.

| Role | Project skill | Main responsibility |
| --- | --- | --- |
| Project Admin | `ledger-project-admin` | Scope, specialist selection, task dependencies, integration and completion evidence |
| DevOps | `ledger-devops` | CI/CD, builds, authorized private release, rollback and observability |
| Infrastructure | `ledger-infrastructure` | Hosting, connectivity, environments, secrets, recovery and cost impact |
| Frontend | `ledger-frontend` | React/TypeScript and Material UI pages, state, accessible forms and browser-time display |
| Backend | `ledger-backend` | API/domain services, calculations, ledger posting, authorization and form population |
| Fullstack | `ledger-fullstack` | Shared contracts, UI/API/data integration and cross-layer failures |
| QA | `ledger-qa` | Proportional acceptance/regression checks and honest evidence |
| DB Engineer | `ledger-db-engineer` | PostgreSQL schemas, tenant isolation, migrations, constraints and performance |
| UX/UI Designer | `ledger-ux-ui` | User flows, hierarchy, visual consistency, responsive design and accessibility |
| Code Reviewer | `ledger-code-reviewer` | Requirements, defects, security, maintainability and code/test quality before completion |
| Shared capability | `ledger-material-ui` | Official MUI styling, theming and SSR guidance; used by UI-related roles automatically |

### Diagram 8 — Project Admin routing and review

```mermaid
flowchart TB
    REQUEST["User change request"] --> ADMIN["Project Admin: scope and impact"]
    ADMIN --> SELECT{"Which surfaces change?"}
    SELECT --> PRODUCT["Product roles and required MUI guidance"]
    SELECT --> DATA["DB Engineer"]
    SELECT --> OPERATIONS["Infrastructure and DevOps"]
    PRODUCT --> INTEGRATE["Admin reconciles contracts and results"]
    DATA --> INTEGRATE
    OPERATIONS --> INTEGRATE
    INTEGRATE --> REVIEW["Code review for source changes"]
    REVIEW -->|Fix needed| ADMIN
    REVIEW --> QA["Affected test suites and QA"]
    QA -->|Fix needed| ADMIN
    QA -->|Verified| DELIVER["Complete the authorized request"]
```

Admin can run independent work in parallel when supported, with explicit file ownership and dependencies. Otherwise it uses sequential role passes in the same session. It must not claim independent agents or tools ran when they did not. Source-specific Claude tool names are translated to available Codex capabilities.

For material changes, record scope, role ownership, contracts, acceptance criteria and actual results in a short `docs/changes/` brief. Trivial/read-only work should not create a bureaucracy or trigger all specialists. QA does not require tests that merely mirror implementation, and it cannot certify Maltese tax law.

Admin selects Code Reviewer for material code/test/schema/security/build/infrastructure changes and explicit code-review requests. Review the actual diff and evidence, resolve blocking findings and verify affected checks. QA maintains all eleven required categories with the implementation owners; human UAT remains separate. Maintain `CHANGELOG.md` and focused Git commits with material changes. Planning-only requests do not create an application build or fictional test results.

Online sources are pinned in `skills_sources.lock.json`: eight specialist foundations from Jeffallan/claude-skills, UX/UI guidance from anthropics/skills, coordination guidance from wshobson/agents, and official styling/theming/Next.js integration guides from mui/material-ui. Original guides, references and licenses are retained; imported MUI instruction filenames are renamed as reference material to avoid nested instructions/duplicate skills. `docs/SKILLS.md` gives exact links, usage, limitations and routing examples.

Validation results for the eleven skill folders, advisory routing cases and actual plan-only Admin scenarios are recorded in `docs/PACKAGE_VALIDATION.md` and `evals/`. All existing official PDF assets retain their original hashes. Adding these skills does not build the application; a later implementation request activates the relevant plan milestones. Public access, new spending, destructive migrations, signatures, filings and payments still require applicable user authorization.

## 15. Git project and changelog

Keep the source in Git with focused commits, preserved history and a maintained `CHANGELOG.md`. Inspect status/diffs before editing, retain unrelated user work, update affected tests and record meaningful changes. Do not rewrite shared history or force-push as routine cleanup. A source commit/push is independent of an application deployment or public release.

The maintained project source is already a Git repository. The downloadable handoff includes a verified `ledger-malta-history.bundle` and `scripts/restore-git.sh`, allowing a fresh extracted folder to recover `main` and history without overwriting working files or carrying host-specific configuration/credentials. Existing repositories integrate the package while keeping their own history. Follow `docs/GIT.md`; configure the user's private remote when continuing development.

## 16. SDLC stages and test mapping

Project Admin manages the full software development lifecycle using the stages below. Testing begins during planning and requirements, continues through development and validates the assembled release before deployment. Keep all eleven suites from section 12; their design, creation, execution and maintenance span the lifecycle. `docs/SDLC.md` gives role ownership and exit evidence.

| SDLC stage | Deliverables / exit criteria | Test work |
| --- | --- | --- |
| 1. Planning | Scope, risks, milestones, owners and acceptance approach | Suite inventory, test environments and fictional-data strategy |
| 2. Requirements and analysis | Observable behavior, supported cases, assumptions and contracts | UAT criteria, system/E2E journeys, security threats, usability tasks, performance budgets and compatibility matrix |
| 3. Design | MUI flows/theme, architecture, API/data/isolation and runtime design | Testable boundaries, independent numerical fixtures, integration/security/date cases and compatibility plan |
| 4. Implementation | Code, updated tests/docs, focused Git commits/changelog and resolved blocking Code Reviewer findings | Unit/integration tests and regression cases maintained with features/fixes; affected checks run |
| 5. Testing and validation | Assembled behavior verified; real UAT recorded; defects fixed or unresolved limits stated | Applicable Unit, Integration, System, UAT, E2E, Regression, Smoke & Sanity, Performance, Security, Usability and Compatibility results |
| 6. Private deployment | Authorized owner-only release, private URL, correct audience and applicable recovery readiness | Build/release checks, safe smoke and access checks; failures return to the responsible role |
| 7. Maintenance | Changes triaged, rules/templates/dependencies reviewed, tests and changelog/history maintained | Defect regressions and affected security/performance/compatibility checks; new requirements re-enter the lifecycle |

### Diagram 9 — SDLC delivery and feedback

```mermaid
flowchart TB
    PLAN["Planning"] --> REQUIRE["Requirements and analysis"]
    REQUIRE --> DESIGN["Design"]
    DESIGN --> BUILD["Implementation and code review"]
    BUILD --> TEST{"Testing evidence complete?"}
    TEST -->|Fix needed| BUILD
    TEST -->|Verified| DEPLOY["Authorized private deployment"]
    DEPLOY --> CHECK{"Smoke and access pass?"}
    CHECK -->|Fix needed| BUILD
    CHECK -->|Verified| MAINTAIN["Maintenance"]
    MAINTAIN --> REQUIRE
```

For material changes, the change brief identifies the current stage, selected roles, affected suites and exit criteria. A small fix can use a short scoped cycle; a planning-only request stays within its authorized scope. Human UAT, qualified Malta tax-rule validation and deployment/public-access authorization are distinct evidence; no workflow or skill can invent them. The default PostgreSQL Compose mode and any optional browser demo must each state which configuration was validated.

## 17. Docker and one Compose file

Docker and Docker Compose are the only deployment path. Deliver one root `compose.yaml` for the complete stack. After documented one-time local configuration and owner/secret setup, the normal startup command is:

```bash
docker compose up --build -d
```

Use Next.js/React/TypeScript and Material UI with a production Node.js runtime. Serve the UI and authenticated API from one app image; connect to PostgreSQL over the private Compose network. The expected local address is `http://localhost:3000`, bound to loopback by default. No managed hosting, database or third-party login account is required. The detailed implementation and acceptance contract is `docs/DOCKER_DEPLOYMENT.md`.

| Service / resource | Required behavior |
| --- | --- |
| `app` | Production MUI UI, Node API, tax/NI/ledger/report services and PDF drafts; non-root runtime, readiness checks, owner authentication |
| `db` | Actual PostgreSQL storage with separate user schemas; private network only, no host DB port |
| `migrate` | One-shot migrations and idempotent initial owner/role/schema setup; wait for healthy DB and block app startup on failure |
| Persistent volumes | Database records and mutable uploaded/draft files survive restart, recreation and ordinary down/up; original form assets remain immutable |
| Backup/test profiles | Defined in the same file; protected consistent backups and tested recovery; isolated fictional-data test environments |
| Configuration | Protected local secrets, placeholder templates, stable session secrets and a documented initial setup; UTC services/database, browser-local timestamp presentation |

### Diagram 10 — private container stack and startup gate

```mermaid
flowchart TB
    BROWSER["Local or private browser"] --> APP["app: Material UI and Node API"]
    MIGRATE["migrate: schemas and owner"] --> DB["db: PostgreSQL"]
    MIGRATE -. "Success gates startup" .-> APP
    APP --> DB
    DB --> PGDATA["Persistent database volume"]
    APP --> DOCS["Persistent document volume"]
```

Use DB healthchecks with `service_healthy` and app dependency on successful migration via `service_completed_successfully`. Implement runtime retry/reconnection as well. Keep privileged migration credentials separate from the least-privilege app login. Never ship default credentials, expose secrets in images/logs or silently switch to browser storage on failure. Ordinary shutdown must retain volumes; destructive reset is an explicit separate action.

Deliver a multi-stage Dockerfile, `.dockerignore`, configuration templates, local setup/owner-bootstrap steps, migration commands, healthchecks, backup/restore and upgrade/rollback instructions. Match PostgreSQL volume paths to the tested image version; pin compatible supported dependencies/images. A remote private deployment may use a tunnel/VPN or an optional private HTTPS gateway profile in this same file. Public exposure still requires explicit approval.

Deployment acceptance must prove one-file clean build/startup after setup; all eight routes and PDF drafts using actual PostgreSQL; owner authentication and user isolation; migration/DB failure handling; persistent records/files through recreation; backup restoration; approved private interfaces; and applicable UI/SDLC test gates. These are future implementation requirements: this planning update does not build images, start containers or claim an app deployment.
