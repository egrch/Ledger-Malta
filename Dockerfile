# ============================================================================
# Ledger Malta - Dockerfile (Reference file for docker-compose)
# ============================================================================
# This reference file points to the complete multi-stage build configuration
# in Dockerfile.base. Both files serve the same purpose, ensuring Docker
# Compose build compatibility while maintaining Git history without rewrites.

# The full build configuration is defined in:
#   Dockerfile.base (../Dockerfile.base from src/ context)

# To use this reference with a different context (e.g., src/), run:
#   docker build --build-arg REFERENCE_FILE=. -t ledger-app:latest .
