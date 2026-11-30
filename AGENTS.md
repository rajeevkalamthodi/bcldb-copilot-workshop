# Instructions for Copilot in this repository

- This is the BCLDB workshop starter. The application you build is **BranchFlow**,
  and it lives in `branchflow/`, which Lab 2 creates.
- `branchflow-requirements.md` at the repository root is the single product source
  of truth. Read it before planning, implementing, testing or deploying.
- Preserve participant edits to that file. If the saved file, a pasted prompt and
  existing code disagree, report the mismatch. Do not choose one silently.
- Change requirements before implementation: keep feature IDs stable, update the
  change log, and get approval before writing code.
- Map plans, tests and evidence to BF/NFR IDs. Never weaken a requirement or skip a
  failing test to make a check pass.
- Treat `docs/design-brief.md` as teaching context only. `modernization-kit/` is
  for the afternoon PhotoAlbum-Java fork, so do not implement it here.
- Azure: use only the subscription and resource group the participant names.
  Pass `--subscription` explicitly. Ask before any destructive action or a
  change outside that resource group. Never put secrets in chat, source or logs.
- Run commands from the repository root unless a step says otherwise. Use Windows
  PowerShell syntax.
