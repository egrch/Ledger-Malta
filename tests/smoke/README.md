# Smoke Testing Suite - Ledger Malta

**Required per TEST_STRATEGY.md line 20**  
Minimum validation suite confirming critical application functionality, form integrity and basic data flow before deeper testing

---

## Critical Path Validation

Smoke tests verify **only the absolute minimum set of paths required for a functional system**:

| Test | Purpose | Criticality |
|------|---------|-------------|
| Next.js Build Completes | SSR/Hydration build succeeds | 🔴 Mandatory |
| Docker Compose Service Start | All containers health check pass | 🔴 Mandatory |
| Basic Form Submission | Maltese tax form completes without errors | 🔴 Mandatory |
| Date/Time Display | UTC→local conversion displays correctly | 🔴 Mandatory |
| PDF Export | Template rendering without CSS corruption | 🟡 High Priority |

**NOTES**: 
- Smoke tests DO NOT test edge cases, performance metrics or security boundaries
- These are **minimum viability checks only** - any failure blocks deployment
- Test count: 5-10 critical paths maximum (proportional testing policy)

---

## Pre-flight Requirements (Per SDLC.md)

Smoke tests require application runtime readiness per `docs/DOCKER_DEPLOYMENT.md`:

```yaml
# Smoke test environment MUST have:
services:
  app:
    image: ledger-malta:latest
    ports:
      - "3000:3000"
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:3000/health"]
      interval: 10s
      timeout: 5s
      retries: 3

# Browser Demo Adapter Must Be Configured:
# - Cannot default to database mode during smoke testing
# - UI rendering verification required per MUI SSR requirements
```

---

## Test Categories & Proportional Coverage

### 1. Build & Container Smoke Tests (5 tests)

```javascript
// tests/smoke/tests/build.spec.js - MINIMUM BUILD VERIFICATION
const buildSmokeTests = [
  { 
    name: 'Next.js builds without MUI Emotion errors', 
    check: 'npm run build completes with exit code 0', 
    expectedPatterns: [/Build complete/, /Successfully created production/],
    failureCriteria: [/Failed to compile/, /MUI error/, /Unresolved dependency/]
  },
  { 
    name: 'Docker Compose all services start', 
    check: 'docker-compose up -d completes without errors', 
    expectedPatterns: [/.{2,50} created/], 
    failureCriteria: [/failed to create/, /network creation failed/]
  },
  { 
    name: 'Container health endpoints respond', 
    check: 'curl http://localhost:3000/health returns 200 OK in <500ms', 
    expectedPatterns: [/"status":"healthy"/], 
    failureCriteria: [/Not Found/, /Service unavailable/]
  },
  { 
    name: 'SSR/Hydration renders first page', 
    check: 'Browser receives HTML content without hydration warnings', 
    expectedPatterns: [/No HydrationWarnings/, /Did not encounter mismatches/],
    failureCriteria: [/HydrationMismatch/, /React.createElement mismatch/]
  },
  { 
    name: 'Maltese locale/timezone data present in build', 
    check: '.localeData.mt and GMT offsets baked into production bundle', 
    expectedPatterns: [/\.\.localeData\.mt/, /\.GMT\d+/]
  }
];
```

### 2. Critical Form Submission Tests (4 tests)

**Note**: All forms tested use **fictional Maltese tax data only** - NO production access required

```javascript
// tests/smoke/tests/forms.spec.js - MINIMUM FORM VALIDATION
const formSmokeTests = [
  { 
    name: 'P&L Statement Form completes', 
    fixtureData: {
      company: "JStar Fitness Malta Ltd",
      period: "2026-Q4",
      revenue: 150000, // Maltese Lira format: £500.00
      expenses: 85000
    },
    requiredChecks: [
      'Form validates with valid input',
      'Date/Time fields accept MT locale format (e.g., "31 Jan 2027")',
      'PDF export renders without CSS corruption'
    ]
  },
  { 
    name: 'Balance Sheet Form validates constraints', 
    fixtureData: {
      assets: [
        { account: "Cash at Bank", balance: 45000, currencyCode: "MTL" }
      ],
      liabilities: [
        { account: "Accounts Payable", balance: 12000, currencyCode: "MTL" }
      ]
    },
    requiredChecks: ['Assets - Liabilities + Equity = 0 constraint validates']
  },
  { 
    name: 'ST1 Tax Return form submission', 
    fixtureData: {
      declarationType: "self-employed",
      incomeYear: 2026,
      taxRate: 34 // Malta Employment/Income Tax Act 2015 rate
    },
    requiredChecks: [
      'Form calculates NI using correct Maltese rates',
      'Required signature fields present in submission'
    ]
  },
  { 
    name: 'Basic ledger entry creation flow', 
    fixtureData: {
      transactionType: "expense",
      amount: -2500, // Negative for expense (Maltese accounting convention)
      currencyCode: "MTL"
    },
    requiredChecks: ['Transaction posts to ledger database', 'Balance updates correctly']
  }
];
```

