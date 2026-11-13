# Building Ledger Malta with OpenCode

This is a planning/assets package ready for a later implementation request, not a working tax application. OpenCode tooling runs on the host. The application must be built, tested and deployed using the Docker/Compose contract in `DOCKER_DEPLOYMENT.md`.

## Start

Run from the extracted Ledger_Malta folder:

```bash
ollama pull qwen3.5:4b
bash scripts/setup-opencode.sh
opencode
```

Ollama must be running. This machine already has OpenCode v2.3.0 and the base model. Setup creates `ledger-qwen3.5:4b` using `.opencode/Modelfile`; it reuses the base weights and leaves the base model and global OpenCode configuration intact. There is no automatic multi-GB download in the setup script. When moving this folder, run setup again on the destination machine.

Start a **new session** with Project Admin and `ollama/ledger-qwen3.5:4b`. Existing sessions retain saved model/agent selections; use `/models` and the agent selector to change them. You can also select explicitly:

```bash
opencode run --agent ledger-project-admin --model ollama/ledger-qwen3.5:4b "Inspect the plan and report the next milestone without implementing it."
```

Use `/ledger-status` for planning/status and `/ledger-review` for a read-only review coordinated by Admin. Ordinary implementation requests go to Admin automatically. For example: “Implement the first agreed milestone from the plan; follow the project skills, review and test requirements.” Only make that request when ready to start implementation.

## Skills and agents

The existing eleven `.agents/skills/*/SKILL.md` files are the single source of specialist instructions. OpenCode discovers them natively; copied skills, paid plugins and an MCP server are unnecessary for this workflow. Skill references remain relative to the canonical skill folder. `agents/openai.yaml` is retained for Codex compatibility and is not OpenCode configuration.

| Agent ID | OpenCode mode |
| --- | --- |
| `ledger-project-admin` | Primary; default coordinator |
| `ledger-devops` | Subagent |
| `ledger-infrastructure` | Subagent |
| `ledger-frontend` | Subagent |
| `ledger-backend` | Subagent |
| `ledger-fullstack` | Subagent |
| `ledger-qa` | Subagent |
| `ledger-db-engineer` | Subagent |
| `ledger-ux-ui` | Subagent |
| `ledger-code-reviewer` | Subagent; editing and shell disabled |

`ledger-material-ui` is a shared skill loaded for UI work, not an eleventh agent. Each native profile instructs its agent to load the matching canonical skill. Admin chooses roles and hands them bounded tasks with context, file ownership and acceptance criteria. Specialists cannot launch more children. Admin alone can launch the nine Ledger specialists; built-in agents are not the project routing mechanism.

Use the `skill` tool to load instructions and `subagent` to execute a separate specialist. Loading a skill alone does not create an agent. In OpenCode an explicit skill mention uses `@ledger-project-admin`; the Codex `$ledger-project-admin` examples elsewhere are host-specific. If delegation is unavailable, Admin applies selected role skills sequentially and reports that fallback.

## Local model and limits

The project default is Qwen3.5 4B through Ollama's loopback OpenAI-compatible endpoint. Native OpenCode v2 provider settings override the older global provider package for this project only. The project model has tools enabled, a 16,384-token total context and a 4,096-token output ceiling. The Ollama profile sets `num_ctx 16384` and `num_predict 4096` so the advertised context matches allocation. The context is shared by instructions, file contents, tool results and generated output; it is not 16K input plus 4K output. Automatic compaction is enabled. The model's default thinking behavior is retained; no unsupported native `think` field is sent to the OpenAI-compatible endpoint.

Specialists inherit the session model; no agent pins a different provider. Run one child at a time on this 6 GB GPU to avoid concurrent contexts exhausting VRAM. Read only relevant plan sections and upstream guides. This small model can use skills and tools, but it can still miss instructions or produce incorrect code: review, meaningful tests, human UAT and qualified tax validation remain required. A large advertised model context is not a suitable allocation for this laptop by itself.

Sharing is disabled in project configuration. Normal OpenCode environment-file approval rules remain. No credentials, tax identifiers, external account, public hosting or paid service is added by this setup.

## Verify and troubleshoot

```bash
python3 scripts/check-opencode.py
opencode debug agents
opencode debug config
opencode models
ollama ps
```

The checker validates actual OpenCode discovery of all ten roles and eleven local skills, delegation and reviewer permissions, model availability, and Ollama's configured context/tool capability. It does not generate text, launch children or certify application behavior.

For a live, read-only skill test:

```bash
opencode run --agent ledger-project-admin "Setup check only: load ledger-project-admin and ledger-backend using the skill tool; report the required deployment method. Do not edit, build or deploy."
```

For a live delegation test, ask Admin to launch exactly one `ledger-backend` child to load its skill and report the exact-arithmetic requirement without editing, running shell commands, building or deploying. Inspect the tool events rather than trusting the final prose alone. These are host-tooling checks, not container application tests.

If the model is unavailable, run setup and check Ollama is listening on `127.0.0.1:11434`. If no Ledger agents appear, start OpenCode inside the Ledger_Malta root and check `opencode debug agents`. If a stale session still uses the old model, start a new session or select the model explicitly. Configuration normally reloads automatically; `opencode reload` refreshes it if necessary. `--standalone` can isolate a diagnostic run from the shared service without stopping another active session.

Docker permission errors are separate: `docker ps` must work in the user's login session before building containers. Do not solve that by making the Docker socket world-writable.

## Compatibility references

Verified against installed OpenCode v2.3.0. Use v2 `agents`, `providers`, `permissions`, `system` and `mode` configuration; legacy singular fields and `prompt`/`tools` examples are not the format of these profiles.

- [OpenCode agents](https://opencode.ai/docs/agents/)
- [OpenCode skills](https://opencode.ai/docs/skills/)
- [OpenCode local model configuration](https://opencode.ai/docs/models/#ollama)
- [Ollama context allocation](https://docs.ollama.com/context-length)

Live check outcomes and limitations are recorded in `changes/2026-11-13-opencode.md`.
