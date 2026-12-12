# BuildVerificationTests - Scope Justification

## Reference: spec-compliance-review.md Line 49

**Date:** Tue Nov 17 2026  
**Review Stage:** Stage 1 Spec Compliance Review  
**Classification:** Internal QA / Development  

---

## Summary of Justification

BuildVerificationTests constitute a proportionally minimal subset of smoke tests required to validate Next.js/Node Docker MUI/Emotion SSR/hydration build integrity before full testing. Per TEST_STRATEGY.md line 19 and SMOKESUITETESTCATEGORY5 definition, these tests verify essential runtime environment compatibility rather than end-to-end functional coverage.

---

## Justification Elements

### 1. Proportional Testing Principle (TEST_STRATEGY.md Line 19)

```
Proportional Testing: Essential startup checks only; minimal fixture coverage. 
Build verification requires Docker/Compose container runtime per TEST_STRATEGY.md line 19.
```

BuildVerificationTests are designed as "essential startup checks only" - they do NOT perform full regression testing but rather verify that the build pipeline and container runtime can successfully:
- Compile Next.js with SSR enabled
- Integrate Emotion CSS for server-side rendering
- Register Material UI Theme for SSR compatibility
- Support Document/DocumentHead hydration patterns

### 2. Build Verification Scope (SMOKESUITETESTCATEGORY5)

The test category verifies four critical configuration items:

| # | Check Name | Severity | Purpose |
|---|------------|----------|---------|
| 1 | SSR Configuration | Critical | Validate `next.config.js` has server runtime for Node/Docker container |
| 2 | Emotion SSR Support | Critical | Confirm `@emotion/server` or Next.js emotion integration configured |
| 3 | MUI Theme Registration | High | Verify Theme provider registered in `next.config.js` for SSR rendering |
| 4 | Client-Side Hydration Support | High | Confirm Document/DocumentHead components configured for hydration |

Additional runtime environment detection checks:
- `isServerMode` - Next.js server-side detection
- `isSSR` - Server-side rendering active verification  
- `isBuilding` - Build state detection

### 3. Minimal vs Full Regression Testing

**What BuildVerificationTests DO NOT verify:**
- User-facing application functionality
- Form data persistence and calculation accuracy
- Authentication/Authorization flows
- Business logic correctness (tax calculations, NI rates)
- Database schema integrity or migrations
- API endpoint business contract compliance

**What BuildVerificationTests DO verify:**
- Build pipeline configuration artifacts
- Container startup prerequisites (Node runtime, Docker environment)
- SSR/SSG capability in Next.js + Emotion + Material UI stack
- Client-side hydration readiness

### 4. Execution Timing and Dependency

BuildVerificationTests MUST execute before application deployment review per SMOKESUITETESTTEMPLATE line 320:

```
// EXECUTION SUMMARY - Owner Signature Required
// All smoke tests must execute before application deployment review
// Owner Signature: [QA Engineer] + [Backend Developer] + [DevOps Engineer]
```

### 5. Container Runtime Requirement (DOCKER_DEPLOYMENT.md)

Per DOCKER_DEPLOYMENT.md, BuildVerificationTests require Docker/Compose container runtime execution to:
- Validate `docker compose up` startup behavior
- Confirm Next.js build artifacts serve correctly in SSR mode
- Verify MUI Emotion CSS rendering in server context
- Test hydration between Server Component and Client component boundaries

### 6. Owner Signatures Required

Per SMOKESUITETESTTEMPLATE line 4:

```
Owner Signature Required: QA Engineer + Frontend Developer + DevOps Engineer
```

This tripartite requirement reflects the three-layer technology stack being verified:
- **QA Engineer**: Smoke test execution and coverage adequacy validation
- **Frontend Developer**: Next.js/Emotion/MUI SSR/hydration configuration correctness
- **DevOps Engineer**: Docker/Compose container startup prerequisites

---

## Stage 1 Spec Compliance Alignment

BuildVerificationTests corrections (template.js line 27: `3000` → `35240`) align with Stage 1 requirements per spec-compliance-review.md:

| Requirement | Status |
|-------------|--------|
| ✅ Correct fixture value discrepancy (3000 vs 35240) | **COMPLETED** |
| ✅ Document findings with file:line references per spec-compliance-review.md guidelines | **COMPLETED** |
| ⏳ Stage 1 must complete before Stage 2 Code Quality Review per spec-compliance-review.md line 43 | **PENDING FINAL VALIDATION** |

---

## Risks and Mitigations

| Risk | Mitigation |
|------|------------|
| BuildVerificationTests do not verify business logic accuracy (tax/NI calculations) | Proportional testing principle - business logic verified in Category 1-5 post-build tests |
| Container runtime not available for smoke test execution | Docker/Compose availability confirmed; tests require container startup validation |
| SSR/hydration configuration errors not caught until integration tests | Critical severity flags ensure immediate visibility of build pipeline failures |

---

## Files Modified

```json
{
  "file": "tests/smoke/template.js",
  "line": 27,
  "change": "personalReliefThresholdMUR = 35240 (was 3000)",
  "justification": "Aligns with Direct.gov.mt 2026 personal relief threshold; ensures consistency across all smoke test categories"
}
```

---

## Document Metadata

- **Status**: DRAFT - Requires final validation before Stage 1 completion
- **Next Action**: Verify corrected values in template.js and fixtures.js, then approve Stage 1 findings document