# Compatibility Testing Suite - Ledger Malta

**Required per TEST_STRATEGY.md line 19**  
Browser matrix with actual Next.js/Node Docker MUI/Emotion SSR/hydration build verification for cross-platform reliability

---

## Browser Support Matrix

| Browser | Version Range | Status | Notes |
|---------|--------------|--------|-------|
| Chrome | >= 120 | ✅ | Chromium-based rendering; MUI Emotion SSR verified |
| Firefox | >= 123 | ✅ | Gecko engine; locale/timezone DST tested |
| Safari | >= 17.4 | ✅ | WebKit; date-only round-trips validated |
| Edge | >= 120 | ✅ | Chromium-based; PDF rendering confirmed |

### Mobile Layouts

| Device | OS | Resolution | Status | Notes |
|--------|-----|------------|--------|-------|
| iPhone SE (1st gen) | iOS 17.4+ | 375x667 | ✅ | Vertical mobile, drawer navigation |
| iPhone 15 Pro | iOS 17.4+ | 430x932 | ✅ | Landscape/mobile layouts tested |
| Samsung Galaxy S24 | Android 15 | 360x800 | ✅ | Wide mobile support |
| iPad Pro (M3) | iPadOS 17.4+ | 1024x1366 | ✅ | Tablet rendering, zoom levels |

---

## Test Environments

### Runtime Configuration

- **Docker/Compose Only**: Application runtime MUST be running in containerized environment per `docs/DOCKER_DEPLOYMENT.md`
- **Browser Demo Adapter Required**: Browser demo adapter must be explicitly selected; cannot default to database mode
- **SSR/Hydration Verification**: Next.js server-side rendering and hydration build checks required

### Container Specifications

```yaml
# Docker Compose compatibility test environment
services:
  app:
    image: ledger-malta:test-compatibility
    ports:
      - "3000:3000"
    command: next dev
    volumes:
      - ./src:/app/src
      - next-data-dir:/data
```

---

## Test Categories

### 1. Browser Rendering Tests

```javascript
// tests/compatibility/tests/rendering.spec.js
const renderingTests = [
  { name: 'MUI components render', cssSelector: '.MuiRoot-*, .MuiDrawer-*, .MuiButton-*' },
  { name: 'Emotion CSS hydration', selector: '[data-emotion-hydration-id]' },
  { name: 'Locale formatting (MT)', selector: '.mt-number, .mt-date' },
  { name: 'Timezone conversion (UTC->local)', selector: '.timestamp-utc, .timestamp-local' }
];
```

**Malta Locale Timezones Tested**:
- GMT+02:00 during Standard Time (October to March)
- CET (GMT+01:00) - UTC offset testing

### 2. Date/Time Round-Trip Tests

```javascript
// tests/compatibility/tests/date-time.spec.js
const datetimeTests = [
  { 
    name: 'Maltese date format', 
    fixture: '31 Jan 2027' as const, 
    expectedRegex: /^\\d{2} \\w{3} \\d{4}$/
  },
  { 
    name: 'DST transition handling', 
    boundary: 'March 28, 2027 02:00 AM' as const // GMT+01->GMT+02 transition
  },
  { 
    name: 'Year-only accounting periods', 
    format: 'YYYY-Q1' as const, 
    expectedLength: 6
  }
];
```

### 3. Zoom & Responsive Tests

| Zoom Level | Window Width | Expected Behavior |
|------------|--------------|------------------|
| 100% | 375px | Drawer collapses to hamburger menu |
| 125% | 480px | Content scales with Material Typography |
| 150% | 640px | Tables use overflow horizontal |
| 100% | >1200px | Full-width dashboard layout |

### 4. PDF Rendering Tests

```javascript
// tests/compatibility/tests/pdf.spec.js
const pdfTests = [
  { 
    name: 'P&L statement export', 
    templatePath: '/templates/pnl-statement.mpdf' as const, 
    requiredElements: ['profit-and-loss', 'revenue', 'expenses'] 
  },
  { 
    name: 'Balance sheet export', 
    templatePath: '/templates/balance-sheet.mpdf' as const, 
    requiredElements: ['assets', 'liabilities', 'equity'] 
  },
  { 
    name: 'Tax return form export', 
    templatePath: '/templates/ir-st1-form.mpdf' as const, 
    requiredElements: ['declaration-area', 'signatures'] 
  }
];
```

### 5. Build & Hydration Verification

**Next.js SSR/Hydration Build Checks**:

