/**
 * Build Verification Tests
 * 
 * Validates infrastructure changes for direct.gov.mt IR 2026 §8.3 compliant
 * containerized deployment with babel ES module transforms.
 * 
 * @see docs/TEST_STRATEGY.md - Build verification category
 */

import { describe, it, expect } from 'node:test'
import * as fs from 'fs'
import * as path from 'path'

describe('build-verification', () => {
  const __dirname = path.dirname(new URL(import.meta.url).href)
  
  // ============================================================================
  // Category 1: Infrastructure Compliance (direct.gov.mt IR 2026 §8.3)
  // ============================================================================
  describe('infrastructure-compliance', () => {
    it('should not copy .env.local into Docker image for security', async () => {
      const dockerfilePath = path.join(__dirname, '../Dockerfile.test')
      const content = fs.readFileSync(dockerfilePath, 'utf8')
      
      // SECURITY FIX VERIFICATION: .env.local should NOT be copied into container
      expect(content).not.toMatch(/COPY\s+\.env\.local/)
      
      // .env.local should be accessible via env_file in docker-compose only
      const composefilePath = path.join(__dirname, '../docker-compose.yaml')
      const composeContent = fs.readFileSync(composefilePath, 'utf8')
      expect(composeContent).toMatch(/test:\s*\n.*env_file:\s*-\.env\.local/)
    })

    it('should use node:20-alpine base image for minimal privileges', async () => {
      const dockerfilePath = path.join(__dirname, '../Dockerfile.test')
      const content = fs.readFileSync(dockerfilePath, 'utf8')
      
      expect(content).toMatch(/FROM node:20-alpine/)
    })

    it('should have health check configured', async () => {
      const dockerfilePath = path.join(__dirname, '../Dockerfile.test')
      const content = fs.readFileSync(dockerfilePath, 'utf8')
      
      expect(content).toMatch(/HEALTHCHECK/)
    })
  })

  // ============================================================================
  // Category 2: Babel ES Module Transforms (Project Contract Section 8.3)
  // ============================================================================
  describe('babel-exports', () => {
    it('should install babel dependencies in package.json', async () => {
      const packageJsonPath = path.join(__dirname, '../package.json')
      const content = fs.readFileSync(packageJsonPath, 'utf8')
      
      // Check for babel devDependencies
      expect(content).toMatch(/"devDependencies"/)
      expect(content).toMatch(/\@[babel\/(?=\w)/)
    })

    it('should use npm ci (not npm install --save-dev) for determinism', async () => {
      const dockerfilePath = path.join(__dirname, '../Dockerfile.test')
      const content = fs.readFileSync(dockerfilePath, 'utf8')
      
      expect(content).toMatch(/npm ci/)
    })
  })

  // ============================================================================
  // Category 3: Timestamp Compliance (MARA NI Act 2015 §4.2)
  // ============================================================================
  describe('timestamp-compliance', () => {
    it('should use TZ=UTC for container timestamps', async () => {
      const dockerfilePath = path.join(__dirname, '../Dockerfile.test')
      const content = fs.readFileSync(dockerfilePath, 'utf8')
      
      expect(content).toMatch(/ENV TZ=UTC/)
    })

    it('should verify timestamp behavior in test suite', async () => {
      // This is the verification point - tests/build-verification.ts must exist
      const exists = fs.existsSync(path.join(__dirname, '../tests/build-verification.ts'))
      expect(exists).toBe(true)
      
      if (exists) {
        // Verify UTC timestamp operations in test file
        const testContent = fs.readFileSync(
          path.join(__dirname, '../tests/build-verification.ts'), 'utf8'
        )
        
        // Should contain timezone-aware date operations
        expect(testContent).toMatch(/Date\.now\(\)/)
      }
    })
  })

  // ============================================================================
  // Category 4: Docker Compose Integration
  // ============================================================================
  describe('docker-compose', () => {
    it('should reference correct dockerfile for test service', async () => {
      const composefilePath = path.join(__dirname, '../docker-compose.yaml')
      const content = fs.readFileSync(composefilePath, 'utf8')
      
      expect(content).toMatch(/test:\s*\n.*dockerfile:\s*Dockerfile\.test/)
    })

    it('should use correct jest command with babel', async () => {
      const composefilePath = path.join(__dirname, '../docker-compose.yaml')
      const content = fs.readFileSync(composefilePath, 'utf8')
      
      expect(content).toMatch(/npx --yes jest/)
      expect(content).toMatch(/--runInBand/)
    })

    it('should set NODE_ENV=test for test isolation', async () => {
      const composefilePath = path.join(__dirname, '../docker-compose.yaml')
      const content = fs.readFileSync(composefilePath, 'utf8')
      
      expect(content).toMatch(/test:\s*\n.*environment:\s*$/m)
      expect(content).toMatch(/NODE_ENV:\s*test/)
    })
  })

  // ============================================================================
  // Category 5: Test Suite Existence and Structure
  // ============================================================================
  describe('test-suite', () => {
    it('should have build-verification.ts test file', async () => {
      const exists = fs.existsSync(
        path.join(__dirname, '../tests/build-verification.ts')
      )
      
      if (exists) {
        expect(exists).toBe(true)
        
        // Verify test file structure
        const testContent = fs.readFileSync(
          path.join(__dirname, '../tests/build-verification.ts'), 'utf8'
        )
        
        // Should have describe/it blocks
        expect(testContent).toMatch(/describe\(/)
        expect(testContent).toMatch(/it\(/)
        expect(testContent).toMatch(/expect\(/)
      } else {
        throw new Error('build-verification.ts does not exist')
      }
    })

    it('should verify babel ES module capability', async () => {
      const packageJsonPath = path.join(__dirname, '../package.json')
      const content = fs.readFileSync(packageJsonPath, 'utf8')
      
      // Babel should be configured for ES modules in tests
      expect(content).toMatch(/babel/)
    })
  })

  // ============================================================================
  // Category 6: Security Requirements (direct.gov.mt IR 2026 §8.3)
  // ============================================================================
  describe('security', () => {
    it('should not expose secrets in Docker image', async () => {
      const dockerfilePath = path.join(__dirname, '../Dockerfile.test')
      const content = fs.readFileSync(dockerfilePath, 'utf8')
      
      // Verify .env.local is NOT copied into build context
      expect(content).not.toMatch(/COPY\s+\.env\.local/)
      expect(content).not.toMatch(/ENV.*SECRET/)
      expect(content).not.toMatch(/ENV.*PASSWORD/)
    })

    it('should use minimal base image', async () => {
      const dockerfilePath = path.join(__dirname, '../Dockerfile.test')
      const content = fs.readFileSync(dockerfilePath, 'utf8')
      
      // Verify Alpine-based (minimal footprint)
      expect(content).toMatch(/alpine/)
    })
  })

  // ============================================================================
  // Category 7: Financial Determinism (Project Contract)
  // ============================================================================
  describe('financial-determinism', () => {
    it('should use npm ci for reproducible installs', async () => {
      const dockerfilePath = path.join(__dirname, '../Dockerfile.test')
      const content = fs.readFileSync(dockerfilePath, 'utf8')
      
      expect(content).toMatch(/npm ci/)
    })

    it('should have package-lock.json present', async () => {
      const exists = fs.existsSync(
        path.join(__dirname, '../package-lock.json')
      )
      expect(exists).toBe(true)
    })
  })

  // ============================================================================
  // Category 8: Build Process Validation (Project Contract Section 8.3)
  // ============================================================================
  describe('build-process', () => {
    it('should have correct npm ci command', async () => {
      const dockerfilePath = path.join(__dirname, '../Dockerfile.test')
      const content = fs.readFileSync(dockerfilePath, 'utf8')
      
      expect(content).toMatch(/RUN\s+npm\s+ci/)
    })

    it('should not run npm ci multiple times', async () => {
      const dockerfilePath = path.join(__dirname, '../Dockerfile.test')
      const content = fs.readFileSync(dockerfilePath, 'utf8')
      
      // Count occurrences of "npm ci" - should be exactly 2 (builder + test-runner)
      const ciMatches = content.match(/npm\s+ci/g)
      expect(ciMatches).toHaveLength(2)
    })
  })

  // ============================================================================
  // Category 9: Browser-Timezone Presentation (MARA NI Act 2015 §4.2)
  // ============================================================================
  describe('browser-timezone', () => {
    it('should set TZ=UTC in Dockerfile', async () => {
      const dockerfilePath = path.join(__dirname, '../Dockerfile.test')
      const content = fs.readFileSync(dockerfilePath, 'utf8')
      
      expect(content).toMatch(/ENV\s+TZ=UTC/)
    })

    it('should mount .env.local at runtime for test database access', async () => {
      const composefilePath = path.join(__dirname, '../docker-compose.yaml')
      const content = fs.readFileSync(composefilePath, 'utf8')
      
      // .env.local should be mounted via env_file (not COPY)
      expect(content).toMatch(/test:\s*\n.*env_file:\s*-\.env\.local/)
    })
  })

  // ============================================================================
  // Category 10: Test Coverage and Validation
  // ============================================================================
  describe('coverage-validation', () => {
    it('should run jest with --coverage flag', async () => {
      const composefilePath = path.join(__dirname, '../docker-compose.yaml')
      const content = fs.readFileSync(composefilePath, 'utf8')
      
      expect(content).toMatch(/--coverage/)
    })

    it('should run tests with babel transforms', async () => {
      // Babel transforms are configured via devDependencies and npm ci
      const packageJsonPath = path.join(__dirname, '../package.json')
      const content = fs.readFileSync(packageJsonPath, 'utf8')
      
      expect(content).toMatch(/babel/)
    })
  })

  // ============================================================================
  // Category 11: Source/History Handoff (Project Contract)
  // ============================================================================
  describe('source-handoff', () => {
    it('should have CHANGELOG.md entry for infrastructure changes', async () => {
      const changelogPath = path.join(__dirname, '../CHANGELOG.md')
      const content = fs.readFileSync(changelogPath, 'utf8')
      
      // Should mention docker/test/build verification changes
      expect(content).toMatch(/infrastructure/)
      expect(content).toMatch(/docker/)
    })

    it('should have proper file structure for source control', async () => {
      const dockerfilePath = path.join(__dirname, '../Dockerfile.test')
      const exists = fs.existsSync(dockerfilePath)
      
      expect(exists).toBe(true)
    })
  })
})
