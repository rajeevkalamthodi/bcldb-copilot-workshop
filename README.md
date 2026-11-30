# BCLDB × GitHub Copilot hands-on workshop — starter kit

**Build new. Modernize existing.** December 3, 2026.

This repository is your starting point for the day. Fork it, clone your fork and
open it in GitHub Copilot App. Each lab in the workshop guide has a prompt to copy
into Copilot chat. Paths in those prompts are relative to the root of the
repository you have open.

> Synthetic training material. BranchFlow is a fictional scenario. It is not a BCLDB
> system or an approved BCLDB requirement. Use invented data only.

## 1. Fork and clone (once, before Lab 1)

1. Select **Fork** at the top of this page and create the fork under your own account.
2. Clone your fork into a short path:

   ```powershell
   New-Item -ItemType Directory C:\workshops\bcldb -Force | Out-Null
   Set-Location C:\workshops\bcldb
   gh repo clone <your-github-user>/bcldb-copilot-workshop
   Set-Location bcldb-copilot-workshop
   git switch -c my-branchflow
   ```

3. In **GitHub Copilot App**, choose **Add repository → local folder** and select
   `C:\workshops\bcldb\bcldb-copilot-workshop`. When asked, trust the repository,
   then start a new chat in that project.

## 2. What is in this repository

| Path | Used in | What it is |
|---|---|---|
| `branchflow-requirements.md` | Labs 1–5 | **Edit this file.** It is the single source of truth for the app you build: features, acceptance checks and constraints. |
| `AGENTS.md` | All labs | Rules Copilot follows in this repository. |
| `docs/design-brief.md` | Lab 1 | Teaching context only. It does not define features. |
| `infra/` | Lab 5 | Bicep for the Container App deployment. Your facilitator has already created your Azure environment. |
| `scripts/` | Labs 5 and 10 | Helpers to publish images, open exact database firewall rules and apply schema and grants. |
| `database-operator/` | Labs 5 and 10 | Container used by the manual job that applies schema and grants. |
| `modernization-kit/` | Labs 6–10 | Afternoon files that are copied into your PhotoAlbum-Java fork. |
| `facilitator/` | Before the workshop | Facilitator script that creates each pair's Azure environment. Participants do not run it. |

You will create a `branchflow/` folder in Lab 2. This repository does not contain
the finished application.

## 3. Afternoon: fork the application you will modernize

Lab 6 uses a second fork of Microsoft's
[Azure-Samples/PhotoAlbum-Java](https://github.com/Azure-Samples/PhotoAlbum-Java).
Clone it beside this repository so the kit path below works:

```text
C:\workshops\bcldb\
├── bcldb-copilot-workshop\   ← this repo (morning)
└── PhotoAlbum-Java\          ← your fork (afternoon)
```

```powershell
Set-Location C:\workshops\bcldb
gh repo fork Azure-Samples/PhotoAlbum-Java --clone
Set-Location PhotoAlbum-Java
& ..\bcldb-copilot-workshop\modernization-kit\Install-ModernizationKit.ps1
```

Then add `C:\workshops\bcldb\PhotoAlbum-Java` to Copilot App as a **separate**
local project and use the afternoon prompts there.

## 4. Rules for the day

- Do not commit secrets, `.env` files, tokens or `.azure/local.*` files.
- Use only the Azure subscription and resource group your facilitator assigns.
- Read every plan Copilot proposes before approving it, and run the checks.
  Fix failures instead of skipping them.
