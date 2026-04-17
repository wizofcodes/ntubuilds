#!/usr/bin/env bash
# =============================================================================
# Rapid MVP Framework — GCP Setup Script v3.0
# One-time Google Cloud Platform project setup for a new project.
# Run from the project root (where .env lives).
#
# Usage:
#   ./scripts/gcp-setup.sh
#   ./scripts/gcp-setup.sh --keep-warm   # also adds Cloud Scheduler keep-warm job
# =============================================================================

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

info()    { echo -e "${CYAN}▶ $*${RESET}"; }
success() { echo -e "${GREEN}✅ $*${RESET}"; }
warn()    { echo -e "${YELLOW}⚠️  $*${RESET}"; }
error()   { echo -e "${RED}❌ $*${RESET}"; exit 1; }
section() { echo -e "\n${BOLD}${CYAN}━━━ $* ━━━${RESET}"; }
ask()     { echo -e "${YELLOW}❓ $*${RESET}"; }

KEEP_WARM=false
[[ "${1:-}" == "--keep-warm" ]] && KEEP_WARM=true

# ── Load .env ─────────────────────────────────────────────────────────────────
[[ ! -f ".env" ]] && error ".env not found. Run bootstrap.sh first or create .env from .env.example"
set -a && source .env && set +a

# ── Require GCP_PROJECT_ID ────────────────────────────────────────────────────
if [[ -z "${GCP_PROJECT_ID:-}" ]]; then
  ask "GCP Project ID (leave blank to create a new one):"
  read -r GCP_PROJECT_ID
  if [[ -z "$GCP_PROJECT_ID" ]]; then
    PROJECT_SLUG=$(grep '^PROJECT_NAME=' .env | cut -d= -f2)
    RANDOM_SUFFIX=$(shuf -i 1000-9999 -n1)
    GCP_PROJECT_ID="${PROJECT_SLUG}-platform-${RANDOM_SUFFIX}"
    info "Will create new project: $GCP_PROJECT_ID"
  fi
  # Write back to .env
  sed -i "s|^GCP_PROJECT_ID=.*|GCP_PROJECT_ID=${GCP_PROJECT_ID}|" .env
fi

REGION="${GCP_REGION:-us-east1}"
SERVICE_NAME="${GCP_SERVICE_NAME:-$(grep '^PROJECT_NAME=' .env | cut -d= -f2)-app}"
PROJECT_SLUG=$(grep '^PROJECT_NAME=' .env | cut -d= -f2)

echo -e "\n${BOLD}GCP Setup${RESET}"
echo -e "Project ID : ${GREEN}${GCP_PROJECT_ID}${RESET}"
echo -e "Region     : ${CYAN}${REGION}${RESET}"
echo -e "Service    : ${CYAN}${SERVICE_NAME}${RESET}\n"

read -rp "Proceed? [Y/n] " CONFIRM
[[ "${CONFIRM,,}" == "n" ]] && exit 0

# =============================================================================
# Step 1: Authenticate
# =============================================================================
section "Authenticating with GCP"

info "Checking current gcloud authentication..."
if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" 2>/dev/null | grep -q "@"; then
  info "Not authenticated. Opening browser for login..."
  gcloud auth login
fi

ACTIVE_ACCOUNT=$(gcloud auth list --filter=status:ACTIVE --format="value(account)" | head -1)
success "Authenticated as: $ACTIVE_ACCOUNT"

# Application Default Credentials
info "Setting Application Default Credentials..."
gcloud auth application-default login --quiet 2>/dev/null || true
gcloud auth application-default set-quota-project "$GCP_PROJECT_ID" 2>/dev/null || true

# =============================================================================
# Step 2: Create or select GCP project
# =============================================================================
section "GCP Project"

if gcloud projects describe "$GCP_PROJECT_ID" &>/dev/null; then
  success "Project $GCP_PROJECT_ID already exists"
