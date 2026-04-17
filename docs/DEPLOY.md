# Deploy Guide

**Stack:** GCP Cloud Run + Artifact Registry + Secret Manager  
**Script:** `./scripts/deploy.sh` handles everything below automatically.
**Framework:** Rapid MVP Framework v3.0

---

## Table of Contents

1. [Prerequisites](#1-prerequisites)
2. [One-Time GCP Setup](#2-one-time-gcp-setup)
3. [Deploy](#3-deploy)
4. [Secrets](#4-secrets)
5. [Rollback](#5-rollback)
6. [Monitoring & Logs](#6-monitoring--logs)
7. [Troubleshooting](#7-troubleshooting)
8. [Cost Reference](#8-cost-reference)

---

## 1. Prerequisites

```bash
gcloud --version    # 450+
docker --version    # 24+
docker compose version  # v2.20+
git --version
```

**GCP roles required on your account:**

| Role                     | Purpose                   |
| ------------------------ | ------------------------- |
| `artifactregistry.admin` | Push Docker images        |
| `run.admin`              | Deploy Cloud Run services |
| `secretmanager.admin`    | Create/manage secrets     |
| `logging.viewer`         | Read service logs         |

---

## 2. One-Time GCP Setup

Run once per project. The script handles everything interactively:

```bash
./scripts/gcp-setup.sh
```

**What it does:**

- Verifies billing is enabled
- Enables APIs: Cloud Run, Artifact Registry, Secret Manager
- Creates Artifact Registry repo `{project-name}-services`
- Creates required secrets (prompts for values)
- Grants Cloud Run service account `secretmanager.secretAccessor`
- Configures Docker auth for Artifact Registry
- Creates named `gcloud` configuration for this project

**To do it manually** (if you prefer):

```bash
PROJECT_ID="your-project-id"
REGION="us-east1"

# Enable APIs
gcloud services enable run.googleapis.com artifactregistry.googleapis.com \
  secretmanager.googleapis.com --project=$PROJECT_ID

# Artifact Registry repo
gcloud artifacts repositories create ${PROJECT_ID}-services \
  --repository-format=docker --location=$REGION --project=$PROJECT_ID

# Secrets
echo -n "YOUR_MONGO_URL" | gcloud secrets create ${PROJECT_ID}-mongo-url \
  --project=$PROJECT_ID --data-file=-
echo -n "$(openssl rand -hex 32)" | gcloud secrets create ${PROJECT_ID}-session-secret \
  --project=$PROJECT_ID --data-file=-

# Grant access
PROJECT_NUMBER=$(gcloud projects describe $PROJECT_ID --format='value(projectNumber)')
SA="${PROJECT_NUMBER}-compute@developer.gserviceaccount.com"
for SECRET in ${PROJECT_ID}-mongo-url ${PROJECT_ID}-session-secret; do
  gcloud secrets add-iam-policy-binding $SECRET \
    --member="serviceAccount:${SA}" \
    --role="roles/secretmanager.secretAccessor" \
    --project=$PROJECT_ID
done
```

> **MongoDB password with special characters?** URL-encode it first:
>
> ```bash
> python3 -c "import urllib.parse; print(urllib.parse.quote('your_password', safe=''))"
> ```

---

## 3. Deploy

### Full Deploy (most common)

```bash
./scripts/deploy.sh
```

**What it does (two phases):**

**Phase 1 — Build & Push** (~5–10 min):

1. Authenticates with GCP
2. Cleans dangling Docker images
3. Builds image (or reuses if unchanged)
4. Tags: `v0.1.YYYYMMDD-HHMMSS`
5. Pushes to `{REGION}-docker.pkg.dev/{PROJECT_ID}/{PROJECT_ID}-services/{SERVICE_NAME}`
6. Saves version tag to `.deployment-versions`

**Phase 2 — Deploy to Cloud Run** (~3–5 min):

1. Loads version from `.deployment-versions`
2. Deploys with secrets mounted, env vars set, resource limits applied
3. Updates `ROOT_URL` to Cloud Run service URL
4. Prints final URL

### Deploy Config (Cloud Run defaults)

```
Memory:        1 GB
CPU:           1 vCPU
Min instances: 0        (scales to zero — free when idle)
Max instances: 5
Timeout:       300s
Concurrency:   80
```

### Smoke Test After Deploy

```bash
SERVICE_URL=$(gcloud run services describe ${SERVICE_NAME} \
  --region=${REGION} --project=${PROJECT_ID} \
  --format='value(status.url)')

curl -si "$SERVICE_URL/api/health"
# Expected: HTTP/2 200  {"status":"ok",...}
```

### Before Every Deploy — Checklist

- [ ] `docker compose up --build` passes locally
- [ ] `curl -s http://localhost:3000/api/health` returns 200
- [ ] All changes committed (`git status` clean)
- [ ] `.env` up to date (secrets not expired)

---

## 4. Secrets

### Naming Convention

```
{project-slug}-mongo-url          # Always required
{project-slug}-session-secret     # Always required (auto-generated)
{project-slug}-{service}-api-key  # Per external service (e.g., groq-api-key, openai-api-key)
{project-slug}-cloudinary-name    # If using Cloudinary
{project-slug}-cloudinary-api-key
{project-slug}-sendgrid-key       # If using SendGrid
```

> The `{project-slug}` is the `PROJECT_NAME` value from your `.env` file. The `gcp-setup.sh` script creates these interactively.

### View / Update

```bash
# List all secrets for a project
gcloud secrets list --project=$PROJECT_ID

# Read a value (careful — plaintext output)
gcloud secrets versions access latest --secret=${PROJECT_ID}-mongo-url --project=$PROJECT_ID

# Update a secret (creates new version; Cloud Run picks it up on next deploy)
echo -n "NEW_VALUE" | gcloud secrets versions add ${PROJECT_ID}-mongo-url \
  --project=$PROJECT_ID --data-file=-

# Then redeploy to pick up the new version
./scripts/deploy.sh
```

### Rotation Best Practice

1. Add new version → `gcloud secrets versions add ...`
2. Deploy and verify it works
3. Disable old version → `gcloud secrets versions disable 1 --secret=... --project=...`
4. Destroy after 30-day confidence period

---

## 5. Rollback

### Fast Rollback (~1 minute, no rebuild needed)

```bash
# List revisions
gcloud run revisions list --service=${SERVICE_NAME} --region=${REGION} --project=${PROJECT_ID}

# Send 100% traffic to a previous revision
gcloud run services update-traffic ${SERVICE_NAME} \
  --to-revisions=REVISION_NAME=100 \
  --region=${REGION} --project=${PROJECT_ID}
```

### Full Rollback (redeploy previous image)

```bash
# Find the old version tag
gcloud artifacts docker tags list \
  ${REGION}-docker.pkg.dev/${PROJECT_ID}/${PROJECT_ID}-services/${SERVICE_NAME} \
  --project=$PROJECT_ID

# Point to it and redeploy
echo "export APP_VERSION=v0.1.YYYYMMDD-HHMMSS" > .deployment-versions
./scripts/deploy.sh  # runs phase 2 only when image already exists
```

---

## 6. Monitoring & Logs

```bash
# Stream live logs
gcloud run services logs tail ${SERVICE_NAME} --region=${REGION} --project=${PROJECT_ID}

# Recent errors only
gcloud logging read \
  "resource.type=cloud_run_revision AND resource.labels.service_name=${SERVICE_NAME} AND severity>=ERROR" \
  --limit=20 --format="table(timestamp,textPayload)" --project=${PROJECT_ID}

# Service status
gcloud run services describe ${SERVICE_NAME} --region=${REGION} --project=${PROJECT_ID}

# Current environment variables
gcloud run services describe ${SERVICE_NAME} --region=${REGION} --project=${PROJECT_ID} \
  --format="yaml(spec.template.spec.containers[0].env)"
```

---

## 7. Troubleshooting

### MongoDB Auth Failure

**Symptom:** `MongoServerError: bad auth`  
**Fix:** URL-encode password (see §2), update secret, redeploy.

### Container Won't Start

**Symptom:** `container failed to start and listen on PORT`  
**Checks:**

- Secrets exist? → `gcloud secrets list --project=$PROJECT_ID`
- MongoDB network allow-list includes GCP? (Atlas → Network Access → `0.0.0.0/0` for Cloud Run)
- `PORT` not manually set? (Cloud Run manages this)

### Secret Not Found

**Symptom:** `Secret projects/.../secrets/NAME/versions/latest was not found`  
**Fix:**

```bash
# Create the missing secret
echo -n "VALUE" | gcloud secrets create SECRET_NAME --project=$PROJECT_ID --data-file=-
# Then re-grant access (see §2 manual steps)
```

### Cold Start Latency (10–30s after idle)

**Fix:** Add a Cloud Scheduler keep-warm ping during business hours:

```bash
./scripts/gcp-setup.sh --keep-warm   # adds scheduler job
```

### Image Not Found in Artifact Registry

**Fix:** Run phase 1 explicitly:

```bash
./scripts/deploy.sh --phase1-only
```

---

## 8. Cost Reference

| Service                | Dev/Idle            | Production     |
| ---------------------- | ------------------- | -------------- |
| Cloud Run              | $0 (scales to zero) | $10–20/mo      |
| Artifact Registry      | $0                  | ~$0.10/mo      |
| Secret Manager         | $0                  | ~$0.06/mo      |
| MongoDB Atlas M0       | $0                  | $0 (M0 free)   |
| MongoDB Atlas M10      | —                   | $9+/mo         |
| **Total (light prod)** | **$0**              | **~$10–30/mo** |

**Keep costs near zero:**

- `min-instances=0` always (set in `deploy.sh`)
- Multi-stage Docker build keeps image small (fast cold starts)
- Purge old revisions monthly: `./scripts/deploy.sh --cleanup`

---

_`./scripts/deploy.sh` is the only file you need to touch for deployments. Everything in this doc is what that script does under the hood._
