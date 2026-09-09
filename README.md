# Stampy

Stampy is the baseline repository template for new `acbocc-apps` repositories.

It intentionally focuses on repository-level guardrails that work across the stacks currently used in the organization, including Node, React, Chakra UI, Vite, Docker, Terraform, Azure-hosted deployments, and GitHub Actions.

## Included guardrails

- GitHub issue and pull request templates
- Dependabot updates for GitHub Actions, npm, Docker, and Terraform
- Dependency review in pull requests
- Contribution and security reporting guidance
- Editor defaults for consistent formatting

## Scaffolding a new app

`scripts/scaffold.sh` bootstraps a complete project from the default stack.

```bash
# from the root of a repo created from this template:
./scripts/scaffold.sh my-portal
```

The script will:

1. Run `npm create vite@latest` with the `react-ts` template.
2. Install Chakra UI and its peer dependencies.
3. Copy in the Stampy template overrides (`vite.config.ts`, `src/main.tsx` with `ChakraProvider`, `src/App.tsx`).
4. Add a multi-stage `Dockerfile` and `docker-compose.yml` for containerized local development and preview.
5. Add a Terraform starter under `infra/` for an Azure Container App.
6. Copy GitHub Actions workflows for CI (lint/test/build) and deploy (ACR → Azure Container App).
7. Generate a `.env.example` with the variables you will need to fill in.

> **Requirements:** Node ≥ 18, npm ≥ 9.

### After scaffolding

```bash
cd my-portal
cp .env.example .env          # fill in VITE_APP_TITLE and Azure values
docker compose up             # dev server inside Docker on :5173
npm run dev                   # optional local Vite dev server
docker compose --profile preview up  # production nginx preview on :8080
```

Set the `ARM_*` environment variables in your `.env` file (see `.env.example` for the required values), then run Terraform:

```bash
cd infra
terraform init
terraform plan -var="container_image=<acr>.azurecr.io/my-portal:latest"
terraform apply
```

### GitHub Actions secrets required

| Secret | Description |
|---|---|
| `AZURE_CLIENT_ID` | Service principal / Managed Identity client ID |
| `AZURE_TENANT_ID` | Azure AD tenant ID |
| `AZURE_SUBSCRIPTION_ID` | Azure subscription ID |
| `ACR_NAME` | Azure Container Registry name (without `.azurecr.io`) |

## Using this template

1. Create a new repository from this template.
2. Update `.github/CODEOWNERS` with the owning team.
3. Run `./scripts/scaffold.sh <app-name>` to generate the full app skeleton.
4. Review `.github/dependabot.yml` and workflow settings for repository-specific needs.

## Repository files

- `scripts/scaffold.sh` bootstraps a new app from the default stack.
- `templates/` contains the stack-specific starter files copied by the scaffold script.
- `CONTRIBUTING.md` describes the expected contribution flow.
- `SECURITY.md` describes how to report vulnerabilities.
- `.github/` contains repository automation and collaboration templates.
