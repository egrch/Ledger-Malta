# Security Testing Suite

## Purpose
Validate Ledger Malta security controls, authentication flows, authorization policies, and vulnerability mitigations. Tests verify compliance with financial application security requirements including PCI-DSS alignment, OAuth 2.0/OIDC integration, encryption-at-rest/transit, and privilege escalation prevention.

## Owner
- Primary: `ledger-backend` (Backend Developer)
- Secondary: `ledger-devops` (DevOps Engineer)
- QA Lead: `ledger-qa` (QA Engineer)

## Security Requirements Matrix

| Control Area | Requirement | Test Coverage |
|--------------|-------------|---------------|
| Authentication | OAuth 2.0 + OIDC with MFA support | Token validation, session management |
| Authorization | Role-based access control (RBAC) per user | Permission enforcement checks |
| Encryption | TLS 1.3 in transit, AES-256 at rest | Network traffic inspection, storage verification |
| Input Validation | SQL injection/XSS prevention | Parameterized queries, output encoding |
| Audit Logging | All sensitive operations logged | Log completeness and retention |
| Data Isolation | Per-user record isolation enforced | Cross-user access attempts |

## Fixture Provenance

Security tests use **fictional attack scenarios** with no access to production systems:

- **Auth Tokens**: JWT/SAML fixtures with invalid, expired, revoked signatures
- **Attack Payloads**: SQL injection strings, XSS vectors, path traversal patterns
- **Credential Data**: Non-production usernames/passwords stored in `.fixtures/security/credentials.json`
- **Authorization Test Subjects**: Synthetic user roles and permission sets

```json
// Example: Security fixture with fictional credentials
{
  "test_subjects": {
    "invalid_jwt_signatures": ["eyJ0eXAiOiJKV1QiLC...", "malformed-bas64-string"],
    "expired_tokens": {"exp": Date.now() - 3600000},
    "revoked_access_tokens": ["token_id_revoked_123"]
  }
}
```

## Test Command

Run security tests via Docker/Compose environment:

```bash
# In Ledger Malta container (staging environment)
docker exec -it ledger-malta-staging ./node_modules/.bin/jest --testPathPattern=tests/security/
```

## Proportional Policy

Security testing follows strict proportional requirements based on risk level:

- **Critical Security Flaws** (Authentication bypass, data exfiltration): Full regression suite with all security fixtures
- **Medium Risk Issues** (Information disclosure, unauthorized access): Targeted attack vector tests
- **Low Risk Updates** (Configuration changes, non-critical patches): Essential validation only

## Deployment Gates

Security testing passes are **mandatory** before:

1. Production deployment of any authentication/authorization updates
2. Code merged to protected branches (release/*)
3. Database migrations involving sensitive data structures
