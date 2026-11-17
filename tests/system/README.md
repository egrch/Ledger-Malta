# System Testing Suite (ledger-malta)

## Purpose
Test the assembled application in its intended runtime/configuration: data lifecycle, reports, form drafts, export, error/recovery and persistence across modules. Explicitly identifies demo versus live environment and tested configuration.

## Owner
Fullstack Developer

## Evidence Requirement
Must run against the assembled app in production-like or documented demo configuration. Test evidence must clearly identify the environment being tested.

## Example Assertions (PLACEHOLDERS)
```javascript
// Full workflow test - requires running application
await startApp({ mode: 'demo' }); // Explicitly document which config is used
const userId = await createDemoUser();
await submitExpenseRecord(userId, { amount: 100, date: '2026-03-15', category: 'client' });
const recalculationEvent = await checkRecalculationStatus(userId);
expect(recalculationEvent.status).toBe('complete'); // Requires running service

// Form draft persistence test
const draftId = await saveDraftForm({ userId, formType: 'tax-preparation' });
await verifyDraftLoad(draftId); // Must retrieve with exact original state

// Error recovery test (database corruption simulation)
await triggerCorruptionSimulation();
await restoreFromBackup({ timestamp: '2026-11-01T00:00Z', tenantId });
const dataIntegrity = await verifyDatabaseConsistency();
expect(dataIntegrity).toBe(true); // Requires actual persistence verification
```

## Fixture Provenance
Test scenarios must use documented fictional data for the entire workflow. Any real user data is prohibited in system tests.

## Proportional Testing Policy
System testing covers multiple components and end-to-end workflows. Proportional testing means covering each major flow affected by a change (not all possible combinations). Critical flows (tax calculation, form submission) require full coverage; minor UI fixes may require reduced coverage with documented risk assessment.

## Deployment Gate Requirement
Requires running application in Docker Compose containerized runtime. System tests cannot pass when only static files exist or without containerized services.

## Test Command
```bash
npm run test:system -- tests/system/*  # Requires running app via Docker
```