else
  info "Creating GCP project: $GCP_PROJECT_ID"
  gcloud projects create "$GCP_PROJECT_ID" --name="$SERVICE_NAME"
  success "Project created"
  warn "Don't forget to enable billing at: https://console.cloud.google.com/billing/linkedaccount?project=${GCP_PROJECT_ID}"
  read -rp "Press Enter once billing is enabled..."
fi

gcloud config set project "$GCP_PROJECT_ID" --quiet

# =============================================================================
# Step 3: Enable required APIs
# =============================================================================
section "Enabling GCP APIs"

APIS=(
  "run.googleapis.com"
  "artifactregistry.googleapis.com"
  "secretmanager.googleapis.com"
  "cloudbuild.googleapis.com"
  "logging.googleapis.com"
)

for API in "${APIS[@]}"; do
  info "Enabling $API..."
  gcloud services enable "$API" --project="$GCP_PROJECT_ID" --quiet
done
success "All APIs enabled"

# =============================================================================
# Step 4: Artifact Registry repository
# =============================================================================
section "Artifact Registry"

REPO_NAME="${PROJECT_SLUG}-services"

if gcloud artifacts repositories describe "$REPO_NAME" \
    --location="$REGION" --project="$GCP_PROJECT_ID" &>/dev/null; then
  success "Artifact Registry repo already exists: $REPO_NAME"
else
  info "Creating Artifact Registry repo: $REPO_NAME"
  gcloud artifacts repositories create "$REPO_NAME" \
    --repository-format=docker \
    --location="$REGION" \
    --description="Docker images for ${SERVICE_NAME}" \
    --project="$GCP_PROJECT_ID"
  success "Artifact Registry repo created"
fi

# Configure Docker auth
gcloud auth configure-docker "${REGION}-docker.pkg.dev" --quiet
success "Docker configured for Artifact Registry"

# =============================================================================
# Step 5: Create secrets in Secret Manager
# =============================================================================
section "Secret Manager — creating secrets"

create_secret() {
  local secret_name="$1"
  local description="$2"
  local default_value="${3:-}"
  local value=""

  if gcloud secrets describe "$secret_name" --project="$GCP_PROJECT_ID" &>/dev/null; then
    warn "Secret $secret_name already exists — skipping"
    return
  fi

  if [[ -n "$default_value" ]]; then
    value="$default_value"
    info "Creating $secret_name (auto-generated)"
  else
    ask "Enter value for ${CYAN}${secret_name}${RESET} (${description}):"
    read -rs value
    echo
    [[ -z "$value" ]] && { warn "Skipping empty secret: $secret_name"; return; }
  fi

  echo -n "$value" | gcloud secrets create "$secret_name" \
    --project="$GCP_PROJECT_ID" --data-file=- --quiet
  success "Created: $secret_name"
}

# Always-required secrets
create_secret "${PROJECT_SLUG}-session-secret" "Random session signing key" "$(openssl rand -hex 32)"
create_secret "${PROJECT_SLUG}-mongo-url" "MongoDB Atlas connection string (mongodb+srv://...)"

# Optional secrets (skip if not needed yet)
echo ""
info "Optional secrets (press Enter to skip any you don't have yet):"
create_secret "${PROJECT_SLUG}-groq-api-key"         "Groq API key for LLM insights"
create_secret "${PROJECT_SLUG}-football-api-key"     "API-Football key"
create_secret "${PROJECT_SLUG}-cloudinary-name"      "Cloudinary cloud name"
create_secret "${PROJECT_SLUG}-cloudinary-api-key"   "Cloudinary API key"
create_secret "${PROJECT_SLUG}-cloudinary-api-secret" "Cloudinary API secret"
create_secret "${PROJECT_SLUG}-sendgrid-key"         "SendGrid API key"

# =============================================================================
# Step 6: Grant Cloud Run access to secrets
# =============================================================================
section "IAM — granting Cloud Run access to secrets"

PROJECT_NUMBER=$(gcloud projects describe "$GCP_PROJECT_ID" --format='value(projectNumber)')
SA="${PROJECT_NUMBER}-compute@developer.gserviceaccount.com"

info "Service account: $SA"

