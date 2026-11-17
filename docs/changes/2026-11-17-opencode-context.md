# OpenCode context increase

Scope: increase the project-local Qwen3.5 4B context from 16K to 32K.
Roles: Project Admin, DevOps and Code Reviewer applied sequentially in one session.
Design: align OpenCode context metadata and Ollama allocation at 32768 tokens;
retain 4096 output tokens and automatic compaction. No application changes.
Owned files: opencode.json, .opencode/Modelfile, scripts/check-opencode.py,
docs/OPENCODE.md, CHANGELOG.md and this record.

Validation: setup-opencode.sh rebuilt the profile successfully and the registry
checker passed all existing agent, skill, permission and model checks. A short
Ollama inference completed with 8 generated tokens. ollama ps reported context
32768, 4.1 GB model allocation and 100% GPU execution. This verifies allocation
and basic inference, not accuracy or performance with a full 32K prompt.

Same-session review: changed hunks preserve model identity, output limits,
permissions and unrelated user edits. No blocking findings. Relevant tooling
checks passed; application suites and deployment do not apply to this change.
