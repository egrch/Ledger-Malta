# End-to-End (E2E) Testing Suite (ledger-malta)

## Purpose
Full application workflow validation via Docker Compose: Tax Calculator → Form submission → Ledger posting → Reconciliation. Tests complete business journeys through the integrated system, not isolated components.

## Owner
QA Engineer + Backend Developer

## Evidence Requirement
Each E2E scenario must demonstrate end-to-end flow through at least 3 layers (UI/API/DB), with Docker Compose deployment verification in the test infrastructure:
- UI interaction verified via browser automation or containerized testing
- API contract validated (ledger-malta/contract validation)
- Database isolation verified (per-user data boundaries)
- Ledger balancing confirmed (debits = credits)

## E2E Execution Requirements
**Mandatory Infrastructure:** Tests must run in Docker Compose environment with:
1. PostgreSQL instance running as defined in docker-compose.yml
2. Application deployed via ledger-malta/DOCKER_DEPLOYMENT.md path
3. Container access for API and database validation
4. Browser or headless automation for UI verification

### Example E2E Scenario (Template Only - requires Docker deployment)
```javascript
// E2E SCENARIO - Tax Calculation Form Flow
// Requires: docker-compose up, container access, form submission verification
const e2eTaxFlowTest = async () => {
  
  // Step 1: Application deployment verification
  expect(await isContainerRunning('ledger-malta-api')).toBe(true);
  expect(await checkDatabaseConnection()).toBe(true);
  
  // Step 2: UI interaction through Tax Calculator form
  await verifyFormAccessibility('tax-calculator', 'S18/ST1');
  await submitForm({ income: 40000, period: '2026-12' });
  
  // Step 3: API response validation via container access
  const response = await api.get('/calculation', { params: { income: 40000 } });
  expect(response.status).toBe(200);
  
  // Step 4: Database isolation verification (per-user data)
  const records = await db.query(`SELECT COUNT(*) FROM tax_records WHERE user_id = ?`, [1]);
  expect(records.length).toBeGreaterThan(0);
  
  // Step 5: Ledger balancing in container context
  const ledgerCheck = await verifyLedgerBalancing();
  expect(balanced).toBe(true); // Debits must equal credits
  
  // Step 6: Timestamp validation (UTC stored, browser-local display)
  const timestamp = await db.query('SELECT created_at FROM tax_records LIMIT 1');
  expect(timestamp.timezone).toBe('UTC');
  
  return { passed: true };
};

// IMPORTANT: All expected values must be independently verified against Malta tax rules
// NOT copied from implementation - E2E fixtures require external validation
```

## Test Command
```bash
# Requires Docker Compose infrastructure
docker-compose up -d
npm run test:e2e -- <scenario-id> # or npm run test:e2e
# Full suite: npm run e2e
```

## Proportional Testing Policy
E2E coverage must match complete workflow changes:
- Form structure changes: All form flows affected by alteration
- API endpoint modifications: End-to-end flow through all integration points
- Ledger operation changes: Complete posting and reconciliation cycle validated

## Notes on E2E Requirements
This category requires actual container deployment because:
1. Multi-layer validation cannot be done in isolation (UI → API → DB)
2. Docker Compose topology must be verified (ledger-malta/DOCKER_DEPLOYMENT.md path)
3. Cross-service communication (containers, APIs, database) validated
4. Complete business journey through application flow

All E2E scenarios must include container environment setup steps in test infrastructure configuration.
