#!/usr/bin/env bash
# =============================================================================
# Rapid MVP Framework — Deploy Script v3.0
# Builds, pushes, and deploys to GCP Cloud Run.
# Run from the project root.
#
# Usage:
#   ./scripts/deploy.sh                  # full deploy (phase 1 + phase 2)
#   ./scripts/deploy.sh --phase1-only    # build & push only
#   ./scripts/deploy.sh --phase2-only    # deploy already-pushed image
#   ./scripts/deploy.sh --cleanup        # delete old revisions (keep last 5)
# =============================================================================

set -euo pipefail

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'

info()    { echo -e "${CYAN}▶ $*${RESET}"; }
success() { echo -e "${GREEN}✅ $*${RESET}"; }
warn()    { echo -e "${YELLOW}⚠️  $*${RESET}"; }
error()   { echo -e "${RED}❌ $*${RESET}"; exit 1; }
section() { echo -e "\n${BOLD}${CYAN}━━━ $* ━━━${RESET}"; }

PHASE1=true
PHASE2=true
CLEANUP=false

for arg in "${@:-}"; do
  case "$arg" in
    --phase1-only) PHASE2=false ;;
    --phase2-only) PHASE1=false ;;
    --cleanup)     CLEANUP=true; PHASE1=false; PHASE2=false ;;
  esac
done

# ── Load .env ─────────────────────────────────────────────────────────────────
[[ ! -f ".env" ]] && error ".env not found. Run from project root."
set -a && source .env && set +a

[[ -z "${GCP_PROJECT_ID:-}" ]] && error "GCP_PROJECT_ID not set in .env. Run ./scripts/gcp-setup.sh first."
[[ -z "${GCP_REGION:-}" ]]     && error "GCP_REGION not set in .env"
[[ -z "${GCP_SERVICE_NAME:-}" ]] && error "GCP_SERVICE_NAME not set in .env"

PROJECT_ID="$GCP_PROJECT_ID"
REGION="$GCP_REGION"
SERVICE="$GCP_SERVICE_NAME"
PROJECT_SLUG=$(grep '^PROJECT_NAME=' .env | cut -d= -f2)
REGISTRY="${REGION}-docker.pkg.dev/${PROJECT_ID}/${PROJECT_SLUG}-services/${SERVICE}"
VERSION="v0.1.$(date +%Y%m%d-%H%M%S)"
VERSIONS_FILE=".deployment-versions"

echo -e "\n${BOLD}Deploy${RESET}"
echo -e "Project : ${CYAN}${PROJECT_ID}${RESET}"
echo -e "Service : ${CYAN}${SERVICE}${RESET}"
echo -e "Region  : ${CYAN}${REGION}${RESET}"
echo -e "Version : ${GREEN}${VERSION}${RESET}\n"

# =============================================================================
# CLEANUP MODE
# =============================================================================
if [[ "$CLEANUP" == true ]]; then
  section "Cleaning up old revisions"
  gcloud run revisions list --service="$SERVICE" --region="$REGION" \
    --project="$PROJECT_ID" --limit=100 --format="value(name)" | \
    tail -n +6 | while read -r rev; do
      info "Deleting old revision: $rev"
      gcloud run revisions delete "$rev" --region="$REGION" \
        --project="$PROJECT_ID" --quiet 2>/dev/null || warn "Could not delete $rev (may have traffic)"
    done
  success "Cleanup complete"
  exit 0
fi

# =============================================================================
# PRE-DEPLOY CHECKS
# =============================================================================
section "Pre-deploy checks"

# Check git status
if ! git diff-index --quiet HEAD -- 2>/dev/null; then
  warn "Uncommitted changes detected."
  read -rp "Deploy anyway? [y/N] " CONFIRM
  [[ "${CONFIRM,,}" != "y" ]] && exit 0
fi

# Check GCP auth
if ! gcloud auth list --filter=status:ACTIVE --format="value(account)" 2>/dev/null | grep -q "@"; then
  error "Not authenticated with GCP. Run: gcloud auth login"
fi

success "Pre-deploy checks passed"

# =============================================================================
# PHASE 1: Build & Push
# =============================================================================
if [[ "$PHASE1" == true ]]; then
  section "Phase 1: Build & Push to Artifact Registry"

  info "Configuring Docker for Artifact Registry..."
  gcloud auth configure-docker "${REGION}-docker.pkg.dev" --quiet

  info "Cleaning dangling images..."
  docker image prune -f --filter "dangling=true" 2>/dev/null || true

  # Build (use existing local image if up to date, otherwise rebuild)
  LOCAL_IMAGE="${PROJECT_SLUG}:dev"
  if docker image inspect "$LOCAL_IMAGE" &>/dev/null; then
    info "Using existing local image: $LOCAL_IMAGE"
  else
    info "Building Docker image (this takes 5–10 minutes for first build)..."
    docker compose build app
  fi

  info "Tagging image: $REGISTRY:$VERSION"
  docker tag "$LOCAL_IMAGE" "$REGISTRY:$VERSION"
  docker tag "$LOCAL_IMAGE" "$REGISTRY:latest"

  info "Pushing to Artifact Registry..."
  docker push "$REGISTRY:$VERSION"
  docker push "$REGISTRY:latest"

  echo "export APP_VERSION=$VERSION" > "$VERSIONS_FILE"
  success "Phase 1 complete — image pushed: $VERSION"
