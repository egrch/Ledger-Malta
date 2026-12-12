# BuildVerificationTests - Dependency Configuration Status

## Issue Summary

Jest BuildVerificationTests (`tests/smoke/template.js`) requires `babel-jest` and `@babel/preset-env` to be installed as dependencies for ES module transformation.

### Current State
- ✅ Test file exists with complete test suite (307 lines)
- ✅ Jest configuration created (`jest.config.js`)
- ❌ npm installation blocked by permission issues in `/home/mg/emanuelgrech/jstarfitness/Ledger_Malta/node_modules/`
- ⚠️ Babel packages successfully installed to `/tmp/node_modules/`

### Root Cause
The project's node_modules directory has file ownership issues:
- Existing files owned by `root` (created Nov 14, 2024)
- Current user: `mg` (not in `nogroup:x:65534`)
- npm operations fail with `EACCES: permission denied, rename` error

## Available Workarounds

### Option A: Use /tmp/node_modules directly
The babel packages (`babel-jest`, `@babel/preset-env`) are installed in `/tmp/node_modules/` where user has write access. Tests can be run by pointing Jest to use this node_modules path.

**Provisional approach:** Run tests from `/tmp` directory with modified jest config, or create a symlink-based solution.

### Option B: Docker Compose Integration
A test service can be added to `docker-compose.yaml` that:
1. Uses `node:20-alpine` image (same as migrate service)
2. Has full npm access (Docker containers have their own filesystem permissions)
3. Can run `npm ci` and execute Jest tests

### Option C: Skip Babel Transformation for Now
Modify `jest.config.js` to use simpler transformers that don't require babel-jest, if the test file's ES module syntax is minimal or can be polyfilled by Jest's default settings.

## Recommended Next Step

Add a `test` service to Docker Compose that can install dependencies and run tests in an isolated environment with proper permissions.

```yaml
services:
  test:
    image: node:20-alpine
    command: npm ci && npx jest
    depends_on:
      - db
      - migrate
```

This preserves the requirement that Docker/Compose is the only deployment path while enabling the BuildVerificationTests to execute properly.

## Related Files
- `tests/smoke/template.js` - BuildVerificationTests implementation
- `jest.config.js` - Jest configuration requiring babel-jest
- `docker-compose.yaml` - Requires test service addition
- `package.json` - Missing babel-jest and @babel/preset-env dependencies