# Get list of all secrets for this project
SECRETS=$(gcloud secrets list --project="$GCP_PROJECT_ID" \
  --filter="name:${PROJECT_SLUG}-" --format="value(name)" 2>/dev/null || echo "")

if [[ -n "$SECRETS" ]]; then
  while IFS= read -r secret_full; do
    secret_name=$(basename "$secret_full")
    gcloud secrets add-iam-policy-binding "$secret_name" \
      --member="serviceAccount:${SA}" \
      --role="roles/secretmanager.secretAccessor" \
      --project="$GCP_PROJECT_ID" --quiet 2>/dev/null
    success "Granted access: $secret_name"
  done <<< "$SECRETS"
else
  warn "No secrets found for project prefix ${PROJECT_SLUG}-. Grant access manually after creating secrets."
fi

# =============================================================================
# Step 7: Create named gcloud configuration
# =============================================================================
section "gcloud named configuration"

CONFIG_NAME="$PROJECT_SLUG"
if gcloud config configurations describe "$CONFIG_NAME" &>/dev/null; then
  warn "gcloud config '$CONFIG_NAME' already exists"
else
  gcloud config configurations create "$CONFIG_NAME" --quiet
  gcloud config set project "$GCP_PROJECT_ID" --quiet
  gcloud config set account "$ACTIVE_ACCOUNT" --quiet
  gcloud config set run/region "$REGION" --quiet
  success "Created gcloud config: $CONFIG_NAME"
  info "Activate with: gcloud config configurations activate $CONFIG_NAME"
fi

# Write GCP values back to .env
sed -i "s|^GCP_PROJECT_ID=.*|GCP_PROJECT_ID=${GCP_PROJECT_ID}|" .env
sed -i "s|^GCP_REGION=.*|GCP_REGION=${REGION}|" .env
sed -i "s|^GCP_SERVICE_NAME=.*|GCP_SERVICE_NAME=${SERVICE_NAME}|" .env

# =============================================================================
# Step 8: Optional keep-warm Cloud Scheduler job
# =============================================================================
if [[ "$KEEP_WARM" == true ]]; then
  section "Cloud Scheduler — keep-warm job"

  gcloud services enable cloudscheduler.googleapis.com --project="$GCP_PROJECT_ID" --quiet

  # Get service URL (may not exist yet on first setup — will be updated after first deploy)
  SERVICE_URL=""
  SERVICE_URL=$(gcloud run services describe "$SERVICE_NAME" \
    --region="$REGION" --project="$GCP_PROJECT_ID" \
    --format='value(status.url)' 2>/dev/null || echo "")

  if [[ -n "$SERVICE_URL" ]]; then
    JOB_NAME="${PROJECT_SLUG}-keepwarm"
    gcloud scheduler jobs create http "$JOB_NAME" \
      --location="$REGION" \
      --schedule="*/10 6-22 * * *" \
      --uri="${SERVICE_URL}/api/health" \
      --http-method=GET \
      --project="$GCP_PROJECT_ID" \
      --quiet 2>/dev/null || warn "Keep-warm job may already exist"
    success "Keep-warm job created (pings every 10 min, 06:00–22:00)"
  else
    warn "Service not deployed yet — re-run with --keep-warm after first deploy"
  fi
fi

# =============================================================================
# Done
# =============================================================================
echo ""
echo -e "${BOLD}${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo -e "${BOLD}${GREEN}  ✅ GCP setup complete for ${SERVICE_NAME}${RESET}"
echo -e "${BOLD}${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
echo ""
echo -e "  ${BOLD}Next steps:${RESET}"
echo -e "  ${YELLOW}1.${RESET} Build & deploy:"
echo -e "     ${GREEN}./scripts/deploy.sh${RESET}"
echo -e "  ${YELLOW}2.${RESET} Smoke test:"
echo -e "     ${GREEN}curl -si \$(gcloud run services describe ${SERVICE_NAME} --region=${REGION} --project=${GCP_PROJECT_ID} --format='value(status.url)')/api/health${RESET}"
echo ""
