#!/usr/bin/env bash
# scaffold.sh – bootstrap a new app from the Stampy template stack.
#
# Usage:
#   ./scripts/scaffold.sh [app-name]
#
# The script will prompt for any information it needs.
# Requirements: Node >=18, npm >=9.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
TEMPLATE_DIR="$(cd "$SCRIPT_DIR/../templates" && pwd)"

# ── helpers ─────────────────────────────────────────────────────────────────

log()  { printf '\033[1;34m▶\033[0m  %s\n' "$*"; }
ok()   { printf '\033[1;32m✔\033[0m  %s\n' "$*"; }
die()  { printf '\033[1;31m✖\033[0m  %s\n' "$*" >&2; exit 1; }
ask()  { local ans; read -r -p "  $1 " ans; echo "$ans"; }

# ── resolve app name ─────────────────────────────────────────────────────────

APP_NAME="${1:-}"
if [[ -z "$APP_NAME" ]]; then
  APP_NAME=$(ask "App name (kebab-case, e.g. my-portal):")
fi
[[ "$APP_NAME" =~ ^[a-z][a-z0-9-]*$ ]] \
  || die "App name must be lowercase letters, numbers, and hyphens, starting with a letter."

DEST="$(pwd)/$APP_NAME"
[[ -e "$DEST" ]] && die "'$DEST' already exists."

# ── confirm choices ──────────────────────────────────────────────────────────

printf '\n'
log "About to create: $DEST"
log "Stack: React + TypeScript + Vite + Chakra UI | Docker | Terraform (Azure Container App)"
log "GitHub Actions: CI (lint/test/build) + deploy (ACR → Azure Container App)"
printf '\n'
CONFIRM=$(ask "Continue? [Y/n]:")
[[ "${CONFIRM:-Y}" =~ ^[Yy]$ || "${CONFIRM:-Y}" == "" ]] || { echo "Aborted."; exit 0; }

# ── bootstrap Vite app ───────────────────────────────────────────────────────

log "Bootstrapping Vite + React + TypeScript…"
npm create vite@latest "$APP_NAME" -- --template react-ts 2>&1

cd "$DEST"

log "Installing dependencies…"
npm install 2>&1
npm install @chakra-ui/react @emotion/react @emotion/styled framer-motion 2>&1
npm install -D vitest 2>&1
npm pkg set scripts.test=vitest

# ── overlay app template files ───────────────────────────────────────────────

log "Applying app template overrides…"
cp "$TEMPLATE_DIR/app/vite.config.ts" vite.config.ts
cp "$TEMPLATE_DIR/app/src/main.tsx"   src/main.tsx
cp "$TEMPLATE_DIR/app/src/App.tsx"    src/App.tsx

# ── Docker ───────────────────────────────────────────────────────────────────

log "Adding Docker files…"
cp "$TEMPLATE_DIR/docker/Dockerfile"         Dockerfile
cp "$TEMPLATE_DIR/docker/.dockerignore"      .dockerignore
cp "$TEMPLATE_DIR/docker/docker-compose.yml" docker-compose.yml
cp "$TEMPLATE_DIR/docker/nginx.conf"         nginx.conf

# ── Terraform ────────────────────────────────────────────────────────────────

log "Adding Terraform infrastructure starters…"
mkdir -p infra
cp "$TEMPLATE_DIR/terraform/"*.tf infra/

# replace placeholder app name in Terraform files
# sed -i'' is portable across GNU (Linux) and BSD (macOS)
sed -i'' "s/STAMPY_APP_NAME/$APP_NAME/g" infra/*.tf

# ── GitHub Actions ───────────────────────────────────────────────────────────

log "Adding GitHub Actions workflows…"
mkdir -p .github/workflows
cp "$TEMPLATE_DIR/workflows/"*.yml .github/workflows/

# replace placeholder app name in workflow files
sed -i'' "s/STAMPY_APP_NAME/$APP_NAME/g" .github/workflows/*.yml

# ── app-dir marker (read by org-required CI workflows) ──────────────────────

# `.stampy-app-dir` lets the canonical org-level required-checks workflow
# (unit-tests / wcag-2.2-aa) deterministically locate the scaffolded app
# directory regardless of where the repo is checked out.
log "Writing .stampy-app-dir marker for required-checks workflow…"
( cd "$(dirname "$DEST")" && printf '%s\n' "$APP_NAME" > .stampy-app-dir )

# ── .env.example ─────────────────────────────────────────────────────────────

log "Creating .env.example…"
cat > .env.example <<'ENV'
# Copy to .env and fill in values before running locally.
# Never commit the real .env file.

# Application
VITE_APP_TITLE=My App

# Azure (used by Terraform and the deploy workflow)
ARM_SUBSCRIPTION_ID=
ARM_TENANT_ID=
ARM_CLIENT_ID=
ARM_CLIENT_SECRET=
ENV

# ── done ─────────────────────────────────────────────────────────────────────

printf '\n'
ok "App scaffolded in ./$APP_NAME"
printf '\n'
printf '  Next steps:\n'
printf '    1. cd %s\n'               "$APP_NAME"
printf '    2. cp .env.example .env   # fill in env vars\n'
printf '    3. docker compose up      # start the app in Docker on :5173\n'
printf '    4. npm run dev            # optional local Vite dev server\n'
printf '    5. Fill in ARM_* values in .env for Azure authentication (subscription, tenant, client)\n'
printf '    6. Update .github/CODEOWNERS with your team\n'
printf '\n'
