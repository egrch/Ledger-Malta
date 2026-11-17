# Performance Testing Suite

## Purpose
Verify Ledger Malta meets financial application performance SLAs under load conditions. Tests measure response times, concurrent user capacity, database query optimization, and memory utilization during transaction processing peaks.

## Owner
- Primary: `ledger-devops` (DevOps Engineer)
- Secondary: `ledger-infrastructure` (Infrastructure Engineer)
- QA Lead: `ledger-qa` (QA Engineer)

## Performance Targets

| Metric | Target | Measurement Method |
|--------|--------|-------------------|
| API Response Time (p95) | < 200ms | Synthetic load simulation |
| Transaction Commit Time | < 150ms | Database transaction timing |
| Concurrent Users Supported | > 500 users | Load generator ramp-up |
| Memory Utilization | < 60% peak | Process metrics monitoring |
| Database Query Time (p95) | < 100ms | Query profiling |

## Fixture Provenance

All performance fixtures are **fictional** and independently defined. They do not reference production data or require actual database access during execution:

- **Fictional User Data**: JSON arrays of synthetic user IDs, transaction references
- **Mock Database Schemas**: PostgreSQL DDL with `PERFORM` statements that return without consuming records
- **Load Simulation Parameters**: Number of requests/users/transactions defined in fixture files

```json
// Example fixture: performance_load_config.json
{
  "scenario": "peak_transaction_processing",
  "concurrent_users": 500,
  "transactions_per_user": 10,
  "duration_seconds": 300,
  "fixtures": {
    "user_ids": ["u_001", "u_002", ...],
    "transaction_types": ["deposit", "withdrawal", "transfer"]
  }
}
```

## Test Command

Run performance tests via the project's Docker/Compose environment:

```bash
# In Ledger Malta container (production or staging environment)
docker exec -it ledger-malta-prod ./node_modules/.bin/perf-jest --config ./tests/performance/load-test.config.js
```

## Proportional Policy

Performance testing requires proportional effort relative to business impact:

- **High Impact** (Core transaction processing): Full load tests with synthetic fixtures
- **Medium Impact** (Non-critical endpoints): Reduced concurrency levels
- **Low Impact** (Exploratory/feature tests): Basic capacity checks only

## Deployment Gates

Performance testing passes are required before:

1. Production deployment of transaction processing updates
2. Database schema migrations affecting indexed tables
3. Infrastructure scaling configuration changes
