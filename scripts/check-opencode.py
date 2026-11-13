#!/usr/bin/env python3
"""Check the installed OpenCode registries and local Ollama model without inference."""
import json
from pathlib import Path
import subprocess
from urllib.parse import urlencode
from urllib.request import Request, urlopen

ROOT = Path(__file__).resolve().parents[1]
ROLES = {
    "ledger-project-admin", "ledger-devops", "ledger-infrastructure",
    "ledger-frontend", "ledger-backend", "ledger-fullstack", "ledger-qa",
    "ledger-db-engineer", "ledger-ux-ui", "ledger-code-reviewer",
}


def run(*args):
    result = subprocess.run(args, cwd=ROOT, text=True, capture_output=True, timeout=60)
    if result.returncode:
        raise RuntimeError(f"{' '.join(args)} failed:\n{result.stderr or result.stdout}")
    return result.stdout


def require(condition, message):
    if not condition:
        raise RuntimeError(message)


def effect(rules, action, resource):
    from fnmatch import fnmatchcase
    matched = [rule["effect"] for rule in rules
               if fnmatchcase(action, rule["action"]) and fnmatchcase(resource, rule["resource"])]
    return matched[-1] if matched else None


def main():
    config = json.loads((ROOT / "opencode.json").read_text())
    require(config["default_agent"] == "ledger-project-admin", "Wrong default agent")
    entries = json.loads(run("opencode", "debug", "config"))
    documents = [entry.get("info", {}) for entry in entries if entry.get("type") == "document"]
    require(any(doc.get("default_agent") == "ledger-project-admin" for doc in documents),
            "OpenCode did not load the project configuration")
    agents = {agent["id"]: agent for agent in json.loads(run("opencode", "debug", "agents"))}
    require(ROLES <= agents.keys(), f"Missing agents: {ROLES - agents.keys()}")
    require(agents["ledger-project-admin"]["mode"] == "primary", "Admin must be primary")
    for role in ROLES - {"ledger-project-admin"}:
        require(agents[role]["mode"] == "subagent", f"{role} must be a subagent")
        require(effect(agents["ledger-project-admin"]["permissions"], "subagent", role) == "allow",
                f"Admin cannot launch {role}")
        require(effect(agents[role]["permissions"], "subagent", "ledger-project-admin") == "deny",
                f"{role} must not recursively delegate")
    for action in ("edit", "shell"):
        require(effect(agents["ledger-code-reviewer"]["permissions"], action, "anything") == "deny",
                f"Reviewer must deny {action}")
    query = urlencode({"location[directory]": str(ROOT)})
    skills = json.loads(run("opencode", "api", "GET", f"/api/skill?{query}"))["data"]
    local = {skill["id"]: skill for skill in skills
             if Path(skill["path"]).is_relative_to(ROOT / ".agents" / "skills")}
    expected = ROLES | {"ledger-material-ui"}
    require(expected == local.keys(), f"Unexpected local skill inventory: {sorted(local)}")
    for role in ROLES:
        require(f"`{role}`" in agents[role].get("system", ""), f"{role} missing skill instruction")
        require(effect(agents[role]["permissions"], "skill", role) == "allow", f"{role} skill denied")
    require(config["model"] in run("opencode", "models").splitlines(), "Configured model unavailable")
    request = Request("http://127.0.0.1:11434/api/show",
                      data=json.dumps({"model": "ledger-qwen3.5:4b"}).encode(),
                      headers={"Content-Type": "application/json"})
    with urlopen(request, timeout=30) as response:
        model = json.load(response)
    parameters = model.get("parameters", "")
    pairs = [line.split() for line in parameters.splitlines()]
    require(["num_ctx", "16384"] in pairs, "Ollama needs exactly 16K allocation")
    require(["num_predict", "4096"] in pairs, "Ollama needs exactly 4K output ceiling")
    require("tools" in model.get("capabilities", []), "Model must support tools")
    print("PASS: project config; 10 agents; 11 skills; delegation/readonly permissions; local tool model with 16K context")
    print("Registry checks only; model inference, skill use and subagent execution need a separate live smoke test.")


if __name__ == "__main__":
    main()