fi

# =============================================================================
# PHASE 2: Deploy to Cloud Run
# =============================================================================
if [[ "$PHASE2" == true ]]; then
  section "Phase 2: Deploy to Cloud Run"

  # Load version
  if [[ -f "$VERSIONS_FILE" ]]; then
    source "$VERSIONS_FILE"
  else
    error "No .deployment-versions file found. Run phase 1 first."
  fi

  IMAGE="${REGISTRY}:${APP_VERSION}"
  info "Deploying image: $IMAGE"

  # Build secrets string from Secret Manager
  # Format: ENV_VAR=secret-name:latest
  SECRETS_ARG=""
  SECRETS_ARG+="MONGO_URL=${PROJECT_SLUG}-mongo-url:latest,"
  SECRETS_ARG+="SESSION_SECRET=${PROJECT_SLUG}-session-secret:latest"

  # Auto-discover all other secrets with the project prefix
  OPTIONAL_SECRETS=$(gcloud secrets list --project="$PROJECT_ID" \
    --filter="name:${PROJECT_SLUG}-" --format="value(name)" 2>/dev/null | \
    sed "s|projects/${PROJECT_ID}/secrets/||g" || echo "")

  for SECRET_FULL in $OPTIONAL_SECRETS; do
    SECRET_NAME=$(basename "$SECRET_FULL")
    # Skip the two already-added required secrets
    [[ "$SECRET_NAME" == "${PROJECT_SLUG}-mongo-url" ]] && continue
    [[ "$SECRET_NAME" == "${PROJECT_SLUG}-session-secret" ]] && continue
    # Convert secret suffix to ENV_VAR name: project-slug-groq-api-key → GROQ_API_KEY
    SUFFIX="${SECRET_NAME#${PROJECT_SLUG}-}"
    ENV_VAR=$(echo "$SUFFIX" | tr '-' '_' | tr '[:lower:]' '[:upper:]')
    SECRETS_ARG+=",${ENV_VAR}=${SECRET_NAME}:latest"
    info "Mounting secret: ${ENV_VAR} ← ${SECRET_NAME}"
  done

  # Deploy
  gcloud run deploy "$SERVICE" \
    --image="$IMAGE" \
    --platform=managed \
    --region="$REGION" \
    --project="$PROJECT_ID" \
    --memory=1Gi \
    --cpu=1 \
    --min-instances=0 \
    --max-instances=5 \
    --timeout=300 \
    --concurrency=80 \
    --allow-unauthenticated \
    --set-secrets="$SECRETS_ARG" \
    --set-env-vars="NODE_ENV=production,METEOR_SETTINGS={\"public\":{}}" \
    --quiet

  # Get service URL and update ROOT_URL
  SERVICE_URL=$(gcloud run services describe "$SERVICE" \
    --region="$REGION" --project="$PROJECT_ID" \
    --format='value(status.url)')

  gcloud run services update "$SERVICE" \
    --region="$REGION" --project="$PROJECT_ID" \
    --update-env-vars="ROOT_URL=${SERVICE_URL}" \
    --quiet

  success "Phase 2 complete"

  # =============================================================================
  # Smoke Test
  # =============================================================================
  section "Smoke test"
  info "Testing: $SERVICE_URL/api/health"
  sleep 5  # give the new revision a moment

  HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" "$SERVICE_URL/api/health" --max-time 15 || echo "000")

  if [[ "$HTTP_CODE" == "200" ]]; then
    RESPONSE=$(curl -s "$SERVICE_URL/api/health" --max-time 10)
    success "Health check passed (HTTP $HTTP_CODE)"
    echo -e "  Response: ${CYAN}$RESPONSE${RESET}"
  else
    warn "Health check returned HTTP $HTTP_CODE — check logs:"
    echo -e "  ${YELLOW}gcloud run services logs tail $SERVICE --region=$REGION --project=$PROJECT_ID${RESET}"
  fi

  # =============================================================================
  # Summary
  # =============================================================================
  echo ""
  echo -e "${BOLD}${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
  echo -e "${BOLD}${GREEN}  🚀 Deploy complete!${RESET}"
  echo -e "${BOLD}${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${RESET}"
  echo -e "  ${BOLD}URL:${RESET}     ${CYAN}${SERVICE_URL}${RESET}"
  echo -e "  ${BOLD}Version:${RESET} ${GREEN}${APP_VERSION}${RESET}"
  echo -e ""
  echo -e "  ${BOLD}Rollback if needed:${RESET}"
  echo -e "  ${YELLOW}gcloud run services update-traffic ${SERVICE} --to-revisions=PREV_REVISION=100 --region=${REGION} --project=${PROJECT_ID}${RESET}"
  echo ""
fi
