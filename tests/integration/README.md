# Integration Testing Suite (ledger-malta)

## Purpose
Test services with repository/adapters, migrations and tenant resolver, API validation/authentication, PDF template/hash/mapping/export pipeline. Requires live compatible PostgreSQL for real-adapter/isolation cases (not browser-storage substitutes).

## Owner
Backend/Database Developer

## Evidence Requirement
Live PostgreSQL database with proper migration paths verified. Tenant isolation must be validated through actual adapter connections.

## Example Assertions (PLACEHOLDERS)
```javascript
// Tenant resolver test - requires live DB
await connectDB('test-tenant-isolation'); // Must resolve correct tenant context
const users = await queryAllUserRecords({ tenantId: 'fictional-tenant-001' });
expect(users.length).toBeGreaterThan(0); // Only true with live DB connection

// API auth flow test
const response = await axios.get('/api/health', { headers: { Authorization: 'Bearer fake-token' } });
expect(response.status).toBe(401); // Correct auth check on fake credentials

// Export pipeline integration (template/hash/mapping)
const pdfBytes = await generatePDFExport({ tenantId, reportType: 'P&L' });
const hash = computeHashFromBytes(pdfBytes);
expect(hash.startsWith('sha256:')).toBe(true); // Verify template engine output
```

## Fixture Provenance
Database fixtures must be fictional data only. Test tenants, users, and records should use UUID-like identifiers that cannot correspond to real accounts or tax submissions.

## Proportional Testing Policy
Integration tests verify cross-component contracts. Proportional coverage means: test affected components and their interfaces when changes occur. Do not claim a pass unless the full adapter flow was validated with live DB evidence.

## Deployment Gate Requirement
This suite CANNOT pass without real PostgreSQL access via Docker Compose volumes. Browser-based storage testing is NOT an acceptable substitute for database isolation verification.

## Test Command
```bash
npm run test:integration -- tests/integration/*  # Requires Docker/Compose runtime
```