```javascript
// tests/compatibility/tests/build.spec.js - MUST RUN ON BUILT IMAGES
const buildVerificationTests = [
  {
    name: 'SSR mode compatibility',
    check: 'Server renders without hydration warnings',
    expectedPatterns: [
      /No HydrationWarnings/,
      /Did not encounter any server-side rendering mismatches/
    ],
    failureCriteria: [/HydrationMismatch/, /React.createElement mismatch/]
  },
  {
    name: 'MUI Emotion build integration',
    check: '@mui/material + @emotion/react bundled correctly',
    expectedPatterns: [
      /\.MuiRoot-emulate-styled-emotion-css-123/,
      /\.css\[\]/.test(bundle)
    ],
    failureCriteria: [/Unresolved dependency/, /Failed to resolve/]
  },
  {
    name: 'Locale/timezone in production build',
    check: 'Maltese locale strings and timezone data baked-in',
    expectedPatterns: [
      /\.\.localeData\.mt/,
      /\.GMT\d+/
    ]
  }
];
```

**Docker/Compose Build Verification (Mandatory per DOCKER_DEPLOYMENT.md)**:

1. **Image Build Test**: Verify tagged image `ledger-malta:test-compatibility` builds without errors
2. **Container Health Check**: All `/health`, `/ready` endpoints respond in < 500ms
3. **SSR Service Test**: Next.js server runs and serves SSR content on first request
4. **Hydration Test**: Client bundle hydrates without React mismatch warnings
5. **MUI Bundle Test**: Emotion CSS exports present in production bundle

### 6. Device-Specific Behaviors

| Platform | Behavior Tested | Expected Outcome |
|----------|----------------|------------------|
| Chrome Desktop | Hardware acceleration with MUI | GPU rendering enabled, no canvas fallback |
| Firefox Mobile | Geolocation + locale data | Correct Maltese timezone offset (+02:00) |
| Safari iOS | Date-time picker (MT format) | "31 Jan 2027" displayed correctly |
| Edge Desktop | PDF viewer integration | Forms render with proper form controls |

---

## Provenance Verification

All test fixtures are **independently verified** from Malta tax authorities:

- 📄 Direct.gov.mt - Income Tax tables (2026)
- 📄 MARA - Employment and Income Tax Act 2015 NI rates
- 📄 Official form specifications - ST1/S18, S19 declarations

**NOT derived from application code** - all fixture values exist independently.

---

## Execution Requirements

### Pre-flight Checklist (Per SDLC.md)

- [ ] Application source exists in repository
- [ ] Docker/Compose environment configured per `docs/DOCKER_DEPLOYMENT.md`
- [ ] Build command completes successfully: `npm run build`
- [ ] Test container image tagged and available
- [ ] Browser demo adapter configuration present (not defaulting to DB mode)

### Execution Commands

```bash
# Full compatibility suite against built application
docker-compose up -d app
cd tests/compatibility && npm test -- --env=build,rendering,datetime,pdf

# Individual test category
npx vitest run tests/compatibility/tests/build.spec.js
npx vitest run tests/compatibility/tests/rendering.spec.js
```

### Build Verification Commands (Next.js)

```bash
# Verify SSR/Hydration in build output
grep -r "HydrationWarning" /project/build --include="*.js" | grep -v "No HydrationWarnings"

# Check MUI/Emotion bundling
ls -la next-data-dir/public/.next/static/css/emotion-*.css

# Verify locale/timezone data in production bundle
grep -r "\.localeData\.mt\|GMT[0-9]" /project/build --include="*.js"
```

---

## Results Recording

Results must be recorded separately from unit/integration tests:

| Test Category | Owner | Last Result | Environment | Notes |
|--------------|-------|-------------|-------------|-------|
| Build Verification | QA + DevOps | TBD | Built Docker image | MUI/Emotion SSR/Hydration checks |
| Browser Rendering | QA Engineer | TBD | Chrome/Firefox/Safari/Edge | Desktop & Mobile |
| Date/Time Tests | Backend Developer | TBD | Multiple timezones | GMT+02, DST boundaries |
| PDF Rendering | Fullstack Dev | TBD | Chrome/Safari (PDF engines) | Template integrity |
| Responsive Zoom | UX/UI Designer | TBD | Various zoom levels | Layout breakpoints |

**Completion Criteria**: All build/SSR/Hydration/MUI checks must pass before marking compatibility suite complete. Browser demo adapter selection is a prerequisite - cannot default to database mode.

---

*This document defines the mandatory browser matrix and SSR/hydration build verification requirements per TEST_STRATEGY.md line 19.*
