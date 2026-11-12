# Git project and handoff

The maintained Ledger Malta source is a Git repository with committed history. Plan/skill changes are committed and synchronized privately. A source commit is not an application deployment or public release.

The downloadable ZIP includes `ledger-malta-history.bundle`, a self-contained Git history export, while omitting host-specific `.git` configuration and credentials. In a fresh extracted project folder, run:

```bash
bash scripts/restore-git.sh
git status
git log --oneline -5
```

The script restores `main` and the index from the bundle without overwriting working files or adding a remote. If the folder already belongs to a Git repository, it stops; integrate the files into that repository and retain its history/instructions. Configure your own private remote in the environment where you continue development. Keep the project private unless the user explicitly approves public access.

For future work, read AGENTS.md, inspect status/diffs, preserve unrelated user work and use focused commits. Add or update affected tests with behavior changes and run relevant checks. Code Reviewer inspects material code/test changes before integration; resolve blocking defects and record actual test evidence. Update `CHANGELOG.md` for material changes. Do not rewrite shared history, force-push or discard user changes as routine cleanup.

The bundle is an offline handoff artifact generated after the latest source commit. It is intentionally excluded from tracked source to avoid recursively bundling history. Never place tokens, real tax identifiers, production data or environment secrets in commits or bundles.