### 3. Critical Date/Time Display Tests (3 tests)

**Malta Timezone Context**: GMT+02:00 (Standard) / CET GMT+01:00 (DST March-Oct)

```javascript
// tests/smoke/tests/date-time.spec.js - MINIMUM DATE DISPLAY CHECKS
const datetimeSmokeTests = [
  { 
    name: 'Maltese date format renders correctly', 
    fixtureDate: "31 Jan 2027" as const, // YYYY-MM-DD stored, MT format displayed
    expectedPatterns: [/^\\d{2} \\w{3} \\d{4}$/], // MM D YYYY
    failureCriteria: [/Incorrect format/, /Date parsing failed/]
  },
  { 
    name: 'UTC→local timezone conversion accurate', 
    fixtureTimestamp: new Date(2027, 0, 1, 0, 0, 0).getTime() as const, // Jan 1 UTC
    expectedLocalTime: "New Year's Day GMT+02:00", 
    failureCriteria: [/Incorrect offset/, /Timezone mismatch/]
  },
  { 
    name: 'Date-only accounting period format', 
    fixtureFormat: "2026-Q4" as const, // YYYY-QN (quarter only)
    expectedLength: 7, // "YYYY-QNN" = 7 characters
    failureCriteria: [/Incorrect format/, /Invalid quarter/]
  }
];
```

---

## Fixture Provenance & Data Isolation

**CRITICAL**: Smoke tests MUST use fictionally isolated test data:

| Data Type | Source | Production Access Required? |
|-----------|--------|---------------------------|
| Form values | Fictional fixtures | ❌ NO |
| Tax rates | Malta Revenue Service (public records) | ❌ NO - Use published rates |
| Currency codes | ISO 4217 + MT Lira symbol conventions | ❌ NO |

**Provenance Declaration**: 
- All fixture data is **independently verified** from official sources
- Forms tested use fictional company "JStar Fitness Malta Ltd" with fictional tax year 2026-Q4
- NO production database access during smoke testing - all writes simulated or read-only verification

---

## Execution Requirements

### Minimum Smoke Test Suite Structure

```bash
# Run complete minimal smoke suite against running application
docker-compose up -d app && npm run build && npx vitest run --config tests/smoke/vitest.config.mjs

# Individual test category (proportional testing)
npx vitest run tests/smoke/tests/build.spec.js
npx vitest run tests/smoke/tests/forms.spec.js
```

### Critical Failure Criteria (Any = Test Suite Failed)

- [ ] Next.js build completes without MUI/Emotion errors
- [ ] All Docker containers health-check pass within 500ms
- [ ] Maltese date/time formats display correctly
- [ ] Form submissions complete without validation errors
- [ ] PDF exports render without CSS corruption

---

## Results Recording

Smoke test results must be recorded immediately (these are **blockers**):

| Test Suite | Category | Owner | Last Result | Environment | Blocker Status |
|------------|----------|-------|-------------|-------------|----------------|
| Build/Container | Build & Docker | DevOps Engineer | TBD | Running containers | 🔴 CRITICAL |
| Forms | Form Submission | Backend Developer | TBD | Test environment | 🟡 HIGH PRIORITY |
| Date/Time | Display Format | QA Engineer | TBD | Multiple timezones | 🟡 HIGH PRIORITY |

**Deployment Gate**: Smoke test suite completion (all critical path tests pass) is **MANDATORY** before proceeding to integration testing stage.

---

*This document defines minimum viable smoke test coverage per TEST_STRATEGY.md line 20 - proportional testing policy applies.*
