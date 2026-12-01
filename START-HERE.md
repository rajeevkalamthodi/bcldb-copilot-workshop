# BCLDB × GitHub Copilot hands-on workshop — start here

**Build new. Modernize existing.** December 3, 2026.

This repository is your starting point for the workshop. Fork it, clone your fork
and open it in GitHub Copilot App. Each lab in the workshop guide has a prompt to
copy into Copilot chat. Paths in those prompts are relative to the root of the
folder you have open.

> Synthetic training material. BranchFlow is a fictional scenario. It is not a BCLDB
> system or an approved BCLDB requirement. Use invented data only.

## 1. Fork and clone (once, before Lab 1)

1. Sign in to GitHub with your BCLDB managed account and select **Fork** at the
   top of this repository.
2. On **Create a new fork**, keep your BCLDB account as the owner and add your
   initials in front of the repository name, for example
   `rk-bcldb-ai-github-training`. Select **Create fork**.
3. Clone your fork into the local folder `bcldb-copilot-workshop`:

   ```powershell
   New-Item -ItemType Directory C:\workshops\bcldb -Force | Out-Null
   Set-Location C:\workshops\bcldb
   gh repo clone <your-BCLDB-account>/<initials>-bcldb-ai-github-training bcldb-copilot-workshop
   Set-Location bcldb-copilot-workshop
   git switch -c my-branchflow
   ```

   Keep the folder name `bcldb-copilot-workshop`; the afternoon commands refer to it.
4. In **GitHub Copilot App**, add the local folder
   `C:\workshops\bcldb\bcldb-copilot-workshop` as a project. When asked, trust the
   repository, then start a new chat in that project.

## 2. Workshop files

| Path | Used in | What it is |
|---|---|---|
| `branchflow-requirements.md` | Labs 1–5 | **Edit this file.** It is the single source of truth for the app you build: features, acceptance checks and constraints. |
| `AGENTS.md` | All labs | Rules Copilot follows in this repository. |
| `docs/design-brief.md` | Lab 1 | Teaching context only. It does not define features. |
| `modernization-kit/` | Labs 6–10 | Afternoon files that are copied into your PhotoAlbum-Java clone. |

You will create a `branchflow/` folder in Lab 2. The finished application is not
included. The `app-01` to `app-05` folders belong to other BCLDB training; leave
them unchanged.

## 3. Afternoon: clone the application you will modernize

Lab 6 uses Microsoft's public sample
[Azure-Samples/PhotoAlbum-Java](https://github.com/Azure-Samples/PhotoAlbum-Java).
BCLDB managed accounts cannot fork repositories from outside the enterprise, so
clone it instead, beside your morning folder:

```text
C:\workshops\bcldb\
├── bcldb-copilot-workshop\   ← your fork of this repository (morning)
└── PhotoAlbum-Java\          ← a clone of Azure-Samples/PhotoAlbum-Java (afternoon)
```

```powershell
Set-Location C:\workshops\bcldb
git clone https://github.com/Azure-Samples/PhotoAlbum-Java.git
Set-Location PhotoAlbum-Java
git switch -c bcldb-modernize 0d5a4c47fa229c48bd99c625c69f80af5096a091
& ..\bcldb-copilot-workshop\modernization-kit\Install-ModernizationKit.ps1
```

Then add `C:\workshops\bcldb\PhotoAlbum-Java` to Copilot App as a **separate**
local project and use the afternoon prompts there.

## 4. Rules for the day

- Do not commit secrets, `.env` files or tokens.
- Everything runs locally with Docker; no cloud account is needed.
- Read every plan Copilot proposes before approving it, and run the checks.
  Fix failures instead of skipping them.
